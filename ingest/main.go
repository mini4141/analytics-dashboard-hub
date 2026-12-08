package main

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"log/slog"
	"math/rand"
	"net/http"
	"os"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
)

type event struct {
	TS     string  `json:"ts,omitempty"`
	Source string  `json:"source"`
	Name   string  `json:"name"`
	Value  float64 `json:"value"`
}

type server struct {
	ch  *CH
	st  *Store
	ai  *Insights
	log *slog.Logger
}

func env(k, d string) string {
	if v := os.Getenv(k); v != "" {
		return v
	}
	return d
}

func (s *server) evaluate(ctx context.Context) {
	rules, err := s.st.Rules(ctx)
	if err != nil {
		s.log.Error("rules", "err", err)
		return
	}
	for _, r := range rules {
		n, err := s.ch.Count(ctx, r.EventName, r.WindowSeconds)
		if err != nil {
			s.log.Error("count", "err", err)
			continue
		}
		opened, err := s.st.Apply(ctx, r, n)
		if err != nil {
			s.log.Error("apply", "err", err)
		} else if opened {
			s.log.Info("incident opened", "rule", r.Name, "count", n)
		}
	}
}

func encode(evs []event) []byte {
	var buf bytes.Buffer
	now := time.Now().UTC()
	for _, e := range evs {
		if t, err := time.Parse(time.RFC3339Nano, e.TS); err == nil {
			e.TS = t.UTC().Format("2006-01-02 15:04:05.000")
		} else {
			e.TS = now.Format("2006-01-02 15:04:05.000")
		}
		b, _ := json.Marshal(e)
		buf.Write(b)
		buf.WriteByte('\n')
	}
	return buf.Bytes()
}

func (s *server) postEvents(w http.ResponseWriter, r *http.Request) {
	var body struct {
		Events []event `json:"events"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 8<<20)).Decode(&body); err != nil || len(body.Events) == 0 {
		http.Error(w, `{"error":"body must be {\"events\":[...]}"}`, http.StatusBadRequest)
		return
	}
	if err := s.ch.Insert(r.Context(), encode(body.Events)); err != nil {
		s.log.Error("insert", "err", err)
		http.Error(w, `{"error":"insert failed"}`, http.StatusBadGateway)
		return
	}
	s.evaluate(r.Context())
	s.log.Info("batch ingested", "count", len(body.Events))
	go s.ai.Event(context.Background(), "EventsIngested", map[string]string{"service": "ingest"}, map[string]float64{"count": float64(len(body.Events))})
	w.Header().Set("Content-Type", "application/json")
	fmt.Fprintf(w, `{"ingested":%d}`, len(body.Events))
}

func (s *server) seed(ctx context.Context) error {
	if n, err := s.ch.Total(ctx); err != nil || n > 0 {
		return err
	}
	rng := rand.New(rand.NewSource(42))
	sources := []string{"web", "mobile", "api"}
	var evs []event
	now := time.Now().UTC()
	for m := 180; m > 0; m-- {
		base := now.Add(-time.Duration(m) * time.Minute)
		for i := 0; i < 25+rng.Intn(20); i++ {
			name := "page_view"
			switch x := rng.Intn(20); {
			case x == 0:
				name = "error"
			case x < 4:
				name = "signup"
			}
			evs = append(evs, event{TS: base.Add(time.Duration(rng.Intn(60)) * time.Second).Format(time.RFC3339), Source: sources[rng.Intn(3)], Name: name, Value: 1})
		}
	}
	return s.ch.Insert(ctx, encode(evs))
}

func retry(log *slog.Logger, what string, f func() error) error {
	var err error
	for i := 0; i < 60; i++ {
		if err = f(); err == nil {
			return nil
		}
		log.Info("waiting for "+what, "err", err.Error())
		time.Sleep(3 * time.Second)
	}
	return err
}

func main() {
	log := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	ctx := context.Background()
	s := &server{
		ch:  newCH(env("CLICKHOUSE_URL", "http://localhost:8123"), env("CLICKHOUSE_USER", "default"), os.Getenv("CLICKHOUSE_PASSWORD")),
		ai:  newInsights(os.Getenv("APPLICATIONINSIGHTS_CONNECTION_STRING")),
		log: log,
	}
	if err := retry(log, "postgres", func() error {
		p, err := pgxpool.New(ctx, os.Getenv("PG_URL"))
		if err != nil {
			return err
		}
		s.st = &Store{pool: p}
		return s.st.Migrate(ctx)
	}); err != nil {
		log.Error("postgres", "err", err)
		os.Exit(1)
	}
	if err := retry(log, "clickhouse", func() error { return s.ch.Migrate(ctx) }); err != nil {
		log.Error("clickhouse", "err", err)
		os.Exit(1)
	}
	if os.Getenv("SEED") == "true" {
		if err := s.seed(ctx); err != nil {
			log.Error("seed", "err", err)
		}
	}
	if os.Getenv("CLICKHOUSE_EXPORT") == "true" {
		if err := s.ch.Export(ctx, "events-seed.csv"); err != nil {
			log.Error("export", "err", err)
		} else {
			log.Info("exported events to the file share", "file", "events-seed.csv")
		}
	}
	go func() {
		for range time.Tick(5 * time.Second) {
			s.evaluate(ctx)
		}
	}()
	mux := http.NewServeMux()
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, _ *http.Request) { fmt.Fprint(w, `{"status":"ok"}`) })
	mux.HandleFunc("POST /events", s.postEvents)
	log.Info("ingest listening", "addr", ":8080")
	if err := http.ListenAndServe(":8080", mux); err != nil {
		log.Error("server", "err", err)
		os.Exit(1)
	}
}
