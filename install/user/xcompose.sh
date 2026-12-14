# Set default XCompose that is triggered with Shift + CapsLock
tee ~/.XCompose >/dev/null <<EOF
# Run dolerite-restart-xcompose to apply changes

# Include fast emoji access
include "/usr/share/dolerite/default/xcompose"

# Identification
<Multi_key> <space> <n> : "$DOLERITE_USER_NAME"
<Multi_key> <space> <e> : "$DOLERITE_USER_EMAIL"
EOF
