package main

import "testing"

func TestBreach(t *testing.T) {
	if Breach(500, 500) {
		t.Fatal("count equal to the threshold must not breach")
	}
	if !Breach(1000, 500) {
		t.Fatal("1,000 events against a threshold of 500 must breach")
	}
}
