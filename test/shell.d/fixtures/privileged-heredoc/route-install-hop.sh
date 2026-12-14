tmp=$(mktemp)

cat >"$tmp" <<EOF
#!/bin/bash
exec "$HOME/.local/share/dolerite/bin/dolerite-agent" "$@"
EOF

sudo install -m 0755 "$tmp" /usr/local/bin/dolerite-agent-shim
