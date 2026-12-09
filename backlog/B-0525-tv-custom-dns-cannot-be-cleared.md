# B-0525: An own DNS address cannot be cleared on the TV

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-23, the walk of B-0469 slice 11 on the stick
Related: B-0469

## What happens

On the TV, Routing › DNS server › Custom keeps the address it was given after Automatic is chosen
again, shown as the Custom row's second line; the overlay cannot clear it, since an empty entry there
acts as Cancel (K34).

## What should happen

The person can remove an own address on the TV, as on the phone, or the decision that it stays is
written on K34.

## How to see it

On the stick: TV39, Custom, type an address, Save; choose Automatic; Custom still shows the address.

## Notes

The walk left the made-up `192.0.2.53` on the stick's default group.

## Done

1f0f169b. The person, 2026-12-01: an emptied field saved removes the own address, as on the phone, and
Back cancels. The TV's Custom entry now clears the stored address through the phone's editor call and
leaves the DNS choice as it was; the Custom row shows the address as its second line while there is one.
K34's rule says so (afc6dbd7). A widget test covers type, save, empty, save; the TV settings tests and
goldens passed (202). The walk's made-up `192.0.2.53` on the stick can now be cleared from the TV.

## Cost

One builder in two rounds (a brief of mine read «loses its second line» as always), about 130k tokens.
