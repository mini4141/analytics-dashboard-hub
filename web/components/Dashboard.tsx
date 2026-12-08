"use client";
import { useQuery } from "@tanstack/react-query";
import Script from "next/script";
import { createElement, useState } from "react";
import { setName, setRange } from "@/state/filters";
import { useAppDispatch, useAppSelector } from "@/state/store";
import { useUi } from "@/state/ui";
import { Button } from "./Button";
import { EventsChart, type Point } from "./EventsChart";
import { FilterBar } from "./FilterBar";
import { StatCard } from "./StatCard";

type Series = { points: Point[]; total: number };
type Rule = { id: number; name: string; event_name: string; threshold: number; window_seconds: number };

export function Dashboard() {
  const filters = useAppSelector((s) => s.filters);
  const dispatch = useAppDispatch();
  const { paused, toggle } = useUi();
  const [sent, setSent] = useState("");
  const live = paused ? false : 2000;

  const series = useQuery({
    queryKey: ["series", filters],
    queryFn: async (): Promise<Series> => (await fetch(`/api/series?name=${filters.name}&range=${filters.rangeMinutes}`)).json(),
    refetchInterval: live,
  });
  const rules = useQuery({
    queryKey: ["rules"],
    queryFn: async (): Promise<{ rules: Rule[] }> => (await fetch("/api/rules")).json(),
  });

  async function simulate() {
    setSent("sending...");
    const res = await fetch("/api/simulate", { method: "POST", body: JSON.stringify({ count: 1000, name: "error" }) });
    setSent(res.ok ? "1,000 error events sent" : "send failed");
  }

  return (
    <main className="mx-auto max-w-5xl space-y-6 p-6">
      <header className="flex items-center justify-between">
        <h1 className="text-2xl font-bold">Analytics Dashboard Hub</h1>
        <div className="flex items-center gap-2">
          <span className="text-sm text-slate-500" data-testid="sent">{sent}</span>
          <Button variant="ghost" onClick={toggle}>{paused ? "Resume live" : "Pause live"}</Button>
          <Button onClick={simulate}>Send 1,000 error events</Button>
        </div>
      </header>
      <FilterBar value={filters} onName={(n) => dispatch(setName(n))} onRange={(m) => dispatch(setRange(m))} />
      <div className="grid grid-cols-3 gap-4">
        <StatCard id="total" label={`Events, last ${filters.rangeMinutes} min`} value={series.data?.total ?? "..."} />
        <StatCard label="Filter" value={filters.name} />
        <StatCard label="Rule" value={rules.data?.rules[0] ? `${rules.data.rules[0].event_name} > ${rules.data.rules[0].threshold} / ${rules.data.rules[0].window_seconds}s` : "..."} />
      </div>
      <EventsChart points={series.data?.points ?? []} />
      <section>
        <h2 className="mb-2 text-lg font-semibold">Incidents</h2>
        {/* Vue 3 micro-frontend, built from panel/ as a web component */}
        {createElement("incident-panel")}
        <Script src="/incident-panel.js" strategy="afterInteractive" />
      </section>
    </main>
  );
}
