# B-0250: K10's Auto picks across every provider's servers, which the app cannot select yet

Domain: data, vpn, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-10-26, the build of B-0117 (K10 drawn without its Auto row)
Related: B-0117, B-0209, B-0119
Milestone: B-0071 (M5)

## What happens

K10 draws an Auto row above the providers, «picks across all servers», and K12's Auto line names a
strategy «across all providers». A selection today is one provider's balancer or one server
(`ServerSelection`), and a connect pool holds one provider's servers, so the row was left out.

## What should happen

A selection case for Auto across providers, a connect pool built from every included provider's servers
(and the user's own), the balancer strategy applied over it, and a rule for a pool whose links need
different engines (one engine for the whole pool, the links it cannot carry left out and named). Then
K10's and K12's Auto rows.
