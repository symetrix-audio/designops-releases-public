# Cognio DesignOps Releases

Public home of Cognio DesignOps update manifests and release downloads. Cognio DesignOps checks these
manifests to tell users when a new version is available.

## Official URLs

| What | URL |
| --- | --- |
| Update manifest, per channel | `https://updates.symetrix.co/<channel>/manifest.json` (`stable`, `test`, `beta`) |
| Release downloads | `https://github.com/symetrix-audio/designops-releases-public/releases` |
| Release notes | `https://docs.symetrix.co/getting-started/release-notes/` |

Installed apps have these manifest URLs built in, so the domain and paths never change.

## What's here

- `<channel>/manifest.json`: the manifest for each channel, served by GitHub Pages from `main`.
- Releases: the release zip (and installer) for each published version. Only release candidates and
  stable releases are published here, never nightly builds.
- `index.html`, `CNAME`, `.nojekyll`: the landing page and the Pages setup for `updates.symetrix.co`.

## Changing a manifest

Every change goes through a pull request into `main` that a release owner approves (see
`.github/CODEOWNERS`). Use one short-lived branch per change, named for what it does, for example
`stable/1.2.0` or `test/1.2.1-rc1`. Once merged, Pages serves the new manifest within a few minutes.
