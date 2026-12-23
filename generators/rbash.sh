# --- rbash wrapper ---
cat << EOF > "${ALLOWED_BIN}/ai-shell.sh"
#!/bin/sh

export PATH="${ALLOWED_BIN}"
export SYSTEMD_PAGER=""
export PAGER="cat"

if [ -n "\$SSH_ORIGINAL_COMMAND" ]; then
    exec "${RBASH_PATH}" -c "\$SSH_ORIGINAL_COMMAND"
else
    exec "${RBASH_PATH}" -l
fi
EOF
chmod 755 "${ALLOWED_BIN}/ai-shell.sh"
