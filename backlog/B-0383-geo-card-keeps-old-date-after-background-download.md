# B-0383: A geo card keeps its old date and size after a background download ends

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-10, the walk of B-0352 on d3c7fce1
Related: B-0352, B-0324

## What happens

A background download of a geo address (a changed address, a rule change) runs to the end and the card's
progress clears, but «Updated» and the size stay what they were, or stay empty for a new address, until
the section is closed and opened again.

## What should happen

When a download of the card's address ends, the card reads the source again and shows its new date and
size, as it does after a refresh it started itself.

## How to see it

Settings › Routing › a group › Geo files: change the Geosite address to a file not held yet, watch the count
reach its total and clear; the date line does not appear until the section is reopened.

## Notes

GeoSettingsController reads the source in uild and after its own efresh; watchTransfer going to
null is the moment to read it again.