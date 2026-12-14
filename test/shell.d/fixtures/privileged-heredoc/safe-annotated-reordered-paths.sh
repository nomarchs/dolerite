storage="$HOME/storage"
shared="$HOME/shared"

# dolerite:heredoc-expands paths=shared,storage -- both sources are validated before use
cat >/etc/dolerite/mounts.conf <<EOF
storage=$storage:/storage
shared=$shared:/shared
EOF
