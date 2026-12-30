# MacBookPro14,2 suspend fixes

Makes S3 suspend work on the 2017 13" Touch Bar MacBook Pro (T1) with `linux-lts` 6.18.

```sh
./install.sh
```

| File | Fixes |
| --- | --- |
| `99-apple-nvme-d3cold.rules` | Keeps the SSD out of D3cold, which it may not wake from |
| `t1-mac-sleep` | ~100 s black screen and dead USB-C (Thunderbolt), dark Touch Bar |
| `apple-ib-drv/` | Touch Bar lit after resume, but its keys do nothing |
| `brcmfmac-t1/` | 5 GHz Wi-Fi failing after resume |

- The Touch Bar driver ([t1-touchbar](https://github.com/AJ-dev-i60/t1-touchbar)) is not included. Install it first, `install.sh` patches it.
- `brcmfmac-t1` only builds for 6.18.x. Newer kernels fall back to the stock driver, so 5 GHz breaks after sleep until the patch is moved to the new source.
- Unplug USB-C devices before sleeping. A sleep of a few seconds can leave USB-C at USB 2.0 speed until the next longer one.

Logs: `journalctl -b -t t1-mac-sleep` and `journalctl -b -k -g 'FEM control'`

Sources: [omarchy#11570](https://github.com/omacom/omarchy/pull/11570), [omarchy-pkgs#5619](https://github.com/omacom/omarchy-pkgs/pull/5619), [t1-touchbar#4](https://github.com/AJ-dev-i60/t1-touchbar/issues/4)
