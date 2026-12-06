# SPECS.md: Analytics Dashboard Hub

## 1. Summary

Growth and reliability teams watch a dashboard. The Go service ingests events into ClickHouse and raises incidents in Postgres when a threshold is crossed. The Next.js app shows charts, filters and the incident panel built in Vue.

**Demo story:**
1. Open the dashboard with seeded data.
2. Post 1,000 events to the Go ingest service.
3. See the chart refresh and an incident card appear in the Vue panel.
4. Change filters; the Redux slice updates the query.
5. Open Storybook for the component library; repeat on Azure.

## 2. Requirement coverage matrix

Each row is a requirement found in the mapped jobs, in generic words (no company names). `Covered by` points to code or config. `Proof` points to a file in `proof/`.

| Requirement | Covered by | Proof |
|---|---|---|
| Next.js, React, TypeScript | `web/` | `screenshots/01-dashboard.png` |
| Tailwind CSS design system | `web/components` | `screenshots/03-storybook.png` |
| TanStack Query, Zustand, Redux Toolkit | `web/state` | `tests/vitest.txt` |
| Vue.js | `panel/` | `screenshots/02-incidents.png` |
| Go backend service | `ingest/` | `tests/go-test.txt` |
| PostgreSQL and ClickHouse | `ingest`, `web/api` | `logs/clickhouse-query.txt` |
| REST APIs | `web/app/api` | `logs/api.txt` |
| Component and visual testing (Storybook) | `.storybook/` | `tests/storybook.txt` |
| Azure deployment with IaC | `infra/` | `phase2-cloud/resources.txt` |
| CI/CD | `.github/workflows` | `phase1-local/tests/` |

Mapped jobs (internal, kept out of the repo): 20, 32, 29, 30, 18, 19. Headline items: Next.js + React + TypeScript, Vue, Go, Postgres and ClickHouse, Azure.

## 3. Architecture

```mermaid
flowchart LR
  U[Next.js dashboard] --> API[Node route handlers]
  API --> PG[(Postgres)]
  API --> CH[(ClickHouse)]
  U --> V[Vue incident panel]
  E[Event source] -->|HTTP| G[Go ingest]
  G --> CH
  G -->|threshold| PG
```

## 4. Repository layout

```
web/                   Next.js app, components, state
panel/                 Vue incident panel
ingest/                Go service
.storybook/
infra/                 Terraform
scripts/  docs/  tests/  proof/
```

## 5. Features (end-to-end)

### F1: Dashboard
- Charts for events per minute, filters, date range.
- **Accept:** Chart renders seeded data.

### F2: Go ingest
- `POST /events` batch endpoint writes to ClickHouse.
- **Accept:** 1,000 events are counted.

### F3: Incidents
- Threshold rule creates an incident row; Vue panel lists them.
- **Accept:** An incident card appears.

### F4: State
- TanStack Query for data, Zustand for UI, Redux Toolkit for filters.
- **Accept:** Filter change refetches data.

### F5: Storybook
- Stories and visual snapshots for shared components.
- **Accept:** Snapshot test passes.

## 6. Data model

- `events(ts, source, name, value)` in ClickHouse
- `incidents(id, rule, opened_at, status)` in Postgres
- `rules(id, name, threshold)` in Postgres

## 7. Interfaces

- **HTTP (Go):** `POST /events`, `GET /healthz`.
- **HTTP (Node):** `/api/series`, `/api/incidents`, `/api/rules`.

## 8. Test plan

| Layer | Test |
|---|---|
| unit | components and the Go threshold rule |
| visual | Storybook snapshots |
| e2e | Playwright posts events and sees the incident |
| smoke (cloud) | same flow on Azure |

## 9. Phase 1: Local

Docker Compose runs Postgres, ClickHouse, the Go ingest service and the Next.js app.

- [ ] `tests/`: test reports for every layer in §8
- [ ] `logs/`: output of the headline check and each requirement log named in §2
- [ ] `screenshots/01-...png` onward: one per screenshot named in §2, named NN-what-it-shows

## 10. Phase 2: Cloud (Azure)

| Local | Azure |
|---|---|
| Postgres container | Azure Database for PostgreSQL |
| ClickHouse container | Container Apps with Azure Files volume |
| app containers | Container Apps |
| local registry | ACR |
| local logs | Application Insights |

`scripts/deploy.sh`:
1. `terraform apply` in `infra/`
2. push images to ACR
3. migrate and seed
4. post 1,000 events and capture the dashboard

- [ ] `screenshots/01-cloud-....png` for the headline behaviour on the cloud
- [ ] `logs/` smoke output, `resources.txt`

## 11. Phase 3: Destroy

Run `scripts/destroy.sh` (nothing blocks `terraform destroy`; delete the resource group as a fallback, then `terraform destroy`). `verify-destroyed.sh` checks for no the resource group, Postgres servers, Container Apps environments, registries and storage accounts.

## 12. Out of scope

Auth, real analytics pipelines, long retention, accessibility audits.
