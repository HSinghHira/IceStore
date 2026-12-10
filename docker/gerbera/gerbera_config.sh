# IceStore hook: upstream's docker-entrypoint.sh sources this right after it
# makes /var/run/gerbera/config.xml on the first start. It turns the web
# page's sign-in on with GERBERA_UI_USER / GERBERA_UI_PASSWORD (set by
# icestore-init).
CFG=/var/run/gerbera/config.xml
sudo sed -i \
  -e 's#<accounts enabled="no"#<accounts enabled="yes"#' \
  -e "s#<account user=\"gerbera\" password=\"gerbera\" */>#<account user=\"${GERBERA_UI_USER}\" password=\"${GERBERA_UI_PASSWORD}\"/>#" \
  "$CFG"
if sudo grep -q "<accounts enabled=\"yes\"" "$CFG" && sudo grep -q "user=\"${GERBERA_UI_USER}\" password=\"${GERBERA_UI_PASSWORD}\"" "$CFG"; then
  echo "[icestore] web sign-in on for ${GERBERA_UI_USER}"
else
  echo "[icestore] WARNING: could not turn the web sign-in on; edit <accounts> in config.xml"
fi
