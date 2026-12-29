# BlooClean Manager

**An experimental macOS cleaner built entirely with the [Blood](https://github.com/anomalyco/blood) programming language.**

BlooClean Manager is a desktop app in the spirit of
[PureMac](https://github.com/momenbasel/PureMac): Smart Scan, protection
audit, performance monitoring, app uninstaller, updates, leftovers, space
exploration, duplicate finding, and cleanup — rebuilt as a native Blood
`ui` window on the GPU. No Electron, no web view, no telemetry.

![BlooClean Overview page](assets/preview.png)

> **Status: experimental.** BlooClean is a prototype. The whole interface
> and state machine are real Blood code, but the file/app data is sample
> data and removals are simulated — nothing on your disk is deleted.
> Blood itself is early pre-alpha (0.0.x), so APIs may change between
> releases. Not affiliated with PureMac or the Blood project.

## What it does

- **Overview** — Smart Scan hero with a ticking scan (and Stop), expandable
  scan scope, segmented storage bar (Used / Purgeable / Free), Tools grid.
- **Protection** — configuration audit of built-in safeguards (Gatekeeper,
  FileVault, Firewall, SIP, XProtect), app permission chips, and browser
  privacy guides.
- **Performance** — System Monitor chart (CPU/Memory), collapsible Apps and
  processes and Startup items, and Local snapshots.
- **Apple Features** — PureMac's feature list (Siri, Apple Intelligence,
  Image Playground & Genmoji, Writing Assistance, ChatGPT extensions,
  Notification summaries) with Features/Storage tabs, search, and
  expandable guidance.
- **Uninstaller** — pick apps to remove together with their files;
  sidebar badge tracks what remains.
- **App Updates** — per-app updates and Update All, framed the PureMac way
  (Homebrew casks, App Store for the rest).
- **Leftovers** — master-detail view of remnant caches, preferences,
  support files, and logs per app.
- **Space Explorer** — folder size bars with search, *Changes only*, and a
  working Reveal in Finder.
- **Duplicate Finder** — duplicate groups with a designated keeper copy.
- **Similar Photos** — review likely matches side by side. Like PureMac,
  it never removes photos.
- **Cleanup / Developer Cleanup** — category checklists whose selections
  reclaim space into one shared storage total.
- **Settings** — System/Light/Dark appearance, accent color, computer
  name, notifications, sounds, volume, and reduced motion. Cmd-K opens the
  Find a Tool dialog; Cmd-[ goes back.

## Build & run

Needs macOS 15+ on Apple Silicon and Xcode Command Line Tools 16.3+.

Install Blood, then build and run:

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
export PATH="$HOME/.blood/bin:$PATH"

git clone https://github.com/reven-erlangga/bloclean.git
cd bloclean
blood test     # 13 logic tests for the pure state reducer
blood check
blood lint
blood build -o build/BlooClean
./build/BlooClean
# or simply:
blood run
```

Quit with the red traffic-light button or Cmd-Q.

## Layout

- `main.blood` — the whole app: the `State`/`Msg` model, a pure `apply`
  reducer (unit-tested), ticking scans via `Cmds.after`, the `draw`/`on`
  window loop, and `ui.desktop` integration (open panel data, Finder
  reveal, external links).
- `package.blood`, `package.lock` — deps: `ui`, `ui.desktop`, `ui.tokens`.
- `assets/preview.png` — headless render of the Overview page.

## Roadmap

- Grow the sample data into real read-only system data (installed apps,
  folder sizes, snapshot dates).
- Enumerate real `/Applications` and folder sizes (read-only first).
- Trash-based removal when Blood's desktop APIs grow support for it.
- Signed, notarized releases.

## Acknowledgements

UI flows and honest-cleaner principles are inspired by
[PureMac](https://github.com/momenbasel/PureMac) (MIT). BlooClean is an
independent experimental rewrite in
[Blood](https://github.com/anomalyco/blood) (MIT), whose `ui` package
draws the native GPU windows this app runs on.

## License

MIT — see [LICENSE](LICENSE). Copyright (c) 2026 Reven Ferlian Erlangga.
