#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

stub_bin="$test_tmp/bin"
mkdir -p "$stub_bin"

cat >"$stub_bin/pacman" <<'STUB'
#!/bin/bash
[[ $1 == "-Q" ]] || exit 1
shift
for package in "$@"; do
  case ",${DOLERITE_TEST_PACKAGES:-}," in
    *",$package,"*)
      echo "$package ${DOLERITE_TEST_VERSION:-0.1.0rc3-1}"
      exit 0
      ;;
  esac
done
echo "error: package '$1' was not found" >&2
exit 1
STUB
chmod +x "$stub_bin/pacman"

version() {
  DOLERITE_TEST_PACKAGES="$1" \
    DOLERITE_PATH="${2:-/usr/share/dolerite}" \
    PATH="$stub_bin:$PATH" \
    "$ROOT/bin/dolerite-version"
}

[[ $(version dolerite) == "0.1.0rc3-1" ]] || fail "version reports the stable package"
pass "version reports the stable package"

# A checkout reports its hash instead, so packages are irrelevant there.
[[ $(version "" "$test_tmp/checkout") == "dev" ]] || fail "version reports a dev checkout"
pass "version reports a dev checkout"

if version "" >/dev/null 2>&1; then
  fail "version fails when no Dolerite package is installed"
fi
pass "version fails when no Dolerite package is installed"
