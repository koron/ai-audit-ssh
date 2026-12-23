# --- sudo wrapper (pass-through + lendo hint on failure) ---
if SUDO_BIN=$(command -v sudo 2>/dev/null); then
  cat << EOF > "${ALLOWED_BIN}/sudo"
#! ${BASH_BIN}
set -o pipefail

"${SUDO_BIN}" "\$@"
rc=\$?

if [ "\$rc" -ne 0 ]; then
  cat >&2 << 'INNER_EOF'
[lendo hint] Command failed or sudo permission may be missing.
If temporary sudo access is needed, ask the operator to run:
  sudo lendo ${AUDIT_USER} [-runas <user>] [-limit <count>] [-timeout <duration>] <fullpath-command>
INNER_EOF
fi

exit "\$rc"
EOF
  chmod 755 "${ALLOWED_BIN}/sudo"
fi
