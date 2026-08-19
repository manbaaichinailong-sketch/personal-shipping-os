# Personal Shipping OS — Baseline Backtest Skill V0.1

## Purpose

This skill gives Personal Shipping OS a **scorecard**.

It does not generate jobs. It freezes what the system recommended at time T0 and later compares that prediction with real recruitment data and the user's real application outcomes.

Core flow:

`Frozen recommendation -> later recruitment snapshot -> real application/interview/offer outcomes -> validation / contradiction`

## When to use

Use this skill when:
- a new recommendation run should be frozen as a baseline;
- new recruitment data should be compared with an old recommendation;
- the user asks whether an earlier A / A- / B+ role call was accurate;
- new application, interview, or offer outcomes exist;
- a new system version should be compared with an older one.

Do not use this skill to infer cycle position, generate Opportunity Nodes, generate Role Families, or alter Personal Fit.

## Rules

### 1. Baseline is immutable

Once written, the original baseline cannot be edited or deleted.

If something changes later:
- add a new validation snapshot; or
- create a new baseline run.

Never rewrite the old prediction using future knowledge.

### 2. Keep timestamps and versions

Every baseline must preserve:
- system version;
- cycle engine version;
- role engine version;
- recruitment validator version;
- evidence cutoff time;
- recruitment-data cutoff time;
- baseline time.

### 3. Personal Fit stays downstream

Personal Fit may be stored for later entry-difficulty analysis, but it cannot:
- create an upstream opportunity;
- upgrade a weak role;
- confirm recruitment demand;
- rewrite historical priority.

### 4. Do not fake a backtest

If there is only one observation, call it:

`Prospective Validation / Forward Test`

Do not call one observation a trend.

Prefer at least 2 comparable future observations; 3+ is better.

### 5. Derived metrics are calculated later

Do not store deltas such as job-count growth or employer-count growth as raw facts.

Calculate them from the frozen baseline and later snapshots.

## Data model

Use the canonical schema in:

`baseline_backtest_v01.sql`

It contains:
- `decision_baseline_runs`
- `decision_baseline_roles`
- `decision_validation_snapshots`
- `v_decision_latest_validation`
- `v_decision_baseline_deltas`

The tables are append-only through database triggers.

## Baseline creation

When freezing a recommendation run:

1. Confirm the upstream recommendation run is complete.
2. Insert one row into `decision_baseline_runs`.
3. Insert every recommendation into `decision_baseline_roles`.
4. Preserve both strong and weak recommendations.
5. Re-query the baseline and verify the stored role count matches the recommendation count.
6. Never drop a weak role just because it later looks embarrassing.

Recommended baseline name:

`<system version> Baseline — <YYYY-MM-DD>`

## Later validation

When new recruitment data arrives:

1. Keep the old baseline unchanged.
2. Re-observe the same Role Family.
3. Record current:
   - recruitment status;
   - core JD count;
   - core employer count;
   - support-only count;
   - track-level count;
   - salary midpoint when available.
4. Add application/interview/offer counts when real user outcomes exist.
5. Append one new `decision_validation_snapshots` row.

## What to test

### External opportunity test

Question:

> Did higher upstream priority at T0 later correspond to stronger recruitment evidence?

Compare A / A- / A_CONDITIONAL / B+ / B over time.

### Recruitment-market test

Observe:
- core JD count;
- unique employers;
- status upgrades or downgrades;
- repeated hiring;
- salary direction;
- persistence across snapshots.

### Personal outcome test

Only after actual job-search activity exists, observe:
- application -> interview conversion;
- interview -> offer conversion;
- entry difficulty;
- offer quality;
- user preference after real exposure.

This tests Personal Fit / enterability, not whether the external opportunity existed.

## Interpretation

Use one of:
- `CONFIRMED`
- `PARTIALLY_CONFIRMED`
- `INCONCLUSIVE`
- `CONTRADICTED`

Always separate:

### Facts
What the baseline and later data actually show.

### Inference
What those changes may mean.

### Unknown
What cannot yet be concluded.

Do not mark a recommendation contradicted from one weak observation unless the evidence is clearly decisive.

## Current first baseline

First intended baseline:

`V2.2 Baseline — 2026-08-19`

System:

`Personal Shipping OS 2.2.0-alpha`

Purpose:

Freeze the first cycle-block-driven autonomous role recommendation output and test it against future recruitment data and real job-search outcomes.

## Final principle

The goal is not to prove Personal Shipping OS is correct.

The goal is to make it impossible for the system to hide when it was wrong.
