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
