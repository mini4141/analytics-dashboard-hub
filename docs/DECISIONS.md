# Decisions

- 2026-12-08: npm instead of pnpm. Reason: the Node 20 images do not ship the host's pnpm 12; npm with lockfiles gives the same reproducibility.
- 2026-12-08: Go builds and tests run in `golang:1.23-alpine` with the module cache in the named volume `adh-gomod`. Reason: keeps the host free of Go caches (host has Go 1.27).
- 2026-12-08: Go ingest talks to ClickHouse over its HTTP interface and Application Insights over its public track endpoint. Reason: no extra SDKs, one small dependency (pgx).
- 2026-12-08: the Vue panel is built with Vite as a custom element (`<incident-panel>`) into one script served by Next.js.
- 2026-12-08: charts are drawn as SVG by a small React component. Reason: breadth over depth; no chart library needed.
- 2026-12-08: incident rule is evaluated after every batch and every 5 s; an open incident resolves when the count falls under the threshold.
- 2026-12-08: Storybook visual snapshots use Playwright `toHaveScreenshot` on the built Storybook, baselines stored without a platform suffix (3% tolerance) so Windows and CI share them.
- 2026-12-08: Playwright uses the installed Chrome locally (`PW_CHANNEL=chrome`) and bundled Chromium in CI.
- 2026-12-08: Storybook static build is hosted on Azure Blob static website (the "Static Web Apps or Blob static hosting" item).
- 2026-12-08: `jsx: preserve` stays in tsconfig for Next.js; Storybook's Vite config switches esbuild to the automatic JSX runtime.
- 2026-12-09: PostgreSQL B1ms and B2s returned SkuNotAvailable in southeastasia for this subscription; using General Purpose D2ds_v4. Container Apps subnet is delegated to Microsoft.App/environments (required by the service).
- 2026-12-09: ClickHouse data on Azure Files failed (`rename: Permission denied` on the SMB share, MergeTree renames directories). Data directory is now an EmptyDir volume; the Azure Files share is mounted as ClickHouse user_files and receives a CSV export of the events table from the ingest service. PostgreSQL B2s also returned SkuNotAvailable; General Purpose D2ds_v4 works (about USD 0.15/h).
