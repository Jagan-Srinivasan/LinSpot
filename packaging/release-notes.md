# LinSpot ${TAG}

Packaging-only release: no changes to the app itself. It cleans up the install warning on Arch-based systems and makes package file permissions reproducible.

### Fixed
- **Arch / CachyOS / Manjaro: `directory permissions differ on /etc/sudoers.d/` warning** — the package declared `/etc/sudoers.d` as 755 while Arch ships it as 750 on purpose. The package now declares 750 for `/etc/sudoers.d`, so `pacman -U` installs without the warning. System directory permissions are never loosened.
- **Polkit rule file mode is now explicit (0644) in the .deb, .rpm and Arch packages** — it previously inherited whatever mode the build machine's source file had, so a restrictive umask at build time could have shipped a rule file polkit cannot read.

### Unchanged
- Passwordless start / stop / device disconnect (polkit rule + sudoers rule shipped as package content).
- KDE Plasma, GNOME and DMS desktop widgets behave exactly as in v0.0.6.

### Upgrade
```bash
# Arch
sudo pacman -U linspot-0.0.7-1-x86_64.pkg.tar.zst
# Debian / Ubuntu
sudo apt install ./linspot_0.0.7-1_amd64.deb
# Fedora / RHEL
sudo dnf install ./linspot-0.0.7-1.x86_64.rpm
```
