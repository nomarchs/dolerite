if true; then
  cat <<-EOF | sudo tee /etc/dolerite/indented.conf >/dev/null
	helper=$HOME/.local/share/dolerite/bin/dolerite-agent
	EOF
fi
