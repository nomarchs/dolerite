# dolerite:heredoc-expands paths=none -- the positional argument is a scalar
sudo tee /etc/dolerite/example.conf <<EOF
argument=$1
command=$HOME/.local/share/dolerite/bin/example
EOF
