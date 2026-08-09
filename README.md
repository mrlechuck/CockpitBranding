<p align="center">
  <img src="branding/icon.svg" width="88" alt="CockpitBranding">
</p>

<h1 align="center">CockpitBranding</h1>

<p align="center">
  Custom look &amp; feel for <a href="https://cockpit-project.org/">Cockpit</a> — colors, logo and login page.
</p>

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

## What it styles

Cockpit's `branding.css` is loaded by the **login page** and the **shell** (the
frame around the app: top bar, hostname, navigation) — so this theme covers:

- **Login page** — gradient background, glass card, circular avatar logo
  (`branding/logo.png`), accent color, rounded inputs and button.
- **Shell chrome** — accent underline on the top bar, brand/hostname color,
  active/hover navigation highlight.

**Internal pages** (System, Storage, Logs, plugins…) each run in a separate
iframe that branding does **not** reach. For a dark/modern look there, use
Cockpit's built-in **Appearance → Dark** theme (user menu, top-right). That is
the supported path; overriding those pages via CSS is fragile across updates.

## Customizing

Edit `branding/branding.css` — the brand colors are the two `--brand-*` variables
at the top. Replace `branding/logo.png` with your own avatar (square works best;
it is cropped to a circle). The design reference lives in
[`preview/index.html`](preview/index.html).
