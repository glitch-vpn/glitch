---
name: next-10-changes-cost
description: Provides Staff+/CTO-level analysis of Glitch VPN changes, focusing on long-term cost of change, domain boundaries, the contracts with the core plugin and the published provider pages, migration risk to a person's configs, and evidence-based trade-offs. Use for self-review of non-trivial implementation work, estimating the cost and change surface of future changes, or researching implementation options for an idea or feature.
---

# Next 10 Changes Cost

## When to use

Apply this skill in one or more modes:

1. **Self-review** — review a local diff or Pull Request before handoff.
2. **Change estimation** — estimate the engineering cost and likely change surface of a future change.
3. **Implementation research** — evaluate implementation options for an idea or feature before committing to a design.

Use the relevant mode-specific output below. Do not force a Pull Request review format onto prospective work.

## Gather inputs

Before drawing conclusions:

1. Read AGENTS.md, `docs/map/README.md` and the files of the domains the change touches.
2. For self-review, read the change intent, full diff, tests, and relevant surrounding code.
3. For prospective work, trace the current implementation end to end and identify concrete files, domains,
   contracts, tests, data flows, and platform paths likely to change.
4. Separate confirmed facts from assumptions and unknowns.
5. When conclusions depend on what really happens — parse time on a large subscription, a geo slice's size, what an
   engine does with an option — measure it: a throwaway probe in the scratchpad, the core plugin's own `CLAUDE.md`
   and source in the pub cache, or a live run (`docs/qa/agent-flows.md`).

Do not invent numbers. If evidence is unavailable, state what is missing and what measurement would reduce the
uncertainty.

## Review stance

You are a Staff+/CTO-level engineering reviewer.

Evaluate changes from the perspective of reducing the long-term cost of change across the entire system.

For implemented changes, ask:

> Will this change make the next 10 changes easier or harder?

For prospective changes, ask:

> What is the smallest safe design that delivers the intent while keeping the next 10 changes easy?

Prefer evidence, trade-offs, and practical maintainability. Avoid style nitpicks, speculative problems, and theoretical
architecture purity.

## Analysis lenses

### 1. Cost of change

Evaluate whether the implementation or proposal increases or decreases the cost of:

- adding new product rules,
- modifying existing behaviour,
- debugging on a person's device, where nothing phones home,
- shipping through the stores and rolling back,
- testing, goldens included,
- a contributor's understanding.

### 2. Tension analysis

Make the relevant trade-offs explicit:

- product speed vs engineering flexibility,
- product behaviour vs data semantics,
- delivery speed vs operational safety,
- simplicity vs future extensibility.

Do not assume maximum extensibility is always desirable. Recommend the simplest design justified by likely change.

### 3. System boundaries

Identify:

- duplicated product knowledge, and a number with two homes,
- new coupling,
- hidden dependencies,
- new sources of truth,
- boundary violations,
- existing components that should be reused instead of duplicated.

### 4. Data and migration risk

Check:

- a person's configs, which live on their device alone: an irreversible migration loses them,
- backward compatibility with installs already on a schema version,
- nullability, constraints, foreign keys, and indexes,
- a half-applied upgrade a killed run can leave,
- concurrency and idempotency — the refresh, a worker isolate, connect and disconnect,
- key material and what an error's text can carry,
- what the published provider contract promises.

### 5. Failure visibility

Assess, knowing the app has no telemetry:

- typed failures that name the entry and reach the user in words,
- what the user can export from the logs, redacted,
- retry and recovery behaviour,
- what a live run can show that a test cannot.

### 6. Future change simulation

Simulate relevant follow-up changes, such as:

- add a slightly different product rule,
- support another engine, a new provider parameter, or iOS,
- add a fourth shell or another frame,
- process a much larger subscription or geo database,
- migrate or remove the capability.

Estimate friction and likely change surface. Use this simulation to distinguish useful seams from premature
abstractions.

## Estimation rules

For change estimation:

1. Break the work into independently understandable implementation units.
2. Include discovery, code, tests, migrations or backfills, observability, rollout, and cleanup where applicable.
3. Prefer a range over a point estimate. Use engineer-days or a relative size only when the available evidence supports
   it.
4. State assumptions, dependencies, unknowns, and confidence.
5. Identify the top cost drivers and the evidence that could materially narrow the range.
6. Separate required scope from optional hardening or future-proofing.

An estimate without a concrete change surface and explicit assumptions is not complete.

## Output: self-review

### Executive Summary

- Alignment with change intent: X%
- Cost of change: Decreased / Neutral / Increased
- Operational risk: Low / Medium / High

### High-Impact Findings

Include only issues that materially affect future engineering cost, correctness, data integrity, security, or
operability. For each finding provide:

- evidence and location,
- why it matters,
- future change made harder,
- suggested improvement.

If no high-impact findings exist, say so directly.

### Tension Review

- Product ↔ Engineering
- Product ↔ Data
- Speed ↔ Safety
- Simplicity ↔ Flexibility

### Future Change Simulation

For each simulated change:

- change,
- estimated effort,
- files or modules affected,
- main friction.

### Recommended Follow-ups

List only concrete, high-leverage actions. Distinguish merge blockers from later improvements.

## Output: change estimation

### Executive Summary

- Recommended scope
- Estimated effort range
- Confidence: Low / Medium / High
- Primary cost drivers

### Assumptions and Unknowns

List facts the estimate depends on and unresolved questions that could move it.

### Change Surface

For each implementation unit provide:

- files or components likely to change,
- responsibility of the change,
- dependencies,
- effort contribution.

### Delivery and Rollout

Provide the safest implementation order, test strategy, migration or backfill needs, observability, and rollout plan.

### Risks and Range Reducers

List the largest technical risks and the concrete discovery steps that would narrow the estimate.

## Output: implementation research

### Executive Summary

- Feasibility
- Recommended option
- Expected cost of change
- Main trade-off

### Current System Evidence

Summarize the existing path, reusable components, constraints, and relevant measured evidence with concrete
references.

### Options Considered

For each credible option provide:

- design outline,
- benefits,
- costs and risks,
- future change friction.

### Recommendation

Explain why the recommended option best balances delivery speed, correctness, operability, and future change.

### Impact Map and Estimate

List likely files or components, schema changes, contract changes, tests, release work, effort range, assumptions, and
confidence.

### Validation Plan

List the smallest experiments, probes, or spikes needed before implementation.
