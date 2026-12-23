# --- find wrapper ---
if FIND_BIN=$(command -v find 2>/dev/null); then
  cat << EOF > "${ALLOWED_BIN}/find"
#!${BASH_BIN}
for arg in "\$@"; do
  case "\$arg" in
    -ex*|-ok*|-del*|-fprint*|-fls*|--ex*|--ok*|--del*|--fprint*|--fls*)
      echo "Error: Option '\$arg' is not allowed." >&2
      exit 1
      ;;
  esac
done
exec "${FIND_BIN}" "\$@"
EOF
  chmod 755 "${ALLOWED_BIN}/find"
fi
