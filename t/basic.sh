#!/bin/sh
# Tests that do not need root privileges.
set -u

BIN=${SETUSERGROUPS:-./setusergroups}
fail=0

ok() { echo "ok - $1"; }
ng() { echo "not ok - $1"; fail=1; }

# Expect exit status 111 and output matching a pattern.
expect_111() {
  desc=$1; pattern=$2; shift 2
  out=$("$@" 2>&1)
  rc=$?
  if [ "$rc" -eq 111 ] && echo "$out" | grep -q "$pattern"; then
    ok "$desc"
  else
    ng "$desc (rc=$rc, out=$out)"
  fi
}

expect_111 "no arguments prints usage" "Usage:" "$BIN"
expect_111 "missing child prints usage" "Usage:" "$BIN" root
expect_111 "unknown account is rejected" "unknown user: no-such-user-xyz" \
  "$BIN" no-such-user-xyz true

if [ "$(id -u)" -ne 0 ]; then
  # A non-root user must not be able to switch to another account.
  expect_111 "non-root cannot switch account" "setgid failed" "$BIN" root true
fi

exit $fail
