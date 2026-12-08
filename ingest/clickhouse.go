package main

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strconv"
	"strings"
	"time"
)

// CH talks to ClickHouse over its HTTP interface.
type CH struct {
	URL, User, Password string
	HTTP                *http.Client
}

func (c *CH) do(ctx context.Context, query string, params url.Values, body io.Reader) ([]byte, error) {
	q := url.Values{}
	q.Set("query", query)
	q.Set("date_time_input_format", "best_effort")
	for k, v := range params {
		q[k] = v
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, c.URL+"/?"+q.Encode(), body)
	if err != nil {
		return nil, err
	}
	req.SetBasicAuth(c.User, c.Password)
	res, err := c.HTTP.Do(req)
	if err != nil {
		return nil, err
	}
	defer res.Body.Close()
	out, _ := io.ReadAll(res.Body)
	if res.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("clickhouse %d: %s", res.StatusCode, strings.TrimSpace(string(out)))
	}
	return out, nil
}

func (c *CH) Migrate(ctx context.Context) error {
	_, err := c.do(ctx, `CREATE TABLE IF NOT EXISTS events (
		ts DateTime64(3, 'UTC'), source LowCardinality(String), name LowCardinality(String), value Float64
	) ENGINE = MergeTree ORDER BY ts`, nil, nil)
	return err
}

func (c *CH) Insert(ctx context.Context, ndjson []byte) error {
	_, err := c.do(ctx, "INSERT INTO events FORMAT JSONEachRow", nil, bytes.NewReader(ndjson))
	return err
}

func (c *CH) Count(ctx context.Context, name string, windowSeconds int) (int64, error) {
	out, err := c.do(ctx, "SELECT count() FROM events WHERE name = {n:String} AND ts > now64(3) - INTERVAL {w:UInt32} SECOND",
		url.Values{"param_n": {name}, "param_w": {strconv.Itoa(windowSeconds)}}, nil)
	if err != nil {
		return 0, err
	}
	return strconv.ParseInt(strings.TrimSpace(string(out)), 10, 64)
}

func (c *CH) Total(ctx context.Context) (int64, error) {
	out, err := c.do(ctx, "SELECT count() FROM events", nil, nil)
	if err != nil {
		return 0, err
	}
	return strconv.ParseInt(strings.TrimSpace(string(out)), 10, 64)
}

func newCH(url, user, pass string) *CH {
	return &CH{URL: strings.TrimRight(url, "/"), User: user, Password: pass, HTTP: &http.Client{Timeout: 20 * time.Second}}
}

// Export writes the events table as CSV into ClickHouse's user_files directory (an Azure Files share in the cloud).
func (c *CH) Export(ctx context.Context, file string) error {
	_, err := c.do(ctx, "INSERT INTO FUNCTION file('"+file+"', 'CSV') SELECT * FROM events SETTINGS engine_file_truncate_on_insert = 1", nil, nil)
	return err
}
