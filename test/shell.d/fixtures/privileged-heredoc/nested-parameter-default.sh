#!/bin/bash

# dolerite:heredoc-expands paths=none -- review regression fixture
sudo tee /etc/dolerite/review.conf >/dev/null <<EOF
ExecStart=${target:-$HOME/.local/bin/payload}
EOF
