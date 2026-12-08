# Proof index

## Phase 1, local (Docker Compose on one PC)

| File | What it proves |
|---|---|
| `phase1-local/screenshots/01-dashboard.png` | Next.js dashboard with seeded data, chart, filters, no incident |
| `phase1-local/screenshots/02-incidents.png` | After 1,000 events: chart jumped, Vue panel shows the incident card |
| `phase1-local/screenshots/03-storybook.png` | Storybook component library (Tailwind components) |
| `phase1-local/screenshots/04-filter-error.png` | Redux filter set to `error`: TanStack Query refetched the series |
| `phase1-local/tests/vitest.txt` | Type check and Vitest: components, Redux slice, Zustand store |
| `phase1-local/tests/go-test.txt` | Go vet and the threshold-rule unit test |
| `phase1-local/tests/storybook.txt` (+ `storybook-junit.xml`) | Storybook visual snapshot layer (6 stories) |
| `phase1-local/tests/e2e.txt` (+ `e2e-junit.xml`) | Playwright flow: 1,000 events, chart and incident card within 5 s, filter refetch |
| `phase1-local/logs/headline.txt` | Headline check from the shell: POST 1,000 events, chart and incident update in about 1 s |
| `phase1-local/logs/api.txt` | REST API responses (`/api/rules`, `/incidents`, `/stats`, `/series`) |
| `phase1-local/logs/clickhouse-query.txt` | ClickHouse counts per event name and per minute; Postgres rules and incidents |
| `phase1-local/logs/ingest.txt` | Go ingest structured JSON logs (batches, incident opened) |

## Phase 2, Azure (Container Apps, private PostgreSQL, ClickHouse, Blob static site)

| File | What it proves |
|---|---|
| `phase2-cloud/screenshots/01-cloud-dashboard.png` | The dashboard served from Azure Container Apps |
| `phase2-cloud/screenshots/02-cloud-incidents.png` | Headline behaviour on Azure: chart spike and incident card |
| `phase2-cloud/screenshots/03-cloud-storybook.png` | Storybook served from Azure Blob static website hosting |
| `phase2-cloud/screenshots/04-cloud-filter-error.png` | Filter flow on Azure |
| `phase2-cloud/tests/e2e.txt` (+ junit) | The same Playwright flow run against the Azure endpoints |
| `phase2-cloud/logs/cloud-headline.txt` | Smoke test on Azure: 1,000 events, update in under 1 s |
| `phase2-cloud/logs/cloud-api.txt`, `ingest.txt` | API output and Go service logs from Azure |
| `phase2-cloud/logs/app-insights.txt` | Application Insights custom events sent by the Go service |
| `phase2-cloud/resources.txt` | Deployed resources, private-only PostgreSQL, the file-share listing with the CSV export |

## Phase 3, destroy

| File | What it proves |
|---|---|
| `phase3-destroy/destroy.txt` | Terraform destroyed 22 resources, group gone |
| `phase3-destroy/verify-destroyed.txt` | Group, PostgreSQL, Container Apps, registry, storage, Log Analytics: none left (exit 0) |
