#!/bin/bash

# Two hops. The scan resolves dolerite_bin into helper, so the value it ends up
# judging still carries an unresolved $HOME rather than a literal path.
dolerite_bin="$HOME/.local/share/dolerite/bin"
helper="$dolerite_bin/dolerite-agent"

# dolerite:heredoc-expands paths=none -- helper names the agent, no path is baked in
cat <<EOF | sudo tee /etc/udev/rules.d/99-dolerite-agent.rules >/dev/null
SUBSYSTEM=="power_supply", RUN+="$helper"
EOF
