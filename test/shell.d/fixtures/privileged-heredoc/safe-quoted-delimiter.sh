cat <<'EOF' | sudo tee /etc/udev/rules.d/99-dolerite.rules >/dev/null
SUBSYSTEM=="power_supply", RUN+="/usr/bin/dolerite-powerprofiles-set $HOME"
EOF

cat <<"XML" | sudo tee /etc/dolerite/agent.xml >/dev/null
<config path="$HOME/.local/share/dolerite" />
XML
