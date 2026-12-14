# A plain redirect into /etc, no sudo: the command re-execs itself as root.
cat >/etc/dolerite/agent.conf <<EOF
helper=$HOME/.local/share/dolerite/bin/dolerite-agent
EOF
