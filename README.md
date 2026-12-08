# ai-audit-ssh

Lightweight read-only SSH account setup for AI agents to audit and inspect
servers - no extra agent daemons required.

## Concept

Running a dedicated monitoring/audit agent (such as `osquery`) on every target
host can be heavy or unnecessary when all you want is to let an AI agent
inspect server state safely. `ai-audit-ssh` takes a pragmatic, SSH-native
approach:

-   **No extra daemons on the target server:** Uses standard SSH, a restricted
    shell (`rbash`), a `root`-owned allowlist directory (`/home/ai-audit/bin`),
    and thin command wrappers.
-   **Read-only by construction:** Restricts `PATH` and locks key shell
    variables (`PATH`, `SYSTEMD_PAGER`, `PAGER`) as `readonly` in
    `.bash_profile` / `.bashrc`, while filtering write/destructive flags and
    subcommands in wrappers.
-   **SSH transport hardening:** Automatically prepends restricted options
    (`command="ai-shell.sh",no-port-forwarding,no-X11-forwarding,no-agent-forwarding`)
    when registering keys via `addkey-ai-audit`, and cleanly tears down both
    the user and `root`-owned home directory via `remove-ai-audit`.

## Scripts

### `setup-ai-audit`

1.  **Restricted shell setup:** Resolves `rbash` (creating a symlink at
    `/usr/local/bin/rbash` from `bash` if needed) and registers it in
    `/etc/shells`.
2.  **Dedicated account:** Creates the `ai-audit` user (`pw useradd -n ai-audit
    -d /home/ai-audit -s ... -w no` on FreeBSD, `useradd -M -d /home/ai-audit
    -s ...` on Linux) with home `/home/ai-audit`.
3.  **Root-owned command allowlist (`/home/ai-audit/bin`, `0755`):**

    Symlinks read-oriented inspection commands (`ls`, `stat`, `file`, `tree`,
    `du`, `df`, `cat`, `head`, `tail`, `wc`, `grep`, `zcat`, `zgrep`, `cut`,
    `sort`, `uniq`, `tr`, `diff`, `ps`, `free`, `uptime`, `lsof`, `vmstat`,
    `ss`, `netstat`, `ip`, `dig`, `nslookup`, `uname`, `id`, `whoami`, `last`,
    `dmesg`, `journalctl`).

    - Installs wrappers for commands that otherwise allow arbitrary execution,
      editing, or interactive loops:
    - `ai-shell.sh`: Sets `PATH`, `SYSTEMD_PAGER=""`, `PAGER="cat"` and
      executes `rbash -c "$SSH_ORIGINAL_COMMAND"` (or `rbash -l` for
      interactive login).
    - `find`: Blocks `-exec`, `-ok`, `-delete`, `-fprint`, `-fls` (and long
      equivalents).
    - `awk` / `gawk`: When `gawk` is present, installs a `--sandbox` wrapper
      for `awk` and symlinks `gawk` to it.
    - `sed`: Blocks `-i` / `--in-place` and passes `--posix` when supported.
    - `top`: Forces a single non-interactive batch snapshot (`-b -d 1` on
      FreeBSD, `-b -n 1` on Linux).
    - `systemctl`: Blocks `-H`/`--host`/`-M`/`--machine` and allows only
      read-only subcommands (`status`, `show`, `cat`, `list-units`,
      `list-unit-files`, `list-sockets`, `list-timers`, `list-dependencies`,
      `is-active`, `is-enabled`, `is-failed`, `get-default`, or default
      `list-units`) with `--no-pager`.

4.  **Environment & key preparation:** Writes `readonly` exports to
    `/home/ai-audit/.bash_profile` (`root`-owned, `0644`), symlinks `.bashrc`
    to `.bash_profile`, prepares `/home/ai-audit/.ssh/authorized_keys`, and
    creates `.hushlogin`.

### `addkey-ai-audit`

Registers a single SSH public key into `/home/ai-audit/.ssh/authorized_keys`
with forced command and forwarding restrictions:

-   Accepts either a **path to a public key file** or a **public key string**.
-   Strips `\r` and surrounding whitespace, verifies the input is a single
    non-empty line, and validates it with `ssh-keygen -l -f -`.
-   Checks for duplicates by matching the key type and base64 key body (`$1 $2`)
    against existing entries.
-   Appends the line prefixed with:

    ```text
    command="ai-shell.sh",no-port-forwarding,no-X11-forwarding,no-agent-forwarding
    ```

and restores `root` ownership (`0644`) on `authorized_keys`.

### `remove-ai-audit`

Cleans up the audit account and its directory:

-   Removes the `ai-audit` user (`pw userdel -n ai-audit` on FreeBSD, `userdel`
    on Linux) if present.
-   Removes `/home/ai-audit` via `rm -rf` (since `userdel` / `pw userdel` will
    not remove directories owned by `root`).

## Usage

Run as `root` on the target server (tested on FreeBSD; designed for FreeBSD and Linux):

```sh
# 1. Provision the ai-audit account and restricted command directory
./setup-ai-audit

# 2. Register an SSH public key (file path or key string)
./addkey-ai-audit ~/.ssh/id_ed25519.pub
# or:
./addkey-ai-audit "ssh-ed25519 AAAA... ai-agent@host"

# 3. Remove the account and /home/ai-audit when finished
./remove-ai-audit
```

## Security Notes & Limitations

*   **`rbash` is defense-in-depth, not a full VM/container boundary:**
    Restricted shells have historical edge cases depending on available
    binaries and environment details. Do not treat this as a substitute for
    strong isolation on multi-tenant or untrusted workloads.
*   **Readable files and permission exposure:** Any file or log readable by the
    `ai-audit` user on the OS can still be inspected via allowed commands (such
    as `cat`, `grep`, `journalctl`). While discovering unintentionally world-
    or group-readable secrets/configs can itself be part of a security audit,
    make sure sensitive files have appropriate permissions when that is
    undesirable.
*   **Outbound data flow & local LLMs:** On the SSH server side, `rbash`, the
    restricted `PATH` allowlist, and SSH forwarding restrictions
    (`no-port-forwarding`, `no-X11-forwarding`, `no-agent-forwarding`) prevent
    direct outbound exfiltration from the session. However, data read by the
    agent can still leave via the AI agent or model provider on the client side
    —for sensitive environments, pair this setup with a **local LLM** and block
    outbound network access on both the SSH session and the agent host.
*   **Audit logging:** Consider enabling `sshd` logging (`LogLevel VERBOSE`) if
    you want a record of commands invoked through `SSH_ORIGINAL_COMMAND`.

## License

See repository license file.
