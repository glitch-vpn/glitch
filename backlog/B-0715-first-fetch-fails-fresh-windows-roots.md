# B-0715: On a fresh Windows the first subscription fetch fails «TLS handshake failed»

Domain: data, platform
Kind: defect
Weight: gets in the way
Found: 2026-12-14, B-0187's walk in the virtual machine (B-0697), `lib/data/net/routed_http_client.dart`
Related: B-0714, B-0697

## What happens
On a fresh Windows 11 the app's first fetch of a subscription fails with «TLS handshake failed». It keeps failing
until the root that signs the provider's certificate chain (ISRG Root X1 here) has reached the machine's root store
by some other way — another program's HTTPS request — and the app has been restarted.

## What should happen
The first fetch on a fresh Windows works, as it does in a browser on the same machine.

## How to see it
Restore the walk machine's `clean` checkpoint, install the app, add a subscription served under a Let's Encrypt
certificate before anything else on the machine has made an HTTPS request.

## Notes
Suspected: Windows ships a small root store and adds a missing root only when CryptoAPI builds a chain and asks for it
(Automatic Root Certificates Update). Dart's `HttpClient` verifies with BoringSSL against the roots it loaded from the
system store when it started, so it never triggers that fetch and never sees a root that arrives later until a restart.
Not checked: whether a fetch through the core (Go's Windows verifier calls `CertGetCertificateChain`) behaves
differently, which would point at a fix that asks Windows to build the chain on a failure.
