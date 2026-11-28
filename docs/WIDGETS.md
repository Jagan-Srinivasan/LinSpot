# Widgets

| Desktop | Needs | Enable |
|---|---|---|
| KDE Plasma 6 | plasma-workspace, plasma5support | Edit Mode -> Add Widgets -> "LinSpot Hotspot" |
| GNOME 45-50 | gnome-shell, gnome-extensions, gsettings | re-login (Wayland), `gnome-extensions enable linspot@linspot.org`, Quick Settings tile |
| DankMaterialShell | dms + quickshell (`curl -fsSL https://install.danklinux.com \| sh`) | `dms restart`, Settings -> Plugins -> enable, add to bar / Control Center |

Widgets call `linspot status|on|off|gui|qr`. `on` uses the settings saved by the app (~/.config/linspot/config.json),
so save SSID + password once in the app. Admin rights come from polkit.
The whole app runs **passwordless** for active local sessions: a polkit rule
(`/usr/share/polkit-1/rules.d/50-linspot.rules`) authorizes LinSpot's action without a
prompt - the same mechanism other desktop apps use - and a sudoers rule
(`/etc/sudoers.d/50-linspot`) covers widgets running it through sudo. No password is asked
for starting, stopping or disconnecting devices.

The Wi-Fi QR opens as a small floating popup anchored under the "Show QR" button, so it is
never clipped by the control center or the popout panel.
Every widget can also show the **Wi-Fi connect QR** (Plasma: 'Show QR' button in the popup; GNOME:
'Show Wi-Fi QR' in the toggle menu; DMS: button in the popout and 'Show Wi-Fi QR' entry in the launcher
under `hs`) — it is generated with `linspot qr --png` and opens as an image, no admin rights needed.
Sources: `widgets/plasma`, `widgets/gnome`, `widgets/dms`; install logic: `src/widgets.rs`.
Known limits: Plasma 5 unsupported; untested on live Plasma/GNOME/DMS sessions - report errors from `journalctl`/`dms run`.
