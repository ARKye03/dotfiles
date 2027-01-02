# greetd with tuigreet

Text login screen. Starts fht-compositor by default and unlocks gnome-keyring at login.

```sh
./install.sh
```

Switch from SDDM, then reboot:

```sh
sudo systemctl disable sddm && sudo systemctl enable greetd
```

If login fails, press Ctrl+Alt+F2, log in and go back:

```sh
sudo pacman -S --needed sddm && sudo systemctl disable greetd && sudo systemctl enable sddm && sudo reboot
```

F3 picks the session, F12 opens the power menu. On the Touch Bar you may need to hold Fn.

- `tuigreet.toml`: user, layout and theme. `default_user` is set to `markye`, change it on another machine.
- `vtrgb`: Catppuccin Macchiato console colors.
- `clean-tty.conf`: hides boot messages behind the login screen and sets a HiDPI font.
