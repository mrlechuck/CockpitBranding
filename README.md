# CockpitBranding

Custom look and feel for my [Cockpit](https://cockpit-project.org/) — colors,
logo and login page.

Cockpit loads branding from `/usr/share/cockpit/branding/<os>/`, where `<os>` is
the `ID` in `/etc/os-release` (with a `default` fallback). The `install.sh` script
copies everything in [`branding/`](branding/) into that directory, so
`branding.css` is applied on every page, login included.

## Contents

| Path | Purpose |
|---|---|
| `branding/branding.css` | Style overrides (loaded on all pages) |
| `branding/*` | Any extra assets you reference, e.g. `logo.png`, `background.jpg` |

## Install

Copy this folder to the server and run:

```bash
sudo ./install.sh
```

Then hard-refresh Cockpit in the browser (**Ctrl+Shift+R**). Any existing
`branding.css` is backed up to `branding.css.orig` and restored on uninstall.

## Uninstall

```bash
sudo ./uninstall.sh
```

## Customizing

Edit `branding/branding.css`. The file ships with commented starting points for
the login background, the login logo (`#badge`), the accent color (PatternFly
custom properties) and the top-left shell brand. Drop image assets next to the
CSS and reference them by relative name.
