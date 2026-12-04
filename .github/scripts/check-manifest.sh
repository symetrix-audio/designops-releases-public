#!/usr/bin/env bash
# Checks <channel>/manifest.json against the release it points at: the release exists in this repo
# (draft or published), and the package's size and SHA-256 (and, for a zip, the installer inside)
# match the manifest. The app makes its own checks; this one protects the download.
#
#   GH_TOKEN=... GITHUB_REPOSITORY=owner/repo .github/scripts/check-manifest.sh stable/manifest.json
set -euo pipefail

manifest=$1
channel=$(basename "$(dirname "$manifest")")
fail() { echo "::error file=$manifest::$*"; exit 1; }

[ -s "$manifest" ] || fail "the manifest is empty"
jq -e '.format == 1 and (.payload | type) == "string" and (.signatures | type) == "array"' "$manifest" > /dev/null \
  || fail "not a format-1 manifest envelope"
payload=$(jq -r .payload "$manifest" | base64 -d) || fail "payload is not base64"
field() { jq -r "$1 // empty" <<< "$payload"; }

[ "$(field .product)" = cognio-designops ] || fail "product is '$(field .product)'"
[ "$(field .channel)" = "$channel" ] || fail "channel is '$(field .channel)' in the $channel folder"
version=$(field .version)
build_version=$(field .buildVersion)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "version '$version' is not like 1.2.0"
[[ "$build_version" =~ ^[0-9]+(\.[0-9]+)*$ ]] || fail "buildVersion '$build_version' is not numeric"

url=$(field .package.url)
format=$(field .package.format)
prefix="https://github.com/$GITHUB_REPOSITORY/releases/download/"
[[ "$url" == "$prefix"*/* ]] || fail "package.url must be a release asset of $GITHUB_REPOSITORY: $url"
rest=${url#"$prefix"}
tag=${rest%%/*}
asset=${rest#*/}

# Drafts have no tag yet; they're found by name (publish_update.yml names them after the tag).
if release=$(gh api "repos/$GITHUB_REPOSITORY/releases/tags/$tag" 2> /dev/null); then
  state=published
else
  release=$(gh api "repos/$GITHUB_REPOSITORY/releases?per_page=100" --jq "[.[] | select(.draft and .name == \"$tag\")][0] // empty")
  [ -n "$release" ] || fail "no release or draft release '$tag' in $GITHUB_REPOSITORY"
  state=draft
fi
asset_id=$(jq -r --arg n "$asset" '.assets[] | select(.name == $n) | .id' <<< "$release")
[ -n "$asset_id" ] || fail "release '$tag' has no asset '$asset'"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
gh api -H 'Accept: application/octet-stream' "repos/$GITHUB_REPOSITORY/releases/assets/$asset_id" > "$work/package"
[ "$(stat -c %s "$work/package")" = "$(field .package.size)" ] || fail "$asset is $(stat -c %s "$work/package") bytes; the manifest says $(field .package.size)"
[ "$(sha256sum "$work/package" | cut -d' ' -f1)" = "$(field .package.sha256)" ] || fail "$asset's SHA-256 doesn't match the manifest"

case "$format" in
  zip)
    installer=$(field .package.installer.path)
    entries=$(unzip -Z1 "$work/package")
    [ "$entries" = "$installer" ] || fail "the zip must hold only $installer; it holds: $(tr '\n' ' ' <<< "$entries")"
    unzip -q "$work/package" -d "$work/unzipped"
    [ "$(stat -c %s "$work/unzipped/$installer")" = "$(field .package.installer.size)" ] || fail "$installer size doesn't match the manifest"
    [ "$(sha256sum "$work/unzipped/$installer" | cut -d' ' -f1)" = "$(field .package.installer.sha256)" ] || fail "$installer SHA-256 doesn't match the manifest"
    ;;
  exe) ;;
  *) fail "package.format '$format' is not zip or exe" ;;
esac

echo "OK $channel: $version (build $build_version), $asset from $state release $tag"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    echo "### \`$channel\`: Cognio DesignOps $version (build $build_version)"
    echo
    echo "| | |"
    echo "|---|---|"
    echo "| Release | \`$tag\` ($state) |"
    echo "| Package | \`$asset\` ($format, $(field .package.size) bytes), size and SHA-256 match |"
    echo "| Minimum version | $(field .minimumVersion) |"
    echo "| Release notes | $(field .notesUrl) |"
    echo "| Signatures | $(jq '.signatures | length' "$manifest") |"
    echo
    echo "<details><summary>Notes shown in the Update dialog</summary>"
    echo
    field .notes
    echo
    echo "</details>"
    echo
  } >> "$GITHUB_STEP_SUMMARY"
fi
