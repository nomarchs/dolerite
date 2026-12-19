#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

mock_bin="$test_tmp/bin"
conf_dir="$test_tmp/home/.config/mise/conf.d"
mise_log="$test_tmp/mise.log"
mkdir -p "$mock_bin" "$test_tmp/home"
cat >"$mock_bin/mise" <<'SH'
#!/bin/bash
printf '%s offline=%s\n' "$*" "${MISE_OFFLINE:-}" >>"$DOLERITE_TEST_MISE_LOG"
SH
chmod +x "$mock_bin/mise"

export HOME="$test_tmp/home" PATH="$mock_bin:$ROOT/bin:$PATH" DOLERITE_PATH="$ROOT" DOLERITE_TEST_MISE_LOG="$mise_log"
unset XDG_CONFIG_HOME

assert_skills() {
  local skill
  for skill in dolerite diagnose-crash; do
    [[ $(readlink "$HOME/$1/$skill") == "${2:-$ROOT}/default/agents/skills/$skill" ]] || fail "the $skill skill is linked into $1"
  done
}

: >"$mise_log"
dolerite-agent-enable --refresh
[[ -z $(ls -A "$HOME") && ! -s $mise_log ]] || fail "refreshing sets up nothing on a machine without agents" "$(ls -A "$HOME")"
pass "refreshing sets up nothing on a machine without agents"

dolerite-agent-enable claude
[[ $(ls "$conf_dir") == $'dolerite-agent-account-claude.toml\ndolerite-agent-claude.toml' ]] ||
  fail "enabling an agent declares that agent and its account wrapper only" "$(ls "$conf_dir")"
[[ $(<"$mise_log") == "reshim offline=true" ]] || fail "enabling an agent builds its command without going online" "$(<"$mise_log")"
assert_skills .agents/skills
assert_skills .claude/skills
for dir in .codex .pi .gemini .hermes; do
  [[ ! -e $HOME/$dir ]] || fail "enabling one agent creates no folder for another" "$dir"
done
pass "enabling an agent sets up that agent alone"

: >"$mise_log"
dolerite-agent-enable claude
[[ ! -s $mise_log ]] || fail "enabling an agent again rebuilds nothing"
pass "enabling an agent again rebuilds nothing"

dolerite-agent-enable --user-install codex
[[ -L $conf_dir/dolerite-agent-account-codex.toml && ! -e $conf_dir/dolerite-agent-codex.toml ]] ||
  fail "a user's own install gets account switching without mise's copy"
assert_skills .codex/skills
pass "a user's own install gets account switching without mise's copy"

mkdir -p "$HOME/.hermes/profiles/james"
dolerite-agent-enable hermes
assert_skills .hermes/skills
assert_skills .hermes/profiles/james/skills
dolerite-agent-enable agy
assert_skills .gemini/config/skills
pass "Hermes profiles and Antigravity get the skills where they read them"

mkdir -p "$HOME/.local/state/dolerite/current/theme"
echo '{"name":"dolerite-system"}' >"$HOME/.local/state/dolerite/current/theme/pi.json"
dolerite-agent-enable pi
assert_skills .pi/agent/skills
[[ $(jq -r .theme "$HOME/.pi/agent/settings.json") == "dolerite-system" ]] || fail "Pi starts in the Dolerite theme"
echo '{"theme":"mine"}' >"$HOME/.pi/agent/settings.json"
dolerite-agent-enable pi
[[ $(jq -r .theme "$HOME/.pi/agent/settings.json") == "mine" ]] || fail "enabling Pi again keeps the theme the user chose"
pass "Pi starts in the Dolerite theme and keeps a later choice"

for agent in nonsense ../claude --bogus; do
  ! dolerite-agent-enable "$agent" 2>/dev/null || fail "an unknown agent is refused" "$agent"
done
pass "an unknown agent is refused"

# dolerite dev link moves DOLERITE_PATH; what is enabled follows it.
checkout="$test_tmp/checkout"
mkdir -p "$checkout/default"
cp -r "$ROOT/default/mise" "$checkout/default/"
mkdir -p "$checkout/default/agents"
cp -r "$ROOT/default/agents/skills" "$checkout/default/agents/"
: >"$mise_log"
DOLERITE_PATH="$checkout" dolerite-agent-enable --refresh
[[ $(readlink "$conf_dir/dolerite-agent-claude.toml") == "$checkout/default/mise/agents/claude.toml" &&
  $(readlink "$conf_dir/dolerite-agent-account-codex.toml") == "$checkout/default/mise/agent-accounts/codex.toml" ]] ||
  fail "refreshing repoints the declarations" "$(ls -l "$conf_dir")"
[[ ! -e $conf_dir/dolerite-agent-codex.toml && ! -e $HOME/.openclaw ]] || fail "refreshing enables nothing new"
for dir in .agents/skills .claude/skills .codex/skills .hermes/skills .hermes/profiles/james/skills; do
  assert_skills "$dir" "$checkout"
done
pass "refreshing repoints what is enabled and nothing else"
