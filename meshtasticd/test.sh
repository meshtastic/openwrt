#!/bin/sh
#
# SPDX-License-Identifier: GPL-2.0-only
#
# Functional smoke tests for the meshtasticd subpackages. The package version
# is checked by the generic tests, so it is not tested here.

# shellcheck shell=busybox

case "$1" in
meshtasticd-full)
	[ -x /etc/init.d/meshtasticd ] || { echo "FAIL: init script missing"; exit 1; }
	[ -f /etc/config/meshtasticd ] || { echo "FAIL: /etc/config/meshtasticd missing"; exit 1; }
	[ -f /etc/meshtasticd/config.yaml ] || { echo "FAIL: /etc/meshtasticd/config.yaml missing"; exit 1; }

	# Start the daemon with a simulated radio. This needs no LoRa hardware
	# and skips the config file, so it can run inside the CI container while
	# still exercising the binary's startup and its full runtime closure.
	fsdir=$(mktemp -d)
	log="$fsdir/meshtasticd.log"

	# meshtasticd needs to be run from its data directory
	cd "$fsdir" || exit 1

	meshtasticd --sim --fsdir="$fsdir" > "$log" 2>&1 &
	pid=$!

	fail() {
		echo "FAIL: $1"
		cat "$log"
		kill "$pid" 2>/dev/null
		wait "$pid" 2>/dev/null
		cd / && rm -rf "$fsdir"
		exit 1
	}

	# Startup is slow on the emulated CI targets, so poll instead of
	# sleeping for a fixed time.
	i=0
	until grep -q "Running in simulated mode" "$log"; do
		kill -0 "$pid" 2>/dev/null || fail "meshtasticd exited during startup"
		i=$((i + 1))
		[ "$i" -lt 30 ] || fail "meshtasticd did not enter simulated mode"
		sleep 1
	done

	# The daemon runs until stopped: it must survive initialization.
	sleep 5
	kill -0 "$pid" 2>/dev/null || fail "meshtasticd exited after startup"

	kill "$pid"
	wait "$pid" 2>/dev/null
	cd / && rm -rf "$fsdir"

	echo "meshtasticd: simulated mode OK"
	;;

esac
