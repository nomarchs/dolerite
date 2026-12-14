mkdir -p ~/.config/dolerite

cat >~/.config/dolerite/agent.conf <<EOF
helper=$HOME/.local/share/dolerite/bin/dolerite-agent
EOF

cat >"$HOME/.local/bin/dolerite-shim" <<EOF
exec "$DOLERITE_PATH/bin/dolerite-agent" "$@"
EOF
