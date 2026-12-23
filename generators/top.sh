# --- top wrapper (forces non-interactive single snapshot) ---
if TOP_BIN=$(command -v top 2>/dev/null); then
  if [ "$(uname -s)" = "FreeBSD" ]; then
      # FreeBSD: -b (batch mode), -d 1 (1 display/iteration then exit)
    cat << EOF > "${ALLOWED_BIN}/top"
#!${BASH_BIN}
exec "${TOP_BIN}" -b -d 1 "\$@"
EOF
  else
    # Linux (procps-ng): -b (batch mode), -n 1 (1 iteration then exit)
    cat << EOF > "${ALLOWED_BIN}/top"
#!${BASH_BIN}
exec "${TOP_BIN}" -b -n 1 "\$@"
EOF
  fi
  chmod 755 "${ALLOWED_BIN}/top"
fi
