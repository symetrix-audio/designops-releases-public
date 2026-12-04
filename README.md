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

1. In `fast-fish-react-app`, a release owner runs **Actions → Publish Update** with a release tag and a
   channel. It copies that release's files here as a **draft** release with the same tag, builds the
   channel's `manifest.json` (with the release notes from docs.symetrix.co), and opens a PR here.
2. **Check manifest** runs on the PR: it downloads the package from the release (still a draft, unless
   it's a promotion) and checks its size and SHA-256 against the manifest.
3. A release owner reviews and merges the PR. Until then a new release is a draft and its files can't be
   downloaded (a promotion reuses a release that is already public), but the PR itself is public: its tag, manifest and release notes are visible as soon as it opens.
4. **Publish release** publishes the release if it's a draft (latest for `stable`, pre-release otherwise), and
   GitHub Pages serves the new manifest at `updates.symetrix.co`.

To withdraw a release, publish the previous release to the channel again. Promoting a `test` release to
`stable` reuses the release already here; nothing is uploaded again.

## Rules

- `main` changes only through a PR approved by a release owner (`.github/CODEOWNERS`).
- Only release candidates and stable builds are published here. A nightly, even on `test`, becomes a public
  pre-release, so it needs a release owner's OK.
- No secrets and no workflows that use secrets in this repository.
- Manifests are written by the publish workflow, never by hand; their payload is base64.
