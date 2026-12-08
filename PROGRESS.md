# PROGRESS

Operation 4 started 2026-12-08. Cloud window: 2026-12-08T16:57:16Z to 2026-12-08T18:13:57Z (first attempts failed early; full stack up about 17:35Z to 17:55Z), destroyed and verified

## Disk baseline (2026-12-08, before any work)
- Free space on C: 45.86 GB
- `docker system df`: Images 3 (2.842 GB), Containers 3, Local Volumes 10 (375 MB), Build cache 0
- Containers: roblox-trend-analytics-postgres-1, casebook-embeddings, casebook-vector-db (not ours)
- Networks: bridge, casebook_default, host, kind, none, roblox-trend-analytics_default
- kind clusters: none
- `docker_data.vhdx` before: 10.61 GB
- Host toolchain: node 24, npm 11, go 1.27 (not used, Go runs in a container), terraform 1.17, az, gh. Nothing installed with winget.
- Compose project name / label: `adh`. npm cache and Terraform plugin cache are redirected into `.local/` (removed at the end).

## Checklist

### Coverage matrix (SPECS section 2)
- [x] Next.js, React, TypeScript: `web/`, `screenshots/01-dashboard.png`
- [x] Tailwind CSS design system: `web/components`, `screenshots/03-storybook.png`
- [x] TanStack Query, Zustand, Redux Toolkit: `web/state`, `tests/vitest.txt`
- [x] Vue.js: `panel/`, `screenshots/02-incidents.png`
- [x] Go backend service: `ingest/`, `tests/go-test.txt`
- [x] PostgreSQL and ClickHouse: `logs/clickhouse-query.txt`
- [x] REST APIs: `web/app/api`, `logs/api.txt`
- [x] Storybook visual tests: `web/.storybook`, `tests/storybook.txt`
- [x] Azure deployment with IaC: `infra/`, `phase2-cloud/resources.txt`
- [x] CI/CD: `.github/workflows/ci.yml`

### Phase 0 and 1
- [x] README, PROGRESS, docs/DECISIONS.md, .gitignore, .gitattributes, .env.example, CI workflow
- [x] F1 dashboard, F2 Go ingest, F3 incidents, F4 state, F5 Storybook
- [x] `scripts/test-all.sh` green (4 layers)
- [x] CI green on main
- [x] tests/, logs/, screenshots/ per SPECS section 9

### Phase 2
- [x] `screenshots/01-cloud-dashboard.png` and the other cloud screenshots
- [x] logs/ smoke output, resources.txt

### Phase 3
- [x] `destroy.sh` and `verify-destroyed.sh` (exit 0), output in `proof/phase3-destroy/`

### Phase 4
- [x] README, `docs/PORTFOLIO.md`, `proof/README.md`, `docs/AI_USAGE.md`

### Deviations
- PostgreSQL General Purpose D2ds_v4 (B1ms and B2s unavailable). ClickHouse data on an EmptyDir volume, Azure Files mounted as user_files (SMB refuses directory renames). npm instead of pnpm. See docs/DECISIONS.md.
