#!/bin/sh
# macOS presentation convenience; does not change regression assertions.
set -eu

if [ "$(uname -s)" != "Darwin" ]; then
    printf '%s\n' "test:recording requires macOS. Use npm run test:headed on other platforms." >&2
    exit 1
fi

if [ "${ALLOW_PO_SUBMISSION:-}" != "true" ]; then
    printf '%s\n' "Set ALLOW_PO_SUBMISSION=true to authorize ERPNext QA transactions." >&2
    exit 1
fi

report="${REPORT_PATH:-reports/purchase-order.html}"
mkdir -p "$(dirname "$report")"

restore_phpstorm() {
    status=$?
    trap - 0
    osascript -e 'tell application "PhpStorm" to activate' || true
    exit "$status"
}
if [ "${HIDE_IDE:-true}" = "true" ]; then
    if osascript -e 'tell application "System Events" to set visible of process "PhpStorm" to false'; then
        trap restore_phpstorm 0
    else
        printf '%s\n' "Cannot hide PhpStorm. Authorize Apple Events or use HIDE_IDE=false." >&2
        exit 1
    fi
fi

HEADLESS=false npm test -- --tags "${TEST_TAGS:-@purchase-order}" --format "html:$report" "$@"
