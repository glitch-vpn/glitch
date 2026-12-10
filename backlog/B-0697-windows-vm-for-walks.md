# B-0697: A Windows virtual machine for the walks the host must not take

Domain: repo, platform
Kind: idea
Weight: blocks a release
Found: 2026-12-09, the person, while planning M11's walks
Related: B-0075, B-0147, B-0148, B-0154, B-0179, B-0187

## What happens
The walks M11 needs cannot run on a contributor's own Windows machine: the kill switch (B-0179, B-0187) installs WFP
filters that can cut the machine's network; elevation without the service (B-0154, UC-03) needs a machine where the
service is not installed, and the host's installed Glitch and its service are not ours to remove; launch at sign-in
(B-0148) needs a reboot; the tray and the first-close notice (B-0147, UC-05) need a clean desktop session. The
coordinating session also runs unelevated.

## What should happen
Those walks run in a throwaway Windows 11 virtual machine in Hyper-V, set up once and reverted between walks:

1. **Access.** Hyper-V is on the host (Windows Pro or Enterprise). The contributor adds their account to the
   «Hyper-V Administrators» group once, from an elevated shell, and signs in again:
   `Add-LocalGroupMember -SID S-1-5-32-578 -Member $env:USERNAME`. The session can then create and drive the machine
   unelevated with the Hyper-V PowerShell module.
2. **The image.** Windows 11 Enterprise evaluation (90 days, free) from Microsoft's Evaluation Center, kept with the
   machine on the contributor's data drive (`AGENTS.local.md` says where).
3. **The machine.** Generation 2, secure boot and a virtual TPM (Windows 11 requires them), 4 GB of dynamic memory,
   a 64 GB dynamic disk, the default switch for the network.
4. **Unattended install.** An answer file (`autounattend.xml`, on a second ISO) that creates a local administrator,
   turns on the OpenSSH server, lowers UAC for that administrator (a throwaway machine) and skips the out-of-box
   screens. A checkpoint named `clean` right after, to revert to before each walk. The account's password lives only
   in the session's scratchpad or the contributor's password manager, never in a committed file.
5. **Driving it.** Builds and the installer copied in over SSH (`scp`); commands over SSH or PowerShell Direct;
   screenshots taken inside the machine; the tray, the notice and a UAC prompt reached through a task scheduled in the
   interactive session, or through Marionette over the machine's network for a debug build.
6. **What runs there:** B-0154's UC-03 (no service, each `ensureAdmin` path), B-0147's UC-05 (tray clicks, the
   notice, quitting that stops the tunnel, the service stopping a session whose app died), B-0148 (launch at sign-in
   with and without the service), and B-0179/B-0187 (the kill switch's elevated integration test and its walk).

A skill (`windows-vm`) records the commands once the first walk has run.

## Notes
While the machine runs it takes about 4 GB of the host's memory: fewer builders run beside a walk. The evaluation
licence ends after 90 days; the machine is then made again from the same answer file.
Weighed (the person, 2026-12-09, «в виртуалке kill switch, трей, автозапуск можешь взять?»): right; a firewall that can
lock a machine out, a reboot and a machine without the service are exactly what the host must not be used for, and a
reverted checkpoint gives every walk the same clean start. What it costs: one elevated command from the contributor,
a 6 GB download, a disk on the data drive and 4 GB of memory while a walk runs.

## Decision, 2026-12-09 (the person, tags after the walk)
«Не тегируем ядро и плагин пока не убедишься что работает»: a core or plugin change is reviewed, pushed to its `main`
and green in CI, then walked on a local build of the app, here or on a device; only then is a release tagged and the
pin bumped, once for every change that waited. AGENTS.md's hard rule on the pinned core says so.
Weighed: right; a tag is a release the app pins, and tagging before the walk released B-0682 before its device walk and
cost a tag per change; the `task` skill's §8a already asked for the walk first, but the hard rule listed the chain
without it. What it changes: B-0694, B-0147's service stop and B-0179 gather on the core's `main` and leave together
after their walk in this machine.

## Done
Pull request #17. The machine was made on 10 December 2026 (Windows 11 Enterprise evaluation 26H2, Generation 2 with
Secure Boot and a virtual TPM, checkpoints `clean` and `clean-wsl`, nested virtualization for WSL 2) and carried the
kill switch's walks of B-0179; the `windows-vm` skill records how it is made and driven. The walks of B-0147, B-0148
and B-0154 run there under their own cards.
