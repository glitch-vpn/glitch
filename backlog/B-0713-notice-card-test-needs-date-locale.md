# B-0713: A notification card's test fails once its notice is a week old

Domain: app-ui, repo
Kind: defect
Weight: gets in the way
Found: 2026-12-14, B-0187's part 3A builder and its coordinator, on `main` at 265d3386b
Related: B-0657

## What happens
`flutter test test/features/notifications/notice_sliver_semantics_test.dart` fails on this Windows machine («a screen
reader reaches dismiss, update and the unread mark on a card») while CI on Ubuntu passes it. Building `NoticeCard`
throws `LocaleDataException: Locale data has not been initialized, call initializeDateFormatting(<locale>)`, so the
card's Dismiss semantics never exist.

## What should happen
The test passes whatever the machine's locale: either the test sets up the date formatting it needs, or the card
formats its date without depending on intl's locale data being loaded by something else.

## How to see it
On a Windows 11 machine with display language `en-US` and system locale `ru-RU`, from the checkout's root:
`flutter test test/features/notifications/notice_sliver_semantics_test.dart`.

## Evidence
2026-12-14: the error is thrown building `NoticeCard` from `lib/features/notifications/presentation/notice_list.dart:160`,
in `UninitializedLocaleData._throwException` (`package:intl/src/intl_helpers.dart:79`). The same failure on B-0187's
branch at `de9804180`.

## Notes
Suspected: the date format follows the machine's locale, which is `ru` here and `en_US` on the CI runner, and only the
English data is loaded without `initializeDateFormatting`. Not checked whether the app itself initialises it on
start, so whether a Russian-locale user sees the same exception is open.

## Done

Not the locale: the test handed the list a fixed moment but let the card read the clock, so once the notice was a
week old the card formatted a date the test had loaded no locale data for, on every machine. Fixed in #19 (B-0151) by
giving the card the same fixed moment, as the television test beside it does; the app itself loads the date data
through `GlobalMaterialLocalizations`.
