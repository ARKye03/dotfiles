#!/bin/bash
# Installs the suspend fixes for the MacBookPro14,2. Safe to re-run.
set -euo pipefail

here=$(dirname "$(readlink -f "$0")")
name=brcmfmac-t1
ver=6.18.71
sha256=d11c81147c62c5e79497a5b21c53e157cc76ffca768b677f52d8433664896536

model=$(</sys/class/dmi/id/product_name)
if [[ $model != MacBookPro14,2 ]]; then
  echo "These fixes are for the MacBookPro14,2, this is a $model." >&2
  exit 1
fi

sudo pacman -S --needed acpi_call-dkms linux-lts-headers

sudo install -Dm644 "$here/99-apple-nvme-d3cold.rules" -t /etc/udev/rules.d/
sudo udevadm control --reload
sudo udevadm trigger --settle --action=add /sys/bus/pci/devices/0000:01:00.0
sudo install -Dm755 "$here/t1-mac-sleep" -t /usr/lib/systemd/system-sleep/

tb_src=/usr/src/apple-ib-drv-0.1
tb_patch=$here/apple-ib-drv/touchbar-keys-after-resume.patch
if [[ ! -d $tb_src ]]; then
  echo "Touch Bar driver not found in $tb_src, install it and re-run this." >&2
elif patch -d "$tb_src" -p1 -R --dry-run -sf <"$tb_patch" >/dev/null; then
  echo "Touch Bar driver is already patched, skipping."
else
  sudo patch -d "$tb_src" -p1 <"$tb_patch"
  sudo dkms build --force apple-ib-drv/0.1
  sudo dkms install --force apple-ib-drv/0.1
  # The initramfs may carry a copy of the old driver.
  sudo mkinitcpio -P
  echo "Reboot to load the patched Touch Bar driver. Do not modprobe -r it, that can hang."
fi

if [[ -n $(dkms status "$name/$ver") ]]; then
  echo "$name/$ver is already in DKMS, skipping."
  exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
tarball=$tmp/linux-$ver.tar.xz
curl -fL -o "$tarball" "https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-$ver.tar.xz"
echo "$sha256  $tarball" | sha256sum -c -

mkdir "$tmp/src"
tar xf "$tarball" -C "$tmp/src" --strip-components=6 \
  "linux-$ver/drivers/net/wireless/broadcom/brcm80211/brcmfmac" \
  "linux-$ver/drivers/net/wireless/broadcom/brcm80211/include"
patch -d "$tmp/src" -p1 <"$here/$name/femctrl.patch"
cp "$here/$name/dkms.conf" "$tmp/src/"

sudo rm -rf "/usr/src/$name-$ver"
sudo cp -r --no-preserve=ownership "$tmp/src" "/usr/src/$name-$ver"
sudo dkms install "$name/$ver"
echo "Done. Reboot to load the patched Wi-Fi driver."
