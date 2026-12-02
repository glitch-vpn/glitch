# B-0627: The connect button's look is the user's choice, and Reduce motion stills it

Domain: app-ui, copy
Kind: idea
Weight: gets in the way
Found: 2026-12-02, the coordinator, splitting the build of B-0618
Related: B-0618, B-0620, B-0624

## Card
Goal: Home draws the look Settings chose — Glitch Dog or Power Comet, Power Comet by default on the TV —
and under Reduce motion that look stands still in every state, the mascot on the frame F4 names; the
mode swaps nothing.
Out of scope: Power Comet's comet (B-0620); the Settings rows (B-0625).
Domains: app-ui — `connect_look_provider.dart` picks by `connectLookChoiceProvider`; the still mode
joins `ConnectLook`'s contract (`lib/core/ui/connect_look.dart`), so every look draws one, now and for
the seasonal looks to come; `MascotLook` draws its still variant from F4's `MASCOT_STILL` numbers (the
connected dog on one frame of its glitch, the connecting loader's bars at full height, the label's
glitch shadow held for hover and the TV's focus); `OrbitLook` is Power Comet and is named so. copy —
`settings.reduceMotion.description` becomes the approved «Still logo and connect button» / «Логотип и
кнопка подключения без анимации» and its four other locales (the copywriter's table on B-0618).
Contract: B-0624's `connectLookChoiceProvider`.
Design: F4 (the still row), K40 (approved, q66), K43; frames SM31–SM34, SS23–SS26, SP18–SP21,
TV114–TV118, TB26–TB29. The pages win.
Copy: the Reduce motion line above.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: tests for the look per choice and per shell default, and each look still under Reduce motion;
goldens for the still frames and every golden that moved, looked at; `flutter analyze` clean; areas
`--check` and the area tests pass.
Base: oss at the merge of B-0624
