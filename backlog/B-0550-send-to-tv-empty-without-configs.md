# B-0550: Send to TV with no configs shows an empty list and a disabled Send, and says nothing

Domain: app-ui, design, copy
Kind: defect
Weight: gets in the way
Found: 2026-11-24, the QA walk of B-0473 at oss dfca8321 (`lib/features/home/presentation/send_to_tv_step.dart`)
Related: B-0473

## What happens

On a phone with no configs, Add configuration › Send to TV, then Connect to the TV: the step shows
«To example-pc» (the TV's name), an empty list and a greyed-out Send. Nothing says why, and nothing
offers a way on. The step lists only the phone's own configs, so it cannot be used until one is added
elsewhere; and typing a link into Add's field hides the «Send to TV» link (`offersSendToTv` wants an
empty field), so the link the person has in hand cannot be sent either.

## What should happen

A phone with nothing to send either does not offer Send to TV, or the step says there is nothing to
send, in the words and place the design gives it. Which of the two is the design's call (AM25 has no
empty state).

## How to see it

On the phone with no servers: Add configuration › Send to TV, the stick's TV19 address and code,
Connect.

## Evidence

The walk's screenshot `ph-send.png` (scratchpad `B-0473-qa`, not kept): «Кому: example-pc», nothing
under it, «Отправить» disabled. B-0473 part 3a-i recorded the behaviour when it was built: «with no
configs at all "To TV" lists nothing and Send stays disabled».

## Notes

The link's offer could check for configs as it checks for an empty field. Sending what is typed in the
field is a different feature and needs the person.

## Decided, 2026-11-24 (the person)

The «Send to TV» link is not offered while the phone has no configs. No new string or frame.


## Done

Commit: see `git log` for "Offer Send to TV only when the phone has configs". The Add configuration link now shows only while the same keys Send to TV's step lists (`sendChoiceKeys`) are not empty, watched live, so it appears with the first config and goes with the last. Checked: `flutter analyze` clean, `dart run tool/areas.dart --check` passes, `test/features/home`, `test/app/receive_from_tv_test.dart` and the add-stepper, send-to-tv, home and screens goldens pass; new widget test follows a config added and removed while the panel is open. Redrawn and read: add_stepper_am1 and as1, dark and light. The step's own list and `openSendToTv` are unchanged. Cost: about 25 tool calls in this run, mostly waiting on the suites.
