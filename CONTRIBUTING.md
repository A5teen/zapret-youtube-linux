# Contributing

Issues and pull requests are welcome.

## Development

Requirements: Bash, `shellcheck`, `git`.

Run local checks:

```bash
bash -n install.sh uninstall.sh setup-dns.sh diagnose.sh zapret-ctl
shellcheck install.sh uninstall.sh setup-dns.sh diagnose.sh zapret-ctl
./zapret-ctl help >/dev/null
./zapret-ctl version
```

Please do not commit:

- passwords, tokens, SSH keys or other secrets;
- personal `/etc/hosts` or DNS configuration;
- backup files (`*.bak*`).

For a strategy profile, add a file under `files/zapret/profiles/` and update `files/zapret/profiles/README.md`.

## Testing

Test install and uninstall on a systemd-based Linux distribution. If possible, include:

- distribution and version;
- provider/region;
- `zapret-ctl doctor` output;
- which profile was active.
