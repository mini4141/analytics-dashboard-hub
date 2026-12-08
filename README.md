# Analytics Dashboard Hub

[![ci](https://github.com/mini4141/analytics-dashboard-hub/actions/workflows/ci.yml/badge.svg)](https://github.com/mini4141/analytics-dashboard-hub/actions/workflows/ci.yml)

One dashboard for growth numbers and incident status. A Next.js (React, TypeScript, Tailwind) app charts events from ClickHouse, a Go service ingests events and opens incidents in Postgres, and a Vue 3 panel (a web component) shows them. Headline behaviour: post 1,000 events to the Go ingest service and the chart and an incident card update within seconds.

```mermaid
flowchart LR
  U[Next.js dashboard<br/>React, TanStack Query, Zustand, Redux Toolkit] --> API[Node route handlers]
  API --> PG[(Postgres 16)]
  API --> CH[(ClickHouse)]
  U --> V[Vue 3 incident panel<br/>web component]
  V --> API
  E[Event source] -->|POST /events| G[Go ingest]
  G --> CH
  G -->|threshold rule| PG
```

## Quickstart (Docker Desktop, Git Bash)

```bash
scripts/dev-up.sh        # Postgres, ClickHouse, Go ingest (seeds demo data), Next.js app
open http://localhost:3000
scripts/test-all.sh      # Vitest, Go test, Storybook visual snapshots, Playwright flow
scripts/dev-down.sh
```

The "Send 1,000 error events" button posts through the app to the Go ingest service; or `scripts/smoke.sh http://localhost:3000 http://localhost:8081`.

## Azure (Terraform, deployed from this PC)

```bash
scripts/deploy.sh                 # ACR, Container Apps, private PostgreSQL, ClickHouse on Azure Files, Blob static site for Storybook
scripts/capture-proof.sh phase2
scripts/destroy.sh && scripts/verify-destroyed.sh
```

The stack is meant to live for about an hour. GitHub Actions only builds and tests; it holds no cloud credentials.

## More

- [proof/README.md](proof/README.md): index of tests, logs and screenshots
- [docs/PORTFOLIO.md](docs/PORTFOLIO.md): write-up
- [docs/DECISIONS.md](docs/DECISIONS.md), [docs/AI_USAGE.md](docs/AI_USAGE.md)

Layout: `web/` Next.js, `panel/` Vue, `ingest/` Go, `infra/` Terraform, `scripts/`, `proof/`.
