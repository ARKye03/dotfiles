#!/bin/bash
# Installs the greetd config. Does not change which display manager is enabled.
set -euo pipefail

here=$(dirname "$(readlink -f "$0")")

sudo pacman -S --needed greetd greetd-tuigreet
sudo install -b -m644 "$here/config.toml" /etc/greetd/config.toml
sudo install -m644 "$here/tuigreet.toml" "$here/vtrgb" -t /etc/greetd/
sudo install -b -m644 "$here/pam" /etc/pam.d/greetd
sudo install -m644 "$here/greeter-pam" /etc/pam.d/greetd-greeter
sudo install -Dm644 "$here/clean-tty.conf" -t /etc/systemd/system/greetd.service.d/
sudo systemctl daemon-reload
echo "Done. See README.md to switch from SDDM."
