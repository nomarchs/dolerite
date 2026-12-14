# A language the install media preset (/etc/dolerite/language) becomes this
# user's desktop language; the system step generated its locale.
code=
[[ -r /etc/dolerite/language ]] && read -r code </etc/dolerite/language
if [[ -n $code ]]; then
  "$DOLERITE_PATH/bin/dolerite-language" seed "$code" || echo "Could not set the preset language $code" >&2
fi
