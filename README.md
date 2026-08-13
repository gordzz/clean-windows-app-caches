# Clean Windows App Caches

A conservative Codex skill for previewing and deleting a small allowlist of rebuildable Windows application caches.

## What it cleans

- NVIDIA App downloaded update residue under `UpdateFramework\ota-artifacts`
- Apple Music `.jpeg` album artwork while preserving the music library and offline media
- PikPak player cache
- Windows Health Experience diagnostic cache files that are not locked by Windows
- Optional Edge and Outlook WebView rebuildable caches

The skill deliberately does not clean arbitrary temporary files, `WinSxS`, `System32`, the driver store, page/hibernation files, downloads, documents, or Apple Music media and databases.

## Install

Copy the `clean-windows-app-caches` folder into your personal Codex skills directory, then restart or refresh Codex so the skill is discovered.

## Run the script directly

Preview only:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\clean-windows-app-caches\scripts\clean-windows-app-caches.ps1
```

Execute the conservative default cleanup:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\clean-windows-app-caches\scripts\clean-windows-app-caches.ps1 -Execute
```

Also include Edge and Outlook WebView caches:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\clean-windows-app-caches\scripts\clean-windows-app-caches.ps1 -Execute -IncludeBrowserCaches
```

Run the preview first. Some targets need an elevated PowerShell session, and files held by protected Windows services are skipped.

## License

MIT
