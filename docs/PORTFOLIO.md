# Analytics Dashboard Hub

A product-analytics dashboard with live incident status, built to show a full front-end and back-end stack end to end: Next.js and React on the front, a Vue micro-frontend, a Go ingest service, Postgres and ClickHouse for data, and an Azure deployment from Terraform.

## The problem

Growth and reliability teams look at two things: how many events are coming in, and whether something is wrong. They usually live in different tools. Here one page shows a per-minute chart (ClickHouse) and an incident panel (Postgres), and a rule opens an incident when error events spike.

**Headline behaviour:** post 1,000 events to the Go ingest service; within a second the chart jumps and an incident card appears. Measured 0.8 s locally and 0.9 s on Azure.

## Architecture

```mermaid
flowchart LR
  U[Next.js dashboard<br/>React, TanStack Query, Zustand, Redux Toolkit] --> API[Node route handlers]
  API --> PG[(PostgreSQL 16<br/>rules, incidents)]
  API --> CH[(ClickHouse<br/>events)]
  U --> V[Vue 3 incident panel<br/>web component]
  V --> API
  E[Event source] -->|POST /events| G[Go ingest]
  G --> CH
  G -->|threshold rule| PG
  G -.->|custom events| AI[Application Insights]
```

On Azure: Container Apps run the web app, the Go service and ClickHouse (internal ingress only). PostgreSQL Flexible Server is reachable only inside a VNet. Images come from ACR. The Storybook build is served from a Blob static website. Everything is created by Terraform (azurerm).

## Stack and where it shows up

| Requirement | Where |
|---|---|
| Next.js 15, React 18, TypeScript, Tailwind | `web/` |
| TanStack Query, Zustand, Redux Toolkit | server state in `Dashboard.tsx`, UI state in `state/ui.ts`, filters in `state/filters.ts` (the one Redux slice) |
| Vue 3 micro-frontend | `panel/`, a custom element built with Vite, mounted by the Next page |
| Go service | `ingest/` (batch endpoint, threshold rule, JSON logs) |
| PostgreSQL, ClickHouse | rules and incidents, events |
| REST APIs | `web/app/api/*`, Go `POST /events` |
| Vitest, Playwright, Storybook visual tests | `web/`, run by `scripts/test-all.sh` and in CI |
| Docker, Azure Container Apps, ACR, Azure Database for PostgreSQL, Blob static hosting, Application Insights | `infra/`, `docker-compose.yml` |
| Terraform, GitHub Actions | `infra/`, `.github/workflows/ci.yml` |

## Screenshots

Local, before and after the 1,000 events:

![dashboard](../proof/phase1-local/screenshots/01-dashboard.png)
![incident](../proof/phase1-local/screenshots/02-incidents.png)

On Azure:

![cloud incident](../proof/phase2-cloud/screenshots/02-cloud-incidents.png)
![cloud storybook](../proof/phase2-cloud/screenshots/03-cloud-storybook.png)

The full list is in [proof/README.md](../proof/README.md).

## What was hard

- **ClickHouse on Azure Files.** The plan put ClickHouse data on a file share. MergeTree renames table directories, and SMB refused (`rename: Permission denied`). Table data now sits on an ephemeral volume, and the share is mounted as `user_files`, receiving a CSV export of the events table from the Go service (visible in `proof/phase2-cloud/resources.txt`).
- **PostgreSQL size.** The smallest Burstable sizes returned `SkuNotAvailable` in the region for this subscription even though the SKU list showed them; General Purpose D2ds_v4 worked.
- **Storybook visual tests across operating systems.** Fonts render differently on Windows and Linux, so baselines are stored per platform and CI generated the Linux ones.
- **Container Apps network details.** The environment subnet must be delegated to `Microsoft.App/environments`; a failed PostgreSQL create leaves a server behind that Terraform does not know, so retries needed a manual delete.

## Cloud cost

The stack ran for about one hour of useful life (the first attempts failed early, before the expensive resources). Estimate under USD 2: PostgreSQL D2ds_v4 and the Container Apps are most of it. No NAT gateway, firewall or HA. Log Analytics retention is the 30-day minimum, deleted with the group.

## Reproduce

```bash
scripts/dev-up.sh && scripts/test-all.sh            # local
scripts/deploy.sh && scripts/capture-proof.sh phase2 # Azure (needs az login)
scripts/destroy.sh && scripts/verify-destroyed.sh
```
