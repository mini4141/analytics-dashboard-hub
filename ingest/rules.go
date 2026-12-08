package main

// Breach reports whether the number of matching events in the rule window crosses the threshold.
func Breach(count, threshold int64) bool { return count > threshold }

// Rule is a threshold rule stored in Postgres.
type Rule struct {
	ID            int
	Name          string
	EventName     string
	Threshold     int64
	WindowSeconds int
}
