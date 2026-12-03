# B-0611: A short first-run stepper

Domain: design, app-ui, copy, data
Kind: idea
Weight: gets in the way
Found: 2026-12-01, the person (q48, q55), while Home with Play was drawn
Related: B-0605, B-0478

## What happens

A first launch opens on Home's empty state. Where Home with Play is offered (B-0605), the interface's
mode and what a newcomer should do first are found in Settings, if at all.

## What should happen

The person, 2026-12-01 (q55, «as proposed»): at most three steps, each skippable, shown once.

1. Add servers: a link, a QR code, or from another device; on the TV, receive from the phone (K38). A
   launch through a provider's import link skips this step, since the import is already under way.
2. Home's look: the usual Home or Home with Play, shown as two pictures.
3. Standard or Advanced, on every platform: the person, «on the phone we have Advanced too, it is mostly
   the routing rules; ask the user whether they are advanced or not».

Not in it: the theme (it follows the system) and the permissions, which are asked when they are needed
(the VPN consent at the first connect, notifications when there is something to say).

## How to see it

A fresh install on any platform.

## Notes

Design first, beside the milestones, after Home with Play's design is merged.

## Scope, 2026-12-03
The person: design the onboarding together with the permission screens — Google Play asks the app to explain
why it needs to intercept all traffic. Google Play's VpnService policy: a prominent in-app disclosure, a
screen of its own (not with other disclosures), saying why the app needs the VpnService and how it uses it,
consent by an explicit action (back or home is not consent), and a video of 90 s or less showing it for the
review. Kept from q55: the permissions are not steps of the stepper; each is asked where it is needed — the
VPN disclosure right before the system's consent at the first Connect (phone, tablet, TV), the notifications'
rationale before Android's prompt where there is something to say, and again after a refusal. One design
round draws all three: the stepper, the VPN disclosure, the notifications' rationale.

## Card (design)
Goal: draw the first-run stepper (at most three skippable steps, shown once) and the two just-in-time
permission screens: the VPN disclosure before the system's consent at the first Connect, and the
notifications' rationale.
Out of scope: the code (a card after the design is approved); the theme and Advanced beyond step 3.
Domains: design — new frames on the phone, the tablet, the desktop (stepper only; no VPN consent there) and
the TV; copy drafted in English on the frames.
Contract: none.
Design: the stepper's steps as listed above; Home with Play's choice as two pictures (K43's thumbnails); the
add flow's entry points (K6, K7, K38); the VPN disclosure says, in the product's own words, that the VPN
service carries the device's traffic through the server the user chose, that nothing is collected or sent
anywhere else (no telemetry, no account), and has one clear Continue that leads to the system dialog and a
way out that is not consent; the notifications' rationale says what the app notifies about.
Copy: drafted on the frames; the copywriter writes the locales with the code.
Flows: none yet.
Done when: the frames exist with their rules, marked proposals; a live page if the stepper moves; the design
index regenerated; renders for the questions page.
Base: oss at 7c3c9cfe6
