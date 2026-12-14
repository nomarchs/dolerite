#!/bin/bash

set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export DOLERITE_PATH=$ROOT XDG_CONFIG_HOME=$work/config NOTIFY_LOG=$work/notify.log
mkdir -p "$work/stubs"
printf '#!/bin/bash\n' >"$work/stubs/dolerite-restart-shell"
printf '#!/bin/bash\necho "$@" >>"$NOTIFY_LOG"\n' >"$work/stubs/dolerite-notification-send"
chmod +x "$work/stubs/"*
export PATH="$work/stubs:$ROOT/bin:$PATH"
preference=$XDG_CONFIG_HOME/fontconfig/conf.d/50-dolerite-input-method.conf

[[ $(dolerite-font-cjk) == "default" ]] || fail "with no preference the CJK forms are the default" "$(dolerite-font-cjk)"
pass "with no preference the CJK forms are the default"

dolerite-font-cjk tc
grep -q 'Noto Sans CJK TC' "$preference" || fail "setting tc writes the preference"
[[ $(dolerite-font-cjk) == "tc" ]] || fail "the current forms read back as set" "$(dolerite-font-cjk)"
grep -q "$(dolerite-i18n font.cjkChanged)" "$NOTIFY_LOG" || fail "a change is announced" "$(cat "$NOTIFY_LOG")"
pass "setting the CJK forms writes, reads back and announces the choice"

# A preference the first input method seeded reads back and can be changed.
rm "$preference"
python3 "$ROOT/default/input-methods/configure.py" font --seed kr
[[ $(dolerite-font-cjk) == "kr" ]] || fail "a seeded preference reads back" "$(dolerite-font-cjk)"
dolerite-font-cjk hk
[[ $(dolerite-font-cjk) == "hk" ]] || fail "a seeded preference can be changed" "$(dolerite-font-cjk)"
pass "the preference an input method seeded is the one the command changes"

dolerite-font-cjk default
[[ $(dolerite-font-cjk) == "default" ]] || fail "default reads back" "$(dolerite-font-cjk)"
! grep -q 'CJK' "$preference" || fail "default names no CJK forms" "$(cat "$preference")"
python3 "$ROOT/default/input-methods/configure.py" font --seed kr
[[ $(dolerite-font-cjk) == "default" ]] || fail "a later language or input method keeps an explicit default" "$(dolerite-font-cjk)"
pass "default returns to the system's choice, and later seeding keeps it"

if dolerite-font-cjk cn 2>/dev/null; then
  fail "an unknown variant is refused"
fi
pass "an unknown variant is refused"

