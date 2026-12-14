#!/bin/bash

cat <<EOF >/tmp/dolerite-review-unit
[Service]
ExecStart=$HOME/.local/bin/payload
EOF
sudo install -m 644 /tmp/dolerite-review-unit /etc/systemd/system/review.service
