# Cognio DesignOps releases

Public releases of Cognio DesignOps and the update feed the app checks.

## Official URLs

| What | URL |
|---|---|
| Update manifests | `https://updates.symetrix.co/<channel>/manifest.json` (`stable`, `test`, `beta`) |
| Release downloads | `https://github.com/symetrix-audio/designops-releases-public/releases/download/<tag>/<file>` |
| Release notes | `https://docs.symetrix.co/getting-started/release-notes/` |

Installed apps keep these URLs for good, so the domain, paths and repository name must not change.

## How a release is published

### `stable` and `beta`: reviewed

1. In `fast-fish-react-app`, a release owner runs **Actions → Publish Update** with a release tag and a
   channel. It copies that release's files here as a **draft** release with the same tag, builds the
   channel's `manifest.json` (with the release notes from docs.symetrix.co, if there are any), and opens a PR here.
2. **Check manifest** runs on the PR: it downloads the package from the release (still a draft, unless
   it's a promotion) and checks its size and SHA-256 against the manifest.
3. A release owner reviews and merges the PR. Until then a new release is a draft and its files can't be
   downloaded (a promotion reuses a release that is already public), but the PR itself is public: its tag, manifest and release notes are visible as soon as it opens.
4. **Publish release** publishes the release if it's a draft (latest for `stable`, pre-release otherwise), and
   GitHub Pages serves the new manifest at `updates.symetrix.co`.

### `test`: every nightly, unreviewed

After each nightly build with a new `buildVersion`, `fast-fish-react-app`'s **Build Installer** runs Publish Update
for channel `test`. It copies the build's files here as a published **pre-release**, checks the download against the
manifest, and pushes `test/manifest.json` straight to `main` as `symetrixbuilduser` (the AutomateBuild team bypasses
the ruleset). A rebuild with the same `buildVersion` isn't published: installed test builds wouldn't be offered it.
Nightlies carry no release notes, so the Update dialog shows *No release notes were provided.*, as it does on any
channel published without them. **Check direct push** fails on a direct push that changes any other file or comes
from anyone else, and checks the pushed manifest as Check manifest would. Publish Update run by hand for `test` does
the same, and can use the docs page's notes.

To withdraw a release, publish the previous release to the channel again. Promoting a `test` release to
`stable` reuses the release already here; nothing is uploaded again.

## Rules

- `main` changes only through a PR approved by a release owner (`.github/CODEOWNERS`), except `test/manifest.json`,
  which the nightly publish pushes directly.
- Every nightly is published here as a public pre-release, without release notes, and offered on `test`. Builds
  reach `beta` and `stable` only through a reviewed PR.
- No secrets and no workflows that use secrets in this repository.
- Manifests are written by the publish workflow, never by hand; their payload is base64.
