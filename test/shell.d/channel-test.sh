#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

source "$SHELL_TEST_DIR/fixtures/sudo-boundary-test.sh"
test_tmp="$boundary_tmp"
package_root="$SUDO_TEST_ROOT"
copy_boundary_file bin/dolerite-channel-set
python3 - "$SUDO_TEST_ROOT/bin/dolerite-channel-set" "$package_root" <<'PYTHON'
import sys
from pathlib import Path
p = Path(sys.argv[1])
p.write_text(p.read_text().replace("/usr/share/dolerite", sys.argv[2]))
PYTHON

stub_bin="$SUDO_TEST_ROOT/bin"
log_file="$test_tmp/channel.log"
mkdir -p "$stub_bin" "$test_tmp/home"

write_stub() {
  local name="$1"
  local body="$2"

  rm -f "$stub_bin/$name"
  cat >"$stub_bin/$name" <<<"$body"
  chmod +x "$stub_bin/$name"
}

write_stub dolerite-refresh-pacman '#!/bin/bash
printf "refresh" >>"$DOLERITE_CHANNEL_TEST_LOG"
for arg in "$@"; do printf "\t%s" "$arg" >>"$DOLERITE_CHANNEL_TEST_LOG"; done
printf "\n" >>"$DOLERITE_CHANNEL_TEST_LOG"
'

write_stub sudo '#!/bin/bash
printf "sudo" >>"$DOLERITE_CHANNEL_TEST_LOG"
for arg in "$@"; do printf "\t%s" "$arg" >>"$DOLERITE_CHANNEL_TEST_LOG"; done
printf "\n" >>"$DOLERITE_CHANNEL_TEST_LOG"
'

/usr/bin/cp "$stub_bin/sudo" "$SUDO_TEST_ROOT/mock/sudo"

write_stub dolerite-dev-unlink '#!/bin/bash
printf "unlink" >>"$DOLERITE_CHANNEL_TEST_LOG"
for arg in "$@"; do printf "\t%s" "$arg" >>"$DOLERITE_CHANNEL_TEST_LOG"; done
printf "\n" >>"$DOLERITE_CHANNEL_TEST_LOG"
'

write_stub dolerite-state '#!/bin/bash
printf "state" >>"$DOLERITE_CHANNEL_TEST_LOG"
for arg in "$@"; do printf "\t%s" "$arg" >>"$DOLERITE_CHANNEL_TEST_LOG"; done
printf "\n" >>"$DOLERITE_CHANNEL_TEST_LOG"
'

write_stub dolerite-update '#!/bin/bash
printf "update" >>"$DOLERITE_CHANNEL_TEST_LOG"
for arg in "$@"; do printf "\t%s" "$arg" >>"$DOLERITE_CHANNEL_TEST_LOG"; done
printf "\tDOLERITE_PATH=%s" "$DOLERITE_PATH" >>"$DOLERITE_CHANNEL_TEST_LOG"
printf "\n" >>"$DOLERITE_CHANNEL_TEST_LOG"
printf "path-at-update\t%s\n" "$PATH" >>"$DOLERITE_CHANNEL_TEST_LOG"
'

write_stub gum '#!/bin/bash
printf "gum" >>"$DOLERITE_CHANNEL_TEST_LOG"
for arg in "$@"; do printf "\t%s" "$arg" >>"$DOLERITE_CHANNEL_TEST_LOG"; done
printf "\n" >>"$DOLERITE_CHANNEL_TEST_LOG"
exit 0
'

write_stub git '#!/bin/bash
printf "git" >>"$DOLERITE_CHANNEL_TEST_LOG"
for arg in "$@"; do printf "\t%s" "$arg" >>"$DOLERITE_CHANNEL_TEST_LOG"; done
printf "\n" >>"$DOLERITE_CHANNEL_TEST_LOG"
if [[ $1 == "clone" ]]; then
  dest="${@: -1}"
  /usr/bin/cp -a "$SUDO_TEST_ROOT" "$dest"
  mkdir -p "$dest/.git" "$dest/shell"
fi
'

write_stub dolerite-dev-link '#!/bin/bash
printf "link" >>"$DOLERITE_CHANNEL_TEST_LOG"
for arg in "$@"; do printf "\t%s" "$arg" >>"$DOLERITE_CHANNEL_TEST_LOG"; done
printf "\n" >>"$DOLERITE_CHANNEL_TEST_LOG"
'

write_stub pacman '#!/bin/bash
[[ $1 == "-Q" && $2 == "dolerite" && ${DOLERITE_TEST_PACKAGES:-} == "dolerite" ]]
'

run_channel() {
  : >"$log_file"
  DOLERITE_CHANNEL_TEST_LOG="$log_file" \
    DOLERITE_PATH="${DOLERITE_TEST_PATH:-$package_root}" \
    DOLERITE_REGION_FILE="${DOLERITE_TEST_REGION_FILE:-$test_tmp/no-region}" \
    HOME="$test_tmp/home" \
    PATH="${DOLERITE_TEST_PATH_PREFIX:+$DOLERITE_TEST_PATH_PREFIX:}$stub_bin:$ROOT/bin:$PATH" \
    "${DOLERITE_TEST_PATH:-$package_root}/bin/dolerite-channel-set" "$@"
}

assert_log_line() {
  local expected="$1"
  local description="$2"

  grep -Fx -- "$expected" "$log_file" >/dev/null || fail "$description" "$(cat "$log_file")"
  pass "$description"
}

run_channel stable
assert_log_line 'refresh' "stable refreshes pacman"
assert_log_line $'sudo\tenv\tDOLERITE_UPDATE_PACMAN=1\tpacman\t-S\t--needed\t--noconfirm\tdolerite\tdolerite-settings' "stable installs stable Dolerite packages"
assert_log_line $'unlink\t--no-reboot' "stable restores the package-backed Dolerite path without an early reboot prompt"
assert_log_line $'update\t-y\tDOLERITE_PATH='"$package_root" "stable runs the normal update pipeline from the package-backed path"
if grep -q $'^state\tset\treboot-required$' "$log_file"; then
  fail "stable does not require reboot when already package-backed" "$(cat "$log_file")"
fi
pass "stable does not require reboot when already package-backed"

active_checkout="$test_tmp/active-checkout"
/usr/bin/cp -a "$package_root" "$active_checkout"
# A dev-linked login has the checkout's bin first on PATH, here twice and once
# with a trailing slash.
DOLERITE_TEST_PATH="$active_checkout" DOLERITE_TEST_PATH_PREFIX="$active_checkout/bin:$active_checkout/bin/:$active_checkout/bin" run_channel stable
assert_log_line 'refresh' "leaving dev refreshes pacman"
assert_log_line $'sudo\tenv\tDOLERITE_UPDATE_PACMAN=1\tpacman\t-S\t--needed\t--noconfirm\tdolerite\tdolerite-settings' "leaving dev installs stable Dolerite packages"
assert_log_line $'unlink\t--no-reboot' "leaving dev unlinks without an early reboot prompt"
assert_log_line $'state\tset\treboot-required' "leaving dev marks reboot required"
assert_log_line $'update\t-y\tDOLERITE_PATH='"$package_root" "leaving dev runs the normal update pipeline from the package-backed path"
[[ $(grep -E $'^(unlink|state|update)\t' "$log_file") == $'unlink\t--no-reboot\nstate\tset\treboot-required\nupdate\t-y\tDOLERITE_PATH='"$package_root" ]] ||
  fail "leaving dev defers the reboot prompt until the update restart stage" "$(cat "$log_file")"
if grep -E $'^path-at-update\t' "$log_file" | grep -Fq "$active_checkout/bin"; then
  fail "leaving dev hands the update a PATH without the unlinked checkout" "$(cat "$log_file")"
fi
pass "leaving dev hands the update a PATH without the unlinked checkout"
pass "leaving dev defers the reboot prompt until the update restart stage"

checkout="$test_tmp/home/dolerite"
mkdir -p "$checkout"
if run_channel dev >"$test_tmp/occupied.out" 2>"$test_tmp/occupied.err"; then
  fail "dev refuses to use an occupied non-checkout path"
fi

grep -q "already exists and is not a git checkout" "$test_tmp/occupied.err" || fail "dev explains occupied checkout paths" "$(cat "$test_tmp/occupied.err")"
if grep -Fx 'refresh' "$log_file" >/dev/null; then
  fail "dev validates checkout path before changing packages" "$(cat "$log_file")"
fi
pass "dev refuses occupied non-checkout paths before package changes"

rmdir "$checkout"
run_channel dev
assert_log_line $'gum\tconfirm\t--default=false\tSwitch to dev channel?' "dev asks for confirmation"
assert_log_line 'refresh' "dev refreshes pacman"
assert_log_line $'sudo\tenv\tDOLERITE_UPDATE_PACMAN=1\tpacman\t-S\t--needed\t--noconfirm\tdolerite\tdolerite-settings' "dev keeps the packaged Dolerite installed"
assert_log_line $'git\tclone\t--filter=blob:none\thttps://github.com/nomarchs/dolerite.git\t'"$checkout" "dev clones the source checkout to ~/dolerite"
assert_log_line $'link\t'"$checkout"$'\t--no-reboot' "dev links ~/dolerite without an early reboot prompt"
assert_log_line $'state\tset\treboot-required' "dev defers the reboot prompt to the update pipeline"
assert_log_line $'update\t-y\tDOLERITE_PATH='"$checkout" "dev runs the normal update pipeline from the source checkout"
[[ $(grep -E '^(git|link|state|refresh|sudo|update)' "$log_file") == $'git\tclone\t--filter=blob:none\thttps://github.com/nomarchs/dolerite.git\t'"$checkout"$'\nlink\t'"$checkout"$'\t--no-reboot\nstate\tset\treboot-required\nrefresh\nsudo\tenv\tDOLERITE_UPDATE_PACMAN=1\tpacman\t-S\t--needed\t--noconfirm\tdolerite\tdolerite-settings\nupdate\t-y\tDOLERITE_PATH='"$checkout" ]] ||
  fail "dev activates the checkout before changing or updating packages" "$(cat "$log_file")"
pass "dev activates the checkout before changing or updating packages"

DOLERITE_TEST_PATH="$checkout" run_channel stable
assert_log_line $'unlink\t--no-reboot' "switching from dev to stable unlinks without an early reboot prompt"
assert_log_line $'state\tset\treboot-required' "switching from dev to stable marks reboot required"

run_channel dev
if grep -q $'^git\tclone\t' "$log_file"; then
  fail "dev reuses an existing checkout" "$(cat "$log_file")"
fi
assert_log_line $'link\t'"$checkout"$'\t--no-reboot' "switching back to dev links ~/dolerite"
pass "switching back to dev reuses the existing ~/dolerite checkout"

printf 'cn\n' >"$test_tmp/region"
if DOLERITE_TEST_REGION_FILE="$test_tmp/region" run_channel dev >"$test_tmp/region.out" 2>"$test_tmp/region.err"; then
  fail "dev refuses a checkout without this machine's region"
fi
grep -q "does not support the 'cn' region" "$test_tmp/region.err" || fail "dev explains the missing region" "$(cat "$test_tmp/region.err")"
if grep -Eq $'^(link|refresh)\t' "$log_file"; then
  fail "dev refuses before linking or refreshing pacman" "$(cat "$log_file")"
fi
pass "dev refuses a checkout without the region before touching pacman"

# A directory with the region's name, or a helper that cannot run, is not
# support: the refresh after linking would fail with dev already linked.
mkdir -p "$checkout/default/regions/cn"
touch "$checkout/bin/dolerite-apply-pacman"
chmod +x "$checkout/bin/dolerite-apply-pacman"
if DOLERITE_TEST_REGION_FILE="$test_tmp/region" run_channel dev >"$test_tmp/region.out" 2>"$test_tmp/region.err"; then
  fail "dev refuses an empty region profile"
fi
if grep -Eq $'^(link|refresh)\t' "$log_file"; then
  fail "dev refuses an empty region profile before linking or refreshing pacman" "$(cat "$log_file")"
fi
mkdir -p "$checkout/default/regions/cn/pacman"
cn_fragments=(mirrorlist.prepend)
for missing in "${cn_fragments[@]}"; do
  for fragment in "${cn_fragments[@]}"; do
    if [[ $fragment == "$missing" ]]; then
      rm -f "$checkout/default/regions/cn/pacman/$fragment"
    else
      touch "$checkout/default/regions/cn/pacman/$fragment"
    fi
  done
  if DOLERITE_TEST_REGION_FILE="$test_tmp/region" run_channel dev >"$test_tmp/region.out" 2>"$test_tmp/region.err"; then
    fail "dev refuses a region profile without $missing"
  fi
  if grep -Eq $'^(link|refresh)\t' "$log_file"; then
    fail "dev refuses a profile without $missing before linking or refreshing pacman" "$(cat "$log_file")"
  fi
done
touch "${cn_fragments[@]/#/$checkout/default/regions/cn/pacman/}"
chmod -x "$checkout/bin/dolerite-apply-pacman"
if DOLERITE_TEST_REGION_FILE="$test_tmp/region" run_channel dev >"$test_tmp/region.out" 2>"$test_tmp/region.err"; then
  fail "dev refuses a checkout whose pacman helper cannot run"
fi
if grep -Eq $'^(link|refresh)\t' "$log_file"; then
  fail "dev refuses incomplete region support before linking or refreshing pacman" "$(cat "$log_file")"
fi
pass "dev refuses a region profile missing any fragment or a helper that cannot run"

chmod +x "$checkout/bin/dolerite-apply-pacman"
DOLERITE_TEST_REGION_FILE="$test_tmp/region" run_channel dev
assert_log_line 'refresh' "dev proceeds with a checkout that supports the region"

current_channel() {
  DOLERITE_TEST_PACKAGES="$1" \
    PATH="$stub_bin:$ROOT/bin:$PATH" \
    "$ROOT/bin/dolerite-channel-current"
}

[[ $(DOLERITE_PATH=/usr/share/dolerite current_channel dolerite) == "stable" ]] || fail "current channel detects stable"
[[ $(DOLERITE_PATH=/usr/share/dolerite current_channel "") == "unknown" ]] || fail "current channel is unknown without the dolerite package"
pass "current channel detects stable from the installed package"

[[ $(DOLERITE_PATH="$test_tmp/dev-checkout" current_channel dolerite) == "dev" ]] || fail "current channel detects dev from DOLERITE_PATH"
pass "current channel honors a dev link outside ~/dolerite"

# A shell without the session environment, like plain SSH, has no DOLERITE_PATH.
said=$(unset DOLERITE_PATH; current_channel dolerite 2>&1) || fail "current channel survives an unset DOLERITE_PATH" "$said"
[[ $said == "stable" ]] || fail "an unset DOLERITE_PATH is the package-backed install" "$said"
pass "current channel treats an unset DOLERITE_PATH as the package-backed install"
