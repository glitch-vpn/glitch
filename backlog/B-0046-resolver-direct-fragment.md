# B-0046: A provider's resolver can ask to be dialled outside the tunnel

Domain: data, vpn
Kind: defect
Weight: gets in the way
Found: 2026-08-17, the local-address rule's review (backlog item 47)
Related: B-0001

## What happens

mihomo reads the fragment of a nameserver as the interface or proxy to reach it through, and `#DIRECT`
means exactly that: bypass the tunnel. A provider can name a perfectly public resolver and still have
every lookup leave on the direct path, where the network sees each hostname, and nothing in the UI shows
the fragment. The local-address rule does not touch it, since the address is public. Provider DNS
applies only after the user allows it.

## What should happen

A fragment is stripped from a provider's resolvers — a provider cannot know the user's interface names,
so nothing legitimate is lost — or the entry is dropped, or the settings card says so. Stripping is the
proposal.

## How to see it

A profile whose `dns.servers` holds `1.1.1.1#DIRECT`, provider DNS allowed, mihomo pinned: lookups
leave outside the tunnel.

## Done

5885fba, 26da2dc: a provider's resolvers lose any `#…` fragment where provider DNS is assembled (`routing_rules_service.dart`), stored rows included; an entry that was only a fragment is dropped; the user's own keep theirs. Read by the coordinator (about 40 lines).
