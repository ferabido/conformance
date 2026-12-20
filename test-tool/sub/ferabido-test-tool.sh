#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
#
# Substitute for the test-tool subcommands that ferabido's own helper binary
# `ferabido-test-tool` answers (ferabido issue #192, crate crates/ferabido-test-tool).
# The files sub/<subcommand> are symbolic links to this script; the
# subcommand is the name it was called by (or $FERABIDO_TEST_TOOL_SUB, set by
# substitutes that route only some actions here, like sub/ref-store).
#
# ferabido-test-tool is found as
#   1. $FERABIDO_TEST_TOOL,
#   2. ferabido-test-tool next to $FERABIDO (when FERABIDO names a path),
#   3. ferabido-test-tool on PATH.
# Without one the call goes to the reference test-tool (or fails with 127
# under FERABIDO_TEST_TOOL_STRICT=1), like the other substitutes.

sub=${FERABIDO_TEST_TOOL_SUB:-${0##*/}}

find_ferabido_test_tool () {
	if test -n "$FERABIDO_TEST_TOOL"
	then
		echo "$FERABIDO_TEST_TOOL"
		return
	fi
	case ${FERABIDO:-} in
	*/*)
		if test -x "${FERABIDO%/*}/ferabido-test-tool"
		then
			echo "${FERABIDO%/*}/ferabido-test-tool"
			return
		fi
		;;
	esac
	command -v ferabido-test-tool
}

tool=$(find_ferabido_test_tool)
if test -n "$tool" && test -x "$tool"
then
	if test -n "${FERABIDO_CONFORMANCE_TAP:-}"
	then
		printf '# ferabido-routed: test-tool %s\n' "$sub" >>"$FERABIDO_CONFORMANCE_TAP"
	fi
	exec "$tool" "$sub" "$@"
fi

if test "$FERABIDO_TEST_TOOL_STRICT" = 1
then
	echo "test-tool (ferabido): ferabido-test-tool not found for $sub; set FERABIDO_TEST_TOOL" >&2
	exit 127
fi
if test -n "$FERABIDO_TEST_TOOL_FORWARD_LOG"
then
	echo "$sub ${1:-}" >>"$FERABIDO_TEST_TOOL_FORWARD_LOG"
fi
exec "${REF_TEST_TOOL:?REF_TEST_TOOL not set}" "$sub" "$@"
