#!/usr/bin/env bash
# Fetch the latest release of open-eid/DigiDoc4-Client and update Casks/qdigidoc4.rb.
# Exits 0 without touching the cask when it is already up to date.
set -euo pipefail

UPSTREAM_REPO="open-eid/DigiDoc4-Client"
CASK_FILE="Casks/qdigidoc4.rb"

latest_json=$(curl -fsSL "https://api.github.com/repos/${UPSTREAM_REPO}/releases/latest")

tag=$(jq -r '.tag_name' <<<"$latest_json")
if [[ "$(jq -r '.draft' <<<"$latest_json")" == "true" ]] ||
   [[ "$(jq -r '.prerelease' <<<"$latest_json")" == "true" ]]; then
  echo "Latest release (${tag}) is a draft or prerelease; skipping."
  exit 0
fi

version="${tag#v}"

# The macOS artifact is named like qdigidoc4_4.11.2.5444.zip: the build number
# varies independently of the tag, so discover the asset by pattern instead of
# constructing its name. Excludes the qdigidoc4-NNNN-pdb.zip and
# qdigidoc4-dbg_*.zip assets, which do not match the pattern.
# `[0] // empty` selects the first match and, critically, yields empty output
# (not the string "null") when there is none, so the guard below works.
asset_url=$(jq -r '[.assets[].browser_download_url
                   | select(test("qdigidoc4_[0-9][0-9.]*\\.zip$"))][0] // empty' \
            <<<"$latest_json")
if [[ -z "$asset_url" ]]; then
  echo "ERROR: no macOS zip asset found in release ${tag}."
  exit 1
fi

current_version=$(sed -n 's/^  version "\(.*\)"$/\1/p' "$CASK_FILE" | head -n 1)
if [[ "$current_version" == "$version" ]]; then
  echo "Cask already at ${version}; nothing to do."
  exit 0
fi

echo "Updating qdigidoc4 cask: ${current_version:-<none>} -> ${version}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/qdigidoc4.zip" "$asset_url"

# Sanity-check that the asset really is the macOS app bundle before publishing.
asset_listing=$(unzip -l "$tmp/qdigidoc4.zip")
if ! grep "qdigidoc4.app/Contents/MacOS/qdigidoc4" <<<"$asset_listing" > /dev/null; then
  echo "ERROR: asset does not contain the qdigidoc4.app bundle; refusing to update."
  exit 1
fi

sha256=$(shasum -a 256 "$tmp/qdigidoc4.zip" | cut -d' ' -f1)

# Interpolate #{version} into the URL so Homebrew sees it as a versioned URL
# (a fully literal URL fails `brew audit` with "Use sha256 :no_check when URL
# is unversioned"). The asset filename embeds a build number that cannot be
# derived from the tag, so it stays literal.
asset_name="${asset_url##*/}"
releases_base="https://github.com/${UPSTREAM_REPO}/releases/download"

cat > "$CASK_FILE" <<EOF
cask "qdigidoc4" do
  version "${version}"
  sha256 "${sha256}"

  url "${releases_base}/v#{version}/${asset_name}"
  name "DigiDoc4 Client"
  desc "Estonian digital signature application (DigiDoc4)"
  homepage "https://github.com/open-eid/DigiDoc4-Client"

  depends_on macos: :sonoma

  app "qdigidoc4.app"

  zap trash: [
    "~/Library/Application Support/qdigidoc4",
    "~/Library/Caches/ee.ria.qdigidoc4",
    "~/Library/Preferences/ee.ria.qdigidoc4.plist",
    "~/Library/Saved Application State/ee.ria.qdigidoc4.savedState",
  ]
end
EOF

echo "Cask updated to ${version}."
