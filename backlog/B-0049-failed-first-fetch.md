# B-0049: A subscription whose first fetch fails is still shown as added

Domain: app-ui, design
Kind: decision
Weight: cosmetic
Found: 2026-09-04, the add-config work (backlog 53b)
Milestone: B-0070 (M4)
Size: S

## What happens

The add flow's last step reads «Subscription Added» even when the first fetch failed: the group exists,
empty, its card carries a refresh, and the shell shows a toast. The design draws no error step, so this
was a call made where it is silent.

## What should happen

The person decides whether a failed first fetch gets a step of its own, or the call stands; the pages
then draw it.

## Decision, 2026-10-26

The person: a first fetch that fails inside the add stepper is retried under the loader for a few
seconds when the failure is transient — a 5xx such as 503, or a 429 whose `Retry-After` is a few
seconds; a 429 asking for minutes or more is not waited out. If it still fails, the stepper shows the
failure with two actions, «Keep» and «Delete». A kept subscription is retried every hour. The refresh
interval is the user's per subscription: in the subscription's details, a segmented choice «Auto» (the
provider's own interval), «1 h», «4 h», «12 h», «24 h». The pages draw the failure step and the
interval control first.

## Decision, 2026-10-26

The person: q23 dialog on close, reading «Delete the subscription?» / «It couldn't be fetched.» / Cancel · Delete (q38, the app's dialog wording); q26 hourly retry until the first success, then the chosen interval; q25 Auto without the provider's interval is 12 h.

## Copy, 2026-10-26

Approved (т35): the dialog on closing step 3.1 reads «Delete the subscription?» / «Удалить подписку?»,
«It couldn't be fetched.» / «Загрузить не удалось.», Cancel · «Delete» / «Удалить».

## Copy, 2026-10-27 (round four, approved)

Step 3.1: «Couldn't fetch the subscription» / «Не удалось загрузить подписку»; reasons «Server unavailable
($status)» / «Сервер недоступен ($status)» for a 5xx, «Too many requests ($status)» / «Слишком много
запросов ($status)», «Timed out» / «Превышено время ожидания», «TLS handshake failed» / «Не удалось
установить TLS-соединение», «Not found ($status)» / «Не найдено ($status)», «Rejected by the provider
($status)» / «Отклонено провайдером ($status)» for another 4xx (q43), and «Couldn't be fetched» / «Не
удалось загрузить» for anything else; «Retried every hour if kept» / «Если оставить, повтор каждый час»
(q45); «Keep» / «Оставить», «Delete» / «Удалить». The superseded toast `subscription.addFetchFailed`
goes in the same change.

## Done

7dbd8ad..6969a48: schema v19 keeps each subscription's refresh interval (Auto: the provider's, else
12 h; the setter is B-0201's); a subscription that has never fetched is retried every hour until its
first success whatever the failure; the stepper retries a 5xx or a short 429 twice under the loader
(a `Retry-After` up to 5 s honoured, 2 s otherwise) and then shows step 3.1 (reason by kind, Keep,
Delete — `home.delete`, not the `connectionInfo.delete` named above); closing step 3.1 asks «Delete the
subscription?», closing the loader asks «Stop adding?» and Stop deletes the unconfirmed subscription.
The old toast is gone. tr/zh/es/de await the copywriter. Not walked live.
