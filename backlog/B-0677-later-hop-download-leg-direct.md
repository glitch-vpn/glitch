# B-0677: A later chain hop's xhttp download leg can leave from the device

Domain: vpn
Kind: defect
Weight: blocks a release
Found: 2026-12-07, the review of B-0669's core part (Claude), measured at libglitchcore v0.2.41 (`ee0f109`)
Related: B-0669, B-0667, B-0460

## What happens
In a chain, a later xhttp hop whose `extra` spells `downloadSettings` in another letter case (`DownloadSettings`) has its
download connection dialled straight from the device instead of through the previous hop: the rewrite that routes the
download leg through the chain looks the key up exactly, while the engine decodes it case-insensitively.

## What should happen
Every leg of a later hop goes through the previous hop, whatever the key's spelling.

## Evidence
`review-claude-1.md` in the session scratchpad's `b0669/`, a NOTE, measured at `ee0f109` and at the branch head.

## Notes
Fixed with B-0669's core part.

## Done
libglitchcore v0.2.42 (`5306b57`): the download leg of a later hop goes through the previous hop whatever the key's
letter case. In the app with B-0669's pin (plugin v0.2.43, oss `e8fbf88db`, 2026-12-07). Its cost is B-0669's.
