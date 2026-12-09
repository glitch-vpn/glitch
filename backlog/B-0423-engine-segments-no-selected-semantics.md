# B-0423: The engine's segments do not say which one is chosen

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, M9's second walk on Windows
Milestone: B-0401 (M9)

## What happens

The desktop's Engine control (AUTO / XRAY-CORE / MIHOMO, `EngineControl` → `GlitchSegmented`) exposes no
`selected` semantics, so a screen reader (and Marionette) cannot tell the chosen engine.

## What should happen

The chosen segment is marked selected in semantics, in every `GlitchSegmented`.

## Done

The rebased d7277045: every segmented control marks its chosen segment `selected` in semantics.
