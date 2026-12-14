tmp=/tmp/dolerite-generated
cat >"$tmp" <<EOF
command=$HOME/.local/share/dolerite/bin/example
EOF
sudo install -m644 "${tmp}" /etc/dolerite/example.conf
