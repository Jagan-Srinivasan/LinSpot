# LinSpot v0.0.4

One-click Wi-Fi hotspot for Linux. Follow-up to v0.0.3 fixing the packaging of the passwordless rules.

### Fixed in this release
- **The sudoers passwordless rule now survives package upgrades.** pacman runs `post_upgrade` (not `post_install`) on upgrades, so the rule that v0.0.3 installed via a post-install script was silently lost on `pacman -U`. The rule is now shipped as a package file (`/etc/sudoers.d/50-linspot`) — installed and kept on every upgrade, removed on uninstall. Same for deb and rpm.
- Everything from v0.0.3 is otherwise unchanged: fully passwordless start/stop/disconnect (polkit rule + sudoers + sudo→pkexec→prompt try-chain), screen-centred QR popup with click-outside/Esc dismissal, instant kicked-device removal, hostapd driver-race retry.

### Upgrade
> **Upgrading from v0.0.3?** One-time extra flag needed, because v0.0.3 installed the
> sudoers rule outside the package and pacman won't claim an unowned file:
> ```bash
> sudo pacman -U --overwrite '/etc/sudoers.d/50-linspot' linspot-0.0.4-1-x86_64.pkg.tar.zst
> ```
> From v0.0.4 onward, upgrades are plain `sudo pacman -U <package>` — no flags, no conflicts.

### Fully passwordless — start, stop and disconnect
LinSpot now behaves like other desktop apps: no password, ever, for the logged-in user.
- **Polkit rule** (`/usr/share/polkit-1/rules.d/50-linspot.rules`) authorizes LinSpot's action for active local sessions of `wheel`/`sudo` users — the same trust mechanism NetworkManager and friends use.
- **Sudoers rule** (`/etc/sudoers.d/50-linspot`) covers `stop`, `off`, `on`, `start *` and `kick-root` for widgets that go through sudo.
- **Smart auth chain**: the app and widgets try `sudo -n` first, then `pkexec`, and only then show a password prompt — so they stay silent on any machine, no matter which rule is present. No more unreliable `sudo -l` probing.
- All rules are installed by `install.sh` and by the deb/rpm/Arch packages, validated at install time, and removed on uninstall.

### Widget fixes (DankMaterialShell, KDE Plasma, GNOME)
- **QR popup**: "Show QR" now opens a small floating window, **centred on the screen** instead of a panel-embedded QR that got clipped. Click outside or press `Esc` to dismiss it. The popup shows the QR plus SSID and password.
- **Kicked devices disappear instantly** from every connected-devices list: `linspot kick` drops the device's DHCP lease and remembers the kick in `/run/linspot/kicked`; `linspot status` returns the filtered list, which all three widgets now use.
- **Passwordless turn-off, turn-on and disconnect from every widget** — tile, bar popout and bar right-click all use the silent path.

### App & backend improvements
- **hostapd driver-race retry**: starting right after leaving managed mode sometimes fails with `nl80211: Could not configure driver mode` / `Match already configured`. LinSpot now recreates the AP interface and retries automatically (up to 3 attempts) instead of rolling back.
- **Elevate through the installed binary**: the GUI/CLI now always elevate `/usr/bin/linspot` (from `/etc/linspot/install.info`), not their own possibly-deleted running path — fixes prompts and failures when the binary was replaced or the app was started from a stale location.
- `install.sh` defaults to `PREFIX=/usr`, keeping the polkit policy, sudoers rule, desktop entry and widget detection consistent.
- Widget packages install their polkit rule and sudoers snippet via `postinstall`, and clean up on removal (`prerm`).

### QR sharing & device management (since v0.0.2)
- Pure-Rust QR encoder (no new runtime dependencies): *Share* tab in the app, `linspot qr --png file.png` from the terminal, QR in all desktop widgets.
- Disconnect devices from the Clients tab or `linspot kick <MAC>`.

### Upgrade
> **Upgrading from v0.0.3?** One-time extra flag needed, because v0.0.3 installed the
> sudoers rule outside the package and pacman won't claim an unowned file:
> ```bash
> sudo pacman -U --overwrite '/etc/sudoers.d/50-linspot' linspot-0.0.4-1-x86_64.pkg.tar.zst
> ```
> From v0.0.4 onward, upgrades are plain `sudo pacman -U <package>` — no flags, no conflicts.
```bash
# Arch
sudo pacman -U linspot-0.0.3-1-x86_64.pkg.tar.zst
# Debian / Ubuntu
sudo apt install ./linspot_0.0.3-1_amd64.deb
# Fedora / RHEL
sudo dnf install ./linspot-0.0.3-1.x86_64.rpm
```
Or install from source: `git clone https://github.com/Jagan-Srinivasan/LinSpot && cd LinSpot && sudo ./install.sh`

### Verify
After installing, `sudo -l` should list `NOPASSWD: ... /usr/bin/linspot stop, ...` and the widgets should never ask for a password again.
