<!-- ABOUT: How a release describes itself: one JSON file per version, and what CI writes from it. -->

# Release notes

`releases/<version>.json` is the one source a release describes itself from. CI reads it when the
`v<version>` tag is pushed and writes the GitHub release's body, the `release.json` asset the app's
update check reads (carrying each ABI's APK `file`, `sha256` and `size` in bytes), and Play's «What's new»
per locale (`docs/map/release.md`, *Release notes*). A tag without its file fails the release.

```json
{
  "version": "0.5.0",
  "security": false,
  "play": false,
  "notes": {
    "en": "…",
    "ru": "…",
    "tr": "…",
    "zh": "…",
    "es": "…",
    "de": "…"
  }
}
```

- `version` is the semantic version of the tag, without the `v`; a pre-release tag (`v0.5.0-rc.1`) uses
  the file of its base version, and `tool/release_files.dart` adds that it is a candidate; `-rc.<n>` and `-ci.<n>` are the only suffixes. A test tag needs one as well, on a
  fork too: `v0.5.0-ci.1` reads `releases/0.5.0.json` from the commit it tags.
- `security` is `true` for a version that fixes a security issue.
- `play` is `false` when the file is committed for the tag, and `true` once Google Play's staged rollout
  reaches everyone. Commit that, then run the release workflow by hand with the version: it rewrites
  the release's `release.json`, so a Play install is not told of a version Play does not offer yet.
- `notes` holds all six locales, each at most 400 characters, in the present tense, in the product's
  copy style (`docs/map/copy.md`). Every locale is required; the `copywriter` agent writes them.

## A security fix stays generic

A version that fixes a security issue sets `"security": true` and says only «fixes a security issue» in
each locale. No note, in any locale, names the vulnerability, where it is or what triggers it: until most
users have updated, a description is a recipe against those still on the old version. The details go in a
later version's notes or in an advisory.
