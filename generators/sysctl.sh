# --- sysctl wrapper (read-only: -a, -n, -N, variable names without '=') ---
if SYSCTL_BIN=$(command -v sysctl 2>/dev/null); then
  cat << EOF > "${ALLOWED_BIN}/sysctl"
#!${BASH_BIN}
set -euo pipefail

sysctl_args=()

for arg in "\$@"; do
    case "\$arg" in
        -a|-n|-N)
            sysctl_args+=("\$arg")
            ;;
        -*)
            echo "Error: Option '\$arg' is not allowed (read-only audit mode)." >&2
            exit 1
            ;;
        *=*)
            echo "Error: Assignment '\$arg' is not allowed (read-only audit mode)." >&2
            exit 1
            ;;
        *)
            sysctl_args+=("\$arg")
            ;;
    esac
done

if [ "\${#sysctl_args[@]}" -eq 0 ]; then
    echo "Error: Specify -a, -n/-N with variable names, or variable names." >&2
    exit 1
fi

exec "${SYSCTL_BIN}" "\${sysctl_args[@]}"
EOF
  chmod 755 "${ALLOWED_BIN}/sysctl"
fi
