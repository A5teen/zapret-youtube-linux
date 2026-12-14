# zapret-youtube-linux

Ready-to-use **zapret** preset for YouTube without a VPN on Linux.

Tested on **Fedora 45 x86_64**. Arch-based distributions (CachyOS, Manjaro) should work; the installer can use `pacman`. It is not a Windows project.

This is not a VPN: it does not encrypt traffic or hide your IP. Zapret bypasses DPI for the domains in its host lists.

## Why YouTube video may fail

A common cause is lines like

```text
0.0.0.0 rr3---sn-....googlevideo.com
```

in `/etc/hosts`. The site and thumbnails load, but video does not. Zapret does not fix DNS/hosts; it only modifies packet handling, so the installer removes these entries with a backup.

## Install

```bash
git clone https://github.com/A5teen/zapret-youtube-linux.git
cd zapret-youtube-linux
sudo ./install.sh
```

The installer is non-interactive. It installs dependencies, copies zapret to `/opt/zapret`, installs `zapret-ctl`, cleans blocking `/etc/hosts` entries, and starts the systemd service.

## CLI

```bash
zapret-ctl status
zapret-ctl start | stop | restart
zapret-ctl logs [-f] [-n 100]
zapret-ctl test
zapret-ctl doctor
sudo zapret-ctl doctor --fix
zapret-ctl config
zapret-ctl config --dry-run
zapret-ctl profile list
zapret-ctl profile current
sudo zapret-ctl profile use upstream
sudo zapret-ctl tune
```

`zapret-ctl config` is an interactive menu for IPv6, autostart, DNS-over-TLS, domains, `/etc/hosts` cleanup, YouTube test, settings, strategy profiles and strategy tuning via blockcheck. `--dry-run` can be run without root and changes nothing.

Profiles live in `/opt/zapret/profiles`; the active one is the symlink `/opt/zapret/strategy.conf`. Available profiles: `current`, `upstream`, `fake-ttl3`. Run `sudo zapret-ctl tune` to run blockcheck in quick mode, pick a working strategy and save it as a new profile. Quick mode can still take tens of minutes; `--full` runs the exhaustive standard scan, which can take hours. Ctrl-C stops the scan and parses what was already found; `--from-log` can also parse interrupted logs. The service is restarted after the scan.

## Requirements

- Linux x86_64 with systemd;
- glibc 2.38 or newer;
- root (`sudo`);
- `nftables`, `libnetfilter_queue`, `libnfnetlink`, `libmnl`, `curl`.

`setup-dns.sh` is optional and requires an active `systemd-resolved`.

## Uninstall

```bash
sudo ./uninstall.sh
```

The uninstaller removes the service, `/opt/zapret`, `zapret-ctl` and nftables rules. `/etc/hosts` backups remain. It does not restore `0.0.0.0` YouTube entries or revert DNS settings.

## License and credits

This project vendors [zapret](https://github.com/bol-van/zapret) by **bol-van** under the MIT License. The upstream project marks zapret 1 as EOL and points to [zapret2](https://github.com/bol-van/zapret2). This repository is an independent preset, not an official upstream project.

See [README.md](README.md) and [docs/FAQ.md](docs/FAQ.md) for Russian documentation.
