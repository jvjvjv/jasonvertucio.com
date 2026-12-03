## Why

The Pipeline funnel on Application Metrics counts ghosted applications in every stage they reached, but nothing marks them. "58 applied" can't be told apart from 58 applications that are still alive, and the chart doesn't show at which stage companies go silent.

## What Changes

- Each funnel bar is split in two: the applications that reached the stage and are not ghosted keep the stage colour, and those that are now ghosted form a grey segment at the end of the same bar.
- A bar with ghosted applications is labelled with its total and the ghosted count, for example `58 (22 ghosted)`. A bar with none is labelled with its total, as today. On a narrow card every bar is labelled with its total alone.
- The funnel's tooltip states the stage total and the ghosted count.
- "Ghosted" means the same as the Outcomes chart's Ghosted bucket, so the Applied bar's ghosted count always equals that slice.
- Stage totals, KPI cards, Outcomes, cycle times and the Timeline do not change.

Not part of this change: the missing "Ghosted" slice on the production Outcomes chart. The code already draws that slice for any application whose status is `ghosted`. The likely cause is that no application has been marked yet, because `applications:mark-ghosted` has not run in production (not verified). It is covered here only as a developer-owned deploy step.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `application-metrics`: adds a requirement that the pipeline funnel shows how many applications in each stage are ghosted.

## Impact

- **Backend:** `App\Services\ApplicationMetricsService::funnel()` adds a `ghosted` count to each row. The key is additive.
- **Frontend:** `resources/js/admin/pages/employment/metrics/Index.tsx` draws the funnel as a stacked bar.
- **Tests:** `tests/Feature/ApplicationMetricsTest.php`.
- **Docs:** `.claude/context/applications.md`.
- **Database, dependencies, configuration:** none. No new env variable.
- **Operations (developer-owned):** the grey segments appear only once applications are stored as `ghosted`, so production needs `applications:mark-ghosted` to have run.
