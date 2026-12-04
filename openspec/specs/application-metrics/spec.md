# application-metrics

## Purpose

Summarizes how the site owner's job applications are progressing — volume, funnel, outcomes and cycle times — over a chosen period.

## Requirements

### Requirement: Metrics count applied Applications

The Application Metrics dashboard SHALL count every non-deleted Application that has an `applied` status-history entry, whether it used a targeted resume or the main resume, dating each by its earliest `applied` entry.

#### Scenario: Main-resume application counted

- **WHEN** an application was applied to with the main resume
- **THEN** it is included in the KPIs, funnel, outcomes, over-time chart, cycle times and timeline

#### Scenario: Unapplied application excluded

- **WHEN** an application is in `draft` or `passed` status with no `applied` entry
- **THEN** it is not included in any metric

### Requirement: Date filtering

The dashboard SHALL offer the presets Last 30 days, Last 90 days, This year and All time, plus a custom from/to date range, defaulting to All time. The selected period SHALL restrict every section of the dashboard to applications whose applied date falls within it, inclusive of both end dates. The selected period SHALL be reflected in the page URL.

#### Scenario: Default view

- **WHEN** the admin opens the dashboard with no period chosen
- **THEN** All time is selected and every applied application is counted

#### Scenario: Preset selected

- **WHEN** the admin selects Last 30 days
- **THEN** every section counts only applications applied to within the last 30 days

#### Scenario: Custom range

- **WHEN** the admin sets a from date and a to date
- **THEN** every section counts only applications applied to on or between those dates
- **AND** no preset is shown as selected

#### Scenario: Open-ended custom range

- **WHEN** the admin sets only a from date
- **THEN** every section counts applications applied to on or after that date

#### Scenario: Invalid range

- **WHEN** the requested from date is after the to date, or either is not a date
- **THEN** the dashboard reports a validation error and does not show misleading figures

#### Scenario: Period with no applications

- **WHEN** no application was applied to within the selected period
- **THEN** the dashboard shows zero counts and empty states rather than an error

#### Scenario: Reload keeps the period

- **WHEN** the admin reloads the page after choosing a period
- **THEN** the same period is still selected

### Requirement: Timeline is collapsed by default

The dashboard SHALL present the Timeline inside an accordion that is collapsed when the page loads, and that expands to show the timeline for the selected period.

#### Scenario: Initial load

- **WHEN** the dashboard loads
- **THEN** the Timeline accordion is collapsed and the timeline is not visible

#### Scenario: Expanding the timeline

- **WHEN** the admin expands the Timeline accordion
- **THEN** the timeline is shown for the applications in the selected period

### Requirement: Ghosted rate availability

The dashboard SHALL treat the ghosted rate as not applicable when the selected period's start date is on or after the date that is the configured ghosted threshold number of days before today, because applications in such a period have not had time to go ghosted. When it is not applicable, the Ghosted card SHALL remain in the KPI row, appear greyed out, show "—" instead of a percentage, and state why. A period with no start date SHALL always have an applicable ghosted rate. The other KPI cards, the Outcomes chart and the Timeline SHALL NOT change because of this rule.

#### Scenario: Last 30 days with the default threshold

- **WHEN** the ghosted threshold is 30 days and the admin selects Last 30 days
- **THEN** the Ghosted card is greyed out, shows "—" and states why

#### Scenario: Switching to a longer preset

- **WHEN** the ghosted threshold is 30 days and the admin switches from Last 30 days to Last 90 days
- **THEN** the Ghosted card returns to its normal appearance and shows a percentage, without a full page reload

#### Scenario: All time

- **WHEN** the admin views All time
- **THEN** the Ghosted card shows its normal appearance and a percentage

#### Scenario: Threshold longer than the preset

- **WHEN** the ghosted threshold is 60 days and the admin selects Last 30 days
- **THEN** the Ghosted card is greyed out

#### Scenario: Threshold shorter than the preset

- **WHEN** the ghosted threshold is 14 days and the admin selects Last 30 days
- **THEN** the Ghosted card shows its normal appearance and a percentage

#### Scenario: Custom range starting inside the threshold

- **WHEN** the admin sets a from date that is exactly the threshold number of days before today, or later
- **THEN** the Ghosted card is greyed out

#### Scenario: Custom range starting before the threshold

- **WHEN** the admin sets a from date one day earlier than the threshold number of days before today
- **THEN** the Ghosted card shows its normal appearance and a percentage, including when the to date is recent

#### Scenario: Custom range with no start date

- **WHEN** the admin sets only a to date
- **THEN** the Ghosted card shows its normal appearance

#### Scenario: Older period with no applications

- **WHEN** the selected period starts before the threshold and contains no applications
- **THEN** the Ghosted card shows "—" like the other rate cards, with its normal appearance and no reason text

#### Scenario: Application on the period's first day already past the threshold

- **WHEN** a period is too recent for a ghosted rate, and an application applied to on its first day has been silent for longer than the threshold
- **THEN** the Ghosted card is still greyed out
- **AND** the Outcomes chart and the Timeline still show that application as ghosted

### Requirement: Withdrawn applications in metrics

An application the admin withdrew SHALL remain a counted applied application, and SHALL be reported as its own outcome rather than as rejected, ghosted or in progress. Withdrawing SHALL NOT count as a response from the employer. An application withdrawn after it reached a later stage SHALL still count toward that stage in the funnel and in the rates that stage drives.

#### Scenario: Withdrawn outcome

- **WHEN** the selected period contains an application whose history is `applied` then `withdrawn`
- **THEN** the Outcomes chart shows it under a "Withdrawn" bucket
- **AND** it is not counted as rejected, ghosted or in progress

#### Scenario: Withdrawn stays in the totals

- **WHEN** the selected period contains one withdrawn application and one other applied application
- **THEN** Total Applied is 2 and every rate is computed over both

#### Scenario: Withdrawing is not a response

- **WHEN** an application's history is `applied` then `withdrawn`
- **THEN** it does not raise the response rate
- **AND** it contributes nothing to the average days to first response

#### Scenario: Withdrawn after interviewing

- **WHEN** an application's history is `applied`, `interviewing`, then `withdrawn`
- **THEN** it counts as responded and as interviewed, appears in the funnel up to Interviewing, and its outcome is Withdrawn
- **AND** its days to first response are measured to the `interviewing` entry

#### Scenario: Withdrawn on the timeline

- **WHEN** the Timeline shows a withdrawn application
- **THEN** its outcome is labelled withdrawn and its last segment ends at the withdrawal date rather than running to today

### Requirement: Ghosted applications in metrics

The dashboard SHALL report an application's outcome as Ghosted when its latest status-history entry is `ghosted` and its history holds no `accepted`, `hired`, `rejected` or `withdrawn` entry. An application whose company replied after it was ghosted SHALL be reported by its later status, not as Ghosted. A `ghosted` entry SHALL NOT count as a response from the employer, SHALL NOT advance an application through the funnel, and SHALL be skipped when finding an application's first response. A ghosted application SHALL stay in Total Applied and in every rate's denominator. On the Timeline, a ghosted application's last segment SHALL be a ghosted segment that starts at its `ghosted` entry and runs to today.

#### Scenario: Ghosted outcome

- **WHEN** the selected period contains an application whose history is `applied` then `ghosted`
- **THEN** the Outcomes chart counts it under Ghosted and the ghosted rate includes it

#### Scenario: Ghosted after an interview

- **WHEN** an application's history is `applied`, `interviewing`, `interviewed`, then `ghosted`
- **THEN** it counts as responded and as interviewed, appears in the funnel up to Interviewed, and its outcome is Ghosted
- **AND** its days to first response are measured to the `interviewing` entry

#### Scenario: Ghosting is not a response

- **WHEN** an application's history is `applied` then `ghosted`
- **THEN** it does not raise the response rate
- **AND** it contributes nothing to the average days to first response

#### Scenario: Company replied after ghosting

- **WHEN** an application's history is `applied`, `ghosted`, then `rejected`
- **THEN** its outcome is Rejected, not Ghosted

#### Scenario: Interview after ghosting

- **WHEN** an application's history is `applied`, `ghosted`, then `interviewing`
- **THEN** its outcome is in progress, not Ghosted
- **AND** its days to first response are measured to the `interviewing` entry

#### Scenario: Silent but not yet marked

- **WHEN** an application's history is a single `applied` entry older than the ghosted threshold
- **THEN** its outcome is in progress until a `ghosted` entry is added

#### Scenario: Ghosted on the timeline

- **WHEN** the Timeline shows an application whose history is `applied` on day 1 then `ghosted` on day 31
- **THEN** it shows an applied segment from day 1 to day 31 and a ghosted segment from day 31 to today, and its outcome is labelled ghosted

### Requirement: Pipeline funnel shows ghosted applications

The Pipeline funnel SHALL divide each stage's bar into the applications that are not ghosted and the applications that are, with the ghosted part drawn as a grey segment at the end of the bar. An application SHALL count as ghosted in the funnel exactly when its outcome is Ghosted, and its ghosted part SHALL appear in every stage it reached. The split SHALL NOT change any stage's total. A stage with one or more ghosted applications SHALL be labelled with its total and its ghosted count, except on a narrow card, where it SHALL be labelled with its total alone; a stage with none SHALL be labelled with its total alone. Pointing at a stage SHALL show its total and its ghosted count. The funnel SHALL follow the selected period, and SHALL show the split even when the ghosted rate is not applicable for that period.

#### Scenario: Ghosted after applying

- **WHEN** the selected period contains three applications that reached only Applied, one of them ghosted
- **THEN** the Applied bar has a total of 3, of which 1 is drawn as the grey ghosted segment
- **AND** it is labelled with the total 3 and "1 ghosted"

#### Scenario: Ghosted after an interview

- **WHEN** an application's history is `applied`, `interviewing`, `interviewed`, then `ghosted`
- **THEN** it counts in the ghosted segment of Applied, Interviewing and Interviewed
- **AND** it does not count in Offered or Accepted

#### Scenario: Company replied after ghosting

- **WHEN** an application's history is `applied`, `ghosted`, then `interviewing`
- **THEN** it counts in Applied and Interviewing and in neither stage's ghosted segment

#### Scenario: Funnel agrees with Outcomes

- **WHEN** the dashboard is shown for any period
- **THEN** the Applied stage's ghosted count equals the count in the Outcomes chart's Ghosted bucket, or is 0 when that bucket is absent

#### Scenario: Stage with no ghosted applications

- **WHEN** a stage holds applications and none of them is ghosted
- **THEN** its bar has no grey segment and is labelled with its total alone

#### Scenario: Stage where every application is ghosted

- **WHEN** every application that reached a stage is ghosted
- **THEN** the whole bar is grey and is labelled with its total and the same number as ghosted

#### Scenario: Empty stage

- **WHEN** no application reached a stage
- **THEN** the stage is still listed, with no bar and no ghosted label

#### Scenario: Narrow card

- **WHEN** the funnel chart is too narrow to spare room for the longer label and a stage holds ghosted applications
- **THEN** its bar still has the grey segment and is labelled with its total alone
- **AND** pointing at the stage still shows its ghosted count

#### Scenario: Pointing at a stage

- **WHEN** the admin points at a stage that has 9 applications, 2 of them ghosted
- **THEN** the tooltip shows a total of 9 and 2 ghosted

#### Scenario: Period too recent for a ghosted rate

- **WHEN** the selected period is too recent for a ghosted rate and holds an application whose outcome is Ghosted
- **THEN** the funnel still shows it in the ghosted segment
