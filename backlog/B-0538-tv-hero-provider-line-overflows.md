# B-0538: The TV hero's provider line overflows with a long provider name

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-23, the review of TV slice 13 (B-0469)
Related: B-0469

## What happens

On the TV's Home, the hero's line under the server name (the provider's or the pool's name, with the
lock glyph when balanced) is a `Row` of `mainAxisSize.min` whose `Text` is not `Flexible`
(`lib/features/home/presentation/tv/tv_hero.dart`, the second `Row`). A long provider name overflows it
(«A RenderFlex overflowed by 294 pixels» in a probe through `pumpTvHome`) once the focus goes down into
the list. Its `ellipsis` never applies, since the row gives the text unbounded width.

## What should happen

A long provider name ends in an ellipsis within the hero's width, as the server name above it does.

## Notes

The server name's line above already wraps its `Text` in `Flexible`. A widget test that pumps a provider
name longer than the hero shows it.
