#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
KIND="${1:-all}"
VERSION="${VERSION:-$(sed -n 's/^version = "\([^"]*\)"/\1/p' Cargo.toml | head -n1)}"
export VERSION

mkdir -p pkg dist
sed 's|@BINDIR@|/usr/bin|g' data/org.linspot.policy > pkg/org.linspot.policy
sed 's|@BINDIR@|/usr/bin|g' data/linspot.desktop > pkg/linspot.desktop
printf 'BINDIR=/usr/bin\nPREFIX=/usr\n' > pkg/install.info
printf '[keyfile]\nunmanaged-devices=interface-name:hs0\n' > pkg/90-linspot-unmanaged.conf
cp data/50-linspot.rules pkg/50-linspot.rules
# fallback if the data file is ever missing:
[ -s pkg/50-linspot.rules ] || printf '%s\n' \
'// LinSpot: control your own hotspot without a password (active local sessions of admins).' \
'polkit.addRule(function(action, subject) {' \
'    if (action.id !== "org.linspot.run") {' \
'        return;' \
'    }' \
'    if (subject.local && subject.active &&' \
'        (subject.isInGroup("wheel") || subject.isInGroup("sudo"))) {' \
'        return polkit.Result.YES;' \
'    }' \
'});' > pkg/50-linspot.rules

# The sudoers rule ships as a package-owned file: pacman runs post_upgrade (not
# post_install) on upgrades, so a postinstall-written rule was silently lost on
# every package upgrade. As package content it is installed and kept on upgrades.
cat > pkg/50-linspot.sudoers <<'EOF'
# LinSpot - passwordless hotspot control for the desktop widgets
ALL ALL=(root) NOPASSWD: /usr/bin/linspot stop, /usr/bin/linspot off, /usr/bin/linspot on, /usr/bin/linspot start *, /usr/bin/linspot kick-root *
EOF

cargo build --release
command -v nfpm >/dev/null || { echo 'nfpm is not installed' >&2; exit 1; }

case "$KIND" in
  deb) nfpm package --config packaging/nfpm-deb.yaml --packager deb --target dist/ ;;
  rpm) nfpm package --config packaging/nfpm-rpm.yaml --packager rpm --target dist/ ;;
  arch) nfpm package --config packaging/nfpm-arch.yaml --packager archlinux --target dist/ ;;
  all)
    nfpm package --config packaging/nfpm-deb.yaml --packager deb --target dist/
    nfpm package --config packaging/nfpm-rpm.yaml --packager rpm --target dist/
    nfpm package --config packaging/nfpm-arch.yaml --packager archlinux --target dist/
    ;;
  *) echo "Usage: $0 deb|rpm|arch|all" >&2; exit 2 ;;
esac

echo "Packages created in $ROOT/dist"
