# B-0552: The TV's device-link titles are cut in Russian at 1280×720

Domain: app-ui, copy, design
Kind: defect
Weight: cosmetic
Found: 2026-11-23, the walk of B-0473 phone to stick; again 2026-11-24 at oss dfca8321
Related: B-0473

## What happens

On the stick (1280×720, 213 dpi) in Russian, the titles of the device-link screens end in an ellipsis:
TV19 and TV22 «Получить с телефона или компь…», TV29 «Отправить на телефон или комп…».

## What should happen

The whole title shows, at the TV's smallest screen, in every locale: a shorter string within the
title's budget, or a title that the frame lets wrap. Which one is the design's and the copywriter's
call.

## How to see it

The stick in Russian: Settings › Receive from phone or computer; a diagnostics result › Send.
