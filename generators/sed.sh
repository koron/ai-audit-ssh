# --- sed wrapper (blocks -i and GNU extension commands) ---
if SED_BIN=$(command -v sed 2>/dev/null); then
  SED_EXTRA_ARGS=""
  if "$SED_BIN" --version &>/dev/null; then
    SED_EXTRA_ARGS="--posix"
  fi
  cat << EOF > "${ALLOWED_BIN}/sed"
#!${BASH_BIN}
for arg in "\$@"; do
  case "\$arg" in
    -i*|--in-place*)
      echo "Error: In-place edit is not allowed." >&2
      exit 1
      ;;
  esac
done
exec "${SED_BIN}" ${SED_EXTRA_ARGS} "\$@"
EOF
  chmod 755 "${ALLOWED_BIN}/sed"
fi
