# LinSpot v0.0.5

One-click Wi-Fi hotspot for Linux. This release makes the widgets feel alive while the hotspot is being created.

### New in this release
- **Live start progress in every widget** — creating the hotspot takes 40–60 s (channel survey, driver setup, DHCP server, NAT). The widgets no longer sit silent during that; they now show exactly what is happening, step by step, with an elapsed-seconds counter:
  - **DankMaterialShell** (tile, popout, buttons): streams the backend's actual steps — `1/3 disconnecting Wi-Fi 'AP_4109' · 4s`, `2/3 turning hotspot on · 21s`, `starting access point on channel 11 · 34s` … plus the same live text for stopping and disconnecting devices.
  - **KDE Plasma** widget: `Turning on ... 27s` / `Turning off ... 2s` with a live counter (title and tooltip).
  - **GNOME** extension: quick-settings subtitle counts up `Starting ... 18s`, cleared when done.
  - No more wondering whether the app crashed.

### Everything from v0.0.4
- **Fully passwordless**: polkit rule (`/usr/share/polkit-1/rules.d/50-linspot.rules`) + sudoers rule (`/etc/sudoers.d/50-linspot`, shipped as package content so upgrades keep it) + a `sudo -n` → `pkexec` → password-prompt fallback chain in the app and all widgets.
- **Screen-centred QR popup** in the DMS widget; dismiss with a click outside or `Esc`.
- **Kicked devices disappear instantly** from every device list (DHCP lease dropped and remembered until the device truly rejoins).
- **hostapd driver-race retry** (`nl80211: Could not configure driver mode` is now retried automatically).
- **Consistent `/usr` install**, elevation through the installed binary path.

### Upgrade
```bash
# Arch
sudo pacman -U linspot-0.0.5-1-x86_64.pkg.tar.zst
# Debian / Ubuntu
sudo apt install ./linspot_0.0.5-1_amd64.deb
# Fedora / RHEL
sudo dnf install ./linspot-0.0.5-1.x86_64.rpm
```
From v0.0.4 onward, upgrades are plain `pacman -U` — no flags, no conflicts.
