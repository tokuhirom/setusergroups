#!/bin/sh
# Tests that need root privileges. Skipped (exit 77) when not run as root.
set -u

if [ "$(id -u)" -ne 0 ]; then
  echo "SKIP: needs root"
  exit 77
fi

BIN=${SETUSERGROUPS:-./setusergroups}
ACCOUNT=${TEST_ACCOUNT:-nobody}
fail=0

ok() { echo "ok - $1"; }
ng() { echo "not ok - $1"; fail=1; }

is() {
  if [ "$2" = "$3" ]; then
    ok "$1"
  else
    ng "$1 (got '$2', expected '$3')"
  fi
}

sorted_groups() { tr ' ' '\n' | sort -n | tr '\n' ' '; }

is "uid is switched" "$("$BIN" "$ACCOUNT" id -u)" "$(id -u "$ACCOUNT")"
is "user name is switched" "$("$BIN" "$ACCOUNT" id -un)" "$ACCOUNT"
is "gid is switched" "$("$BIN" "$ACCOUNT" id -g)" "$(id -g "$ACCOUNT")"
# Supplementary groups must be exactly the account's (root's groups are dropped).
is "supplementary groups are the account's" \
  "$("$BIN" "$ACCOUNT" id -G | sorted_groups)" \
  "$(id -G "$ACCOUNT" | sorted_groups)"

"$BIN" "$ACCOUNT" sh -c 'exit 7'
is "exit status of child is passed through" "$?" 7

"$BIN" "$ACCOUNT" /no/such/command 2>/dev/null
is "exec failure exits 111" "$?" 111

# The switched process must not be able to switch back to root.
# Copy the binary to a directory the target account can read.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp "$BIN" "$tmp/setusergroups"
chmod 755 "$tmp" "$tmp/setusergroups"
out=$("$BIN" "$ACCOUNT" "$tmp/setusergroups" root id -u 2>&1)
rc=$?
if [ "$rc" -eq 111 ] && echo "$out" | grep -q "setgid failed"; then
  ok "cannot regain root after switching"
else
  ng "cannot regain root after switching (rc=$rc, out=$out)"
fi

exit $fail
