# B-0291: On the phone an empty subscription status still holds room under the button

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-27, the phone after B-0289, d3c7fce1
Milestone: B-0071 (M5)
Related: B-0289

## What happens

With a provider's subscription that reports no traffic limit, no expiry or refill and no failed state,
the phone home draws nothing under the select button, yet the button stands ~24 dp higher than SM6: the
K4 line is laid out empty (its 8 padding on each side) plus the 8 gap above it.
`PhoneHomeLayout` is given the bar whenever `statusBarSubscriptionProvider` names a subscription.

## What should happen

The phone's line is given only when it has something to say — metered traffic, a deadline or a state
line — so the button sits at SM6's 658–714 otherwise; a widget test at 390×844 asserts it. The desktop
bar keeps its rule (it carries the session and Details).

## Done

5b735dce: `SubscriptionStatus.hasPhoneLine` (a state line, metered traffic or a deadline) decides
whether the phone home gives `PhoneHomeLayout` its line; `phone_home_layout_test.dart` asserts SM6's
658–714 for a subscription with nothing to show. Walked on d3c7fce1: the button's bottom stands 43 dp
above the floating pill, as SM6 draws it (714 to the pill's 757), which also closes B-0289's phone walk.
