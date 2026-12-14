# `>|` is a plain redirect with noclobber overridden, not a redirect into a pipe.
cat >|/etc/dolerite/agent.conf <<EOF
helper=$HOME/.local/share/dolerite/bin/dolerite-agent
EOF
