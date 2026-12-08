# Name, logo and mascot

This file says what the licences in this repository do **not** cover, and what we ask of anyone who
redistributes the app.

No registered trademark is claimed here, and nothing in this file waives a right that exists without
one. "Glitch" on its own is an ordinary English word that other products use for their own purposes,
and nothing is asserted over the word in general. What is at stake is this application's identity: the
name Glitch, together with its logo and its mascot — and that artwork is covered by copyright whatever
else is true.

## What the licences already say

The Dart sources are under MPL-2.0. That licence grants no rights in a contributor's names or logos —
it says so itself, in section 2.3.

Everything under `assets/` — the logo, the mascot, the icon set — is excluded from that licence and
carries no permission to reuse it. See [assets/LICENSE](assets/LICENSE). Copyright in those files is
ours and is not granted to anyone; the bundled typefaces are third-party works under the SIL Open Font
License and each ships its own licence beside it.

So: the code is yours to take. The artwork is not.

## What we ask of a fork

Building the app for yourself needs nothing from this file. If you distribute a build to other people,
please rebrand it first:

- Use your own application name in the app, in stores and on release pages.
- Replace everything under `assets/`. This one is not a request — those files are not licensed to you.
- Change the Android application id and the Windows product name, so your build installs alongside
  ours instead of over it.
- Change the `glitch://` URL scheme. Two applications claiming one scheme means whichever installed
  last wins, and a user's links stop going where they expect.
- Do not describe the result as endorsed by, affiliated with or supported by this project.

The reason is practical rather than proprietary: a user handed a binary should be able to tell whose it
is, and should know who to ask when it misbehaves. A fork carrying our name and artwork sends those
questions to us and the trust to you.

## Referring to the project

Naming it needs no permission. "Compatible with Glitch", "a fork of Glitch", a comparison, an
article, a comment — all fine and accurate. Naming your own product so that people take it for ours is
what we are asking you not to do.
