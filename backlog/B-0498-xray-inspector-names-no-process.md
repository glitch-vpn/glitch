# B-0498: On Windows, xray's Inspector names no process for a process rule

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-17, the elevated Windows walk of B-0246 (core v0.2.23)
Related: B-0246

## What happens
With a process rule (`curl.exe` direct) on the xray engine, the Routing Inspector shows curl's flow
with the inbound `forcedirect`, the outbound `direct`, the source 198.18.0.1:<port> and the rule «Not
reported by Xray-Core», with no process name. On mihomo the same flow names the process in its rule
(`SubRules (OR,((PROCESS-NAME,curl.exe),…`.

## What should happen
The Inspector names the process whose rule sent a flow where it went, on both engines.

## How to see it
Windows, elevated, xray: add `process curl.exe → direct` in Routing › My rules, reconnect, run curl,
open the Routing Inspector.

## Notes
Probably as before B-0246 (xray's own records carry no process); not compared with the base. The core
looks the process up (`procname`) to choose the inbound, so it can hand the name to the record.
