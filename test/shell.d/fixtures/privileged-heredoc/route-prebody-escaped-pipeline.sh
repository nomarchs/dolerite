#!/bin/bash

cat <<EOF | \
  sudo tee /etc/dolerite/review.conf
ExecStart=$HOME/.local/bin/payload
EOF
