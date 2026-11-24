# B-0552: The TV's device-link titles are cut in Russian at 1280×720

Domain: app-ui, copy, design
Kind: defect
Weight: cosmetic
Found: 2026-11-23, the walk of B-0473 phone to stick; again 2026-11-24 at oss dfca8321
Related: B-0473

## What happens

On the stick (1280×720, 213 dpi) in Russian, the title of the TV's sending screens (TV29, TV33, TV36)
ends in an ellipsis: «Отправить на телефон или комп…». TV19's title, «Получить с другого устройства»,
fits since its string changed; on 2026-11-23 it read «Получить с телефона или компь…».

## What should happen

The whole title shows, at the TV's smallest screen, in every locale: a shorter string within the
title's budget, or a title that the frame lets wrap. Which one is the design's and the copywriter's
call.

## How to see it

The stick in Russian: a diagnostics result, Logs or the Inspector › Send.
