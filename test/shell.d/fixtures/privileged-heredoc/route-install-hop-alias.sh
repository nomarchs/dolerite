tmp=/tmp/dolerite-generated
copy=$tmp
cat >"$tmp" <<EOF
command=$HOME/.local/share/dolerite/bin/example
EOF
sudo install -m644 "$copy" /etc/dolerite/example.conf
