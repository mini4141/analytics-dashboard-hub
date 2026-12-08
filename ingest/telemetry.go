package main

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"strings"
	"time"
)

// Insights sends custom events to Application Insights through its public track endpoint.
// It does nothing when no connection string is set (local runs).
type Insights struct{ key, endpoint string }

func newInsights(conn string) *Insights {
	if conn == "" {
		return nil
	}
	i := &Insights{endpoint: "https://dc.services.visualstudio.com"}
	for _, kv := range strings.Split(conn, ";") {
		k, v, _ := strings.Cut(kv, "=")
		switch k {
		case "InstrumentationKey":
			i.key = v
		case "IngestionEndpoint":
			i.endpoint = strings.TrimRight(v, "/")
		}
	}
	return i
}

func (i *Insights) Event(ctx context.Context, name string, props map[string]string, measures map[string]float64) {
	if i == nil || i.key == "" {
		return
	}
	body, _ := json.Marshal(map[string]any{
		"name": "Microsoft.ApplicationInsights.Event", "time": time.Now().UTC().Format(time.RFC3339Nano), "iKey": i.key,
		"tags": map[string]string{"ai.cloud.role": "ingest"},
		"data": map[string]any{"baseType": "EventData", "baseData": map[string]any{"ver": 2, "name": name, "properties": props, "measurements": measures}},
	})
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, i.endpoint+"/v2/track", bytes.NewReader(body))
	if err != nil {
		return
	}
	req.Header.Set("Content-Type", "application/json")
	if res, err := http.DefaultClient.Do(req); err == nil {
		res.Body.Close()
	}
}
