## Context

- `ApplicationMetricsService::funnel()` returns `{stage, label, count}` per stage, where `count` is every application whose highest rank reaches the stage. `outcome()` already decides what "ghosted" means for the donut and the ghost rate.
- `metrics/Index.tsx` draws the funnel with one Recharts `Bar` (3.10.1 installed), colouring each stage through a `fill` field on the data rows, with one `LabelList` on the right.
- The admin forbids gradients and box shadows (`.claude/context/admin-design.md`), and the developer wants the existing look kept.

## Goals / Non-Goals

**Goals:**
- One definition of "ghosted" across the funnel, the donut and the KPI card.
- The funnel looks as it does today wherever nothing is ghosted.

**Non-Goals:**
- No change to the Outcomes chart, KPI cards, Timeline or marking rules.
- No separate Ghosted funnel row, and no legend: the label names the grey segment.

## Decisions

### 1. The server adds `ghosted` to each funnel row

Each row becomes `{stage, label, count, ghosted}`, where `ghosted` is the number of applications in that stage whose `outcome()` is `ghosted`. `count` keeps its meaning, so existing consumers and tests are unaffected. The client derives the non-ghosted part as `count - ghosted`.

*Alternative:* send `active` and `ghosted` and drop `count`. Rejected, since it changes an existing key for no gain.

*Alternative:* count from the status history ("was ever ghosted"). Rejected: it would disagree with the donut for companies that replied later.

### 2. Two stacked bars inside a `BarStack`

`BarStack` (Recharts 3.6+) with `radius={[0, 4, 4, 0]}` rounds only the outer end of the combined bar, whichever segment is last. The per-`Bar` radius goes away.

The first bar takes the stage colour, the second `statusChartColor(theme, "ghosted")`, the grey already used by the donut and the Timeline.

A `fill` field on a data row overrides the `fill` prop of **every** bar that reads the row, so the current approach would paint the ghosted segment in the stage colour. Colour each series in a way that does not leak into the other (for example a `shape` on the stage bar, with the row field renamed to `stageColor`).

*Alternative:* a hand-built MUI bar list. Rejected: it replaces a working chart.

### 3. The label sits on whichever segment ends the bar

Recharts draws no label for a zero-width bar (the current chart shows none for Offered and Accepted). So a single `LabelList` on the ghosted bar would lose the totals of stages with nothing ghosted. Two precomputed row fields avoid that:

- on the stage bar: `count`, only when `ghosted === 0` and `count > 0`;
- on the ghosted bar: `"{count} ({ghosted} ghosted)"`, only when `ghosted > 0`.

On a narrow card (chart under 400px wide, read from `ResponsiveContainer`'s `onResize`) the ghosted bar's label is the total alone, so the bars keep their room. Chosen by the developer after seeing the long label leave about 40px for the bars at 320px.

Label text keeps the stage colour, as today. Grey 500 text would be too faint on white. The chart's right margin grows to fit the longer label.

### 4. Tooltip

The default tooltip would list the two segments separately. Replace its content so it shows the stage name, the total and the ghosted count, styled like the default one.

## Risks / Trade-offs

- **[The long label crowds out the bars on a narrow card]** The card can be 320px wide. → Drop the ghosted count from the label there; the tooltip keeps it.
- **[A very small ghosted segment is hard to see]** → The label states the number.
- **[No JS test runner]** The chart is checked by hand with screenshots; the counts are covered by feature tests.
- **[Nothing looks different after deploy]** With no application stored as `ghosted`, the funnel is unchanged. → Developer-owned marking step in the tasks.

## Migration Plan

No migration. Deploy as usual. Rollback is a code revert.
