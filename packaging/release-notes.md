# LinSpot v0.0.6

One-click Wi-Fi hotspot for Linux. This release is all about the KDE Plasma and GNOME desktop widgets.

### Fixed
- **KDE Plasma widget failed to load entirely** — it used `PlasmaComponents3.Item`, a type that does not exist, so the applet died with `main.qml:293:9: PlasmaComponents3.Item is not a type` and appeared dead. Now loads and renders.
- **KDE Plasma widget: turn on never triggered** — the toggle handler lost its `act` variable during a refactor, so clicking turn-on set a spinner state but never ran any command ("Turning on ... 119s" forever). Turn on/off now actually runs and is passwordless.
- **GNOME extension rejected by GNOME Shell 51** — the extension declared compatibility only up to Shell 50, so GNOME silently marked it OUT OF DATE and never loaded it. Now declares 45–51.
- **KDE Plasma widget: redundant, confusing controls** — the tiny header switch (which competed with the Turn on/off button) is gone; one clear control remains. The off-state text now shows the SSID that will actually be started (read from your saved settings) instead of generic instructions.
- **KDE Plasma widget: result routing** — the saved-settings readout could have been misrouted as a QR render result.

### New
- **Live start progress in every widget** (added since v0.0.5): the hotspot takes 40–60 s to create; the widgets now show what is happening instead of looking frozen — DMS streams the backend's actual steps (`2/3 turning hotspot on · 21s`), Plasma shows `Turning on ... 27s` with an animated progress bar, GNOME counts up `Starting ... 18s`.
- **KDE Plasma popup redesigned**: prominent Turn on / Turn off button, animated busy progress bar, "Connected devices (N)" header, live tooltip.

### Carried from earlier releases
- **Fully passwordless** start / stop / device disconnect (polkit rule + sudoers rule shipped as package content + a `sudo -n` → `pkexec` → prompt fallback chain).
- **Screen-centred QR popup** in the DMS widget (click outside or `Esc` to dismiss).
- **Kicked devices vanish instantly** from every connected-devices list.
- **hostapd driver-race retry** for `nl80211: Could not configure driver mode`.
- Consistent `/usr` install; elevation always through the installed binary.

### Upgrade
```bash
# Arch
sudo pacman -U linspot-0.0.6-1-x86_64.pkg.tar.zst
# Debian / Ubuntu
sudo apt install ./linspot_0.0.6-1_amd64.deb
# Fedora / RHEL
sudo dnf install ./linspot-0.0.6-1.x86_64.rpm
```
Plain `pacman -U`, no flags needed (since v0.0.4).
