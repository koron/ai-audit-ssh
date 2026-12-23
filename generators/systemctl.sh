# --- systemctl wrapper (allow read-only subcommands only) ---
if SYSTEMCTL_BIN=$(command -v systemctl 2>/dev/null); then
  cat << EOF > "${ALLOWED_BIN}/systemctl"
#!${BASH_BIN}

# Extract the first non-option argument as the subcommand
subcmd=""
for arg in "\$@"; do
  case "\$arg" in
    -H|--host|-M|--machine)
      echo "Error: Remote/container connection option '\$arg' is not allowed." >&2
      exit 1
      ;;
    -*)
      # Skip flags like --no-pager, --type=service, -a, etc.
      ;;
    *)
      subcmd="\$arg"
      break
      ;;
  esac
done

case "\$subcmd" in
  status|show|cat|list-units|list-unit-files|list-sockets|list-timers|list-dependencies|is-active|is-enabled|is-failed|get-default)
    exec "${SYSTEMCTL_BIN}" --no-pager "\$@"
    ;;
  "")
    # Default action of systemctl with no subcommand is list-units
    exec "${SYSTEMCTL_BIN}" --no-pager list-units "\$@"
    ;;
  *)
    echo "Error: Subcommand '\$subcmd' is not allowed (read-only audit mode)." >&2
    exit 1
    ;;
esac
EOF
  chmod 755 "${ALLOWED_BIN}/systemctl"
fi
