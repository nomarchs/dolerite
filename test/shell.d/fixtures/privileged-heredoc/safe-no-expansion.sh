cat <<EOF | sudo tee /etc/udev/rules.d/99-dolerite.rules >/dev/null
SUBSYSTEM=="power_supply", ATTR{type}=="Mains", RUN+="/usr/bin/dolerite-powerprofiles-set"
EOF
