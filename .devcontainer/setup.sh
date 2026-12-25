#!/bin/bash
# Prepare the OpenWrt SDK in /builder with this repository as a feed.
# Mirrors the setup steps of openwrt/gh-action-sdk's entrypoint.sh.

set -e

FEEDNAME=meshtastic
FEED_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd /builder

# Branch images (main, openwrt-24.10+) don't ship the SDK, only a setup.sh
# which downloads it. Release images already contain it.
# That setup.sh deletes its signing keys before downloading, so it can't be
# re-run after a failed download: rebuild the container instead.
[ -d scripts ] || bash setup.sh

# Use the GitHub mirrors of the default feeds, as CI does
sed \
	-e 's,https://git.openwrt.org/feed/,https://github.com/openwrt/,' \
	-e 's,https://git.openwrt.org/openwrt/,https://github.com/openwrt/,' \
	-e 's,https://git.openwrt.org/project/,https://github.com/openwrt/,' \
	feeds.conf.default > feeds.conf
echo "src-link $FEEDNAME $FEED_DIR/" >> feeds.conf

./scripts/feeds update -a
make defconfig
./scripts/feeds install -p "$FEEDNAME" -f -a
