# --- awk wrapper (forces --sandbox) ---
if GAWK_BIN=$(command -v gawk 2>/dev/null); then
  cat << EOF > "${ALLOWED_BIN}/awk"
#!${BASH_BIN}
exec "${GAWK_BIN}" --sandbox "\$@"
EOF
  chmod 755 "${ALLOWED_BIN}/awk"
  ln -sf "${ALLOWED_BIN}/awk" "${ALLOWED_BIN}/gawk"
fi
