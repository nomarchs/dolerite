# The Marvell Wi-Fi firmware is for x86 Surfaces only; Snapdragon Surfaces use Qualcomm Wi-Fi.
if dolerite-hw-surface && dolerite-hw-x86; then
  dolerite-pkg-add linux-firmware-marvell
fi
