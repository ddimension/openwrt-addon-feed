#!/bin/bash
# Is there a newer OpenWrt release than the one .github/ci/sdk-tags pins?
#
#   .github/ci/check-sdk-release.sh            # report only
#   .github/ci/check-sdk-release.sh --issue    # also open one GitHub issue per
#                                              # new release (needs gh, GH_TOKEN)
#
# Run weekly by .github/workflows/sdk-release.yml. It asks github.com for the
# release tags and ghcr.io for the images, never the OpenWrt download hosts.
# A release counts only once the SDK image exists for every architecture of the
# build matrix: the images appear some time after the tag.
set -euo pipefail
cd "$(dirname "$0")/../.."

ISSUE=0
[ "${1:-}" != --issue ] || ISSUE=1

# the architectures CI builds, from the matrix itself
ARCHS="$(awk '/^        arch:/ { on = 1; next } on && /^    [a-z]/ { exit } on && $1 == "-" { print $2 }' .github/workflows/build.yml)"
[ -n "$ARCHS" ] || { echo "::error::no architectures found in build.yml"; exit 1; }

TOKEN="$(curl -fsS --retry 3 -m 30 'https://ghcr.io/token?scope=repository:openwrt/sdk:pull' | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')"
[ -n "$TOKEN" ] || { echo "::error::no pull token from ghcr.io"; exit 1; }

# 0 = image exists, 1 = not there; anything else ends the script
have_image() {
	local code
	code="$(curl -sS --retry 3 -m 30 -o /dev/null -w '%{http_code}' -I \
		-H "Authorization: Bearer $TOKEN" \
		-H 'Accept: application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.list.v2+json, application/vnd.docker.distribution.manifest.v2+json' \
		"https://ghcr.io/v2/openwrt/sdk/manifests/$1")"
	case "$code" in
	200) return 0 ;;
	404) return 1 ;;
	*) echo "::error::ghcr.io answered $code for $1" >&2; exit 1 ;;
	esac
}

while read -r release pinned; do
	if ! [[ "$pinned" =~ ^v([0-9]+\.[0-9]+)\.[0-9]+$ ]]; then
		echo "$release: $pinned is not a numbered release, skipped"
		continue
	fi
	series="${BASH_REMATCH[1]}"
	# final releases only, no -rc
	tags="$(git ls-remote --tags --refs https://github.com/openwrt/openwrt.git "v$series.*")"
	# shellcheck disable=SC2001
	newest="$(sed 's#.*refs/tags/##' <<<"$tags" | { grep -xE "v${series//./\\.}\.[0-9]+" || true; } | sort -V | tail -1)"
	[ -n "$newest" ] || { echo "::error::no release tags for $series"; exit 1; }

	if [ "$(printf '%s\n%s\n' "$pinned" "$newest" | sort -V | tail -1)" = "$pinned" ]; then
		echo "$release: $pinned is the newest release"
		continue
	fi

	missing=""
	for a in $ARCHS; do
		have_image "$a-$newest" || missing="$missing $a"
	done
	if [ -n "$missing" ]; then
		echo "::notice::$release: $newest is out, SDK image still missing for:$missing"
		continue
	fi

	echo "::notice::$release: $newest is out, sdk-tags pins $pinned"
	[ "$ISSUE" = 1 ] || continue

	# Closed issues count too: closing one means "seen", not "tell me again".
	title="OpenWrt $newest is out ($release builds with $pinned)"
	titles="$(gh issue list --state all --limit 500 --json title --jq '.[].title')"
	if grep -qF "OpenWrt $newest is out ($release " <<<"$titles"; then
		echo "$release: issue for $newest exists already"
		continue
	fi
	gh issue create --title "$title" --body "The SDK images of OpenWrt $newest exist for every architecture we build.

To switch: in \`.github/ci/sdk-tags\` change the line to \`$release $newest\` and push it to main. That push builds and publishes the main channel; stable follows with \`scripts/stable-take.sh --ci\`.

Opened by \`.github/ci/check-sdk-release.sh\`. Closing this issue silences it for $newest."
done < <(sed 's/#.*//' .github/ci/sdk-tags | awk 'NF == 2')
