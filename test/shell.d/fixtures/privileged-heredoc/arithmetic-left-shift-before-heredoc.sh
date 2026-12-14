mask=$((1 << bits))

cat >/etc/dolerite/agent.conf <<EOF
helper=$HOME/.local/share/dolerite/bin/dolerite-agent
EOF
