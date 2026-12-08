package main

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"
)

const schema = `
CREATE TABLE IF NOT EXISTS rules (
  id SERIAL PRIMARY KEY, name TEXT UNIQUE NOT NULL, event_name TEXT NOT NULL,
  threshold INT NOT NULL, window_seconds INT NOT NULL);
CREATE TABLE IF NOT EXISTS incidents (
  id SERIAL PRIMARY KEY, rule TEXT NOT NULL, opened_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  status TEXT NOT NULL DEFAULT 'open', count BIGINT NOT NULL DEFAULT 0);
INSERT INTO rules (name, event_name, threshold, window_seconds)
  VALUES ('error-spike', 'error', 500, 60) ON CONFLICT (name) DO NOTHING;`

// Store keeps rules and incidents in Postgres.
type Store struct{ pool *pgxpool.Pool }

func (s *Store) Migrate(ctx context.Context) error {
	_, err := s.pool.Exec(ctx, schema)
	return err
}

func (s *Store) Rules(ctx context.Context) ([]Rule, error) {
	rows, err := s.pool.Query(ctx, "SELECT id, name, event_name, threshold, window_seconds FROM rules ORDER BY id")
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []Rule
	for rows.Next() {
		var r Rule
		if err := rows.Scan(&r.ID, &r.Name, &r.EventName, &r.Threshold, &r.WindowSeconds); err != nil {
			return nil, err
		}
		out = append(out, r)
	}
	return out, rows.Err()
}

// Apply opens an incident when the rule is breached and none is open, and resolves open ones when it is not.
// It returns true when a new incident was opened.
func (s *Store) Apply(ctx context.Context, rule Rule, count int64) (bool, error) {
	if !Breach(count, rule.Threshold) {
		_, err := s.pool.Exec(ctx, "UPDATE incidents SET status='resolved' WHERE rule=$1 AND status='open'", rule.Name)
		return false, err
	}
	tag, err := s.pool.Exec(ctx, `INSERT INTO incidents (rule, count) SELECT $1, $2
		WHERE NOT EXISTS (SELECT 1 FROM incidents WHERE rule=$1 AND status='open')`, rule.Name, count)
	if err != nil {
		return false, err
	}
	return tag.RowsAffected() == 1, nil
}
