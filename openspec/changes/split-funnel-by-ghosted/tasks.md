## 1. Funnel counts

- [x] 1.1 Add failing tests to `tests/Feature/ApplicationMetricsTest.php` for the funnel's `ghosted` count: ghosted after applying, ghosted after an interview, replied after ghosting, every application in a stage ghosted, Applied's `ghosted` equal to the Ghosted outcome, and a period too recent for a ghosted rate. Use `DatabaseTransactions`, never `RefreshDatabase`. Verify with `php artisan test --compact tests/Feature/ApplicationMetricsTest.php` that the new tests fail
- [x] 1.2 Add `ghosted` to each row of `ApplicationMetricsService::funnel()` using `outcome()`, and update the array shapes in its PHPDoc. Verify that `php artisan test --compact --filter='Metrics'` passes

## 2. Funnel chart

- [x] 2.1 In `metrics/Index.tsx`, add `ghosted` to `FunnelRow` and draw the funnel as a `BarStack` with a stage-coloured segment and a grey ghosted segment (design decision 2). Verify that `npm run build` succeeds and the grey segment does not take the stage colour
- [x] 2.2 Add the two labels and the right margin (design decision 3). Verify in the browser that stages with no ghosted, some ghosted, all ghosted and no applications are each labelled as the spec says, at desktop width and with the card at 320px
- [x] 2.3 Replace the funnel tooltip content so it shows total and ghosted. Verify by hovering a stage with ghosted applications and one without
- [x] 2.4 On a narrow card, label ghosted stages with the total alone (design decision 3). Verify in the browser at desktop and 320px widths, and show the developer the narrow screenshot

## 3. Docs and review

- [x] 3.1 Note the funnel split and the shared definition of "ghosted" in `.claude/context/applications.md`. Verify the text matches the delta spec
- [x] 3.2 Do a frontend design pass and show the developer screenshots of the funnel before anything reaches `develop`. Verify the developer has approved
- [x] 3.3 Run the `laravel-reviewer` agent over the diff and address its findings, then verify `php artisan test --compact --filter='Application|Metrics|Ghost'` is green. Ask the developer whether to run the full suite

## 4. Deploy (developer-owned, do not run)

- [ ] 4.1 Developer: confirm production has the ghosting release, then run `php artisan applications:mark-ghosted --dry-run`, review the list and run it without `--dry-run`. Verify the Outcomes chart shows a Ghosted slice and the funnel shows grey segments
- [ ] 4.2 Developer: confirm the `schedule:run` cron entry exists in production, so later applications are marked daily. Verify with `crontab -l` for the user that runs the scheduler
