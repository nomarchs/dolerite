DROP_IN=/etc/systemd/system/dolerite-agent.service.d/override.conf

cat <<EOF | sudo tee "$DROP_IN" >/dev/null
[Service]
ExecStart=$DOLERITE_PATH/bin/dolerite-agent
EOF
