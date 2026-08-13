---
name: clean-windows-app-caches
description: Safely inspect and clean rebuildable Windows application caches with a strict allowlist and dry-run-first workflow. Use when the user asks to free C drive space, remove NVIDIA update leftovers, clear Apple Music album artwork without deleting downloaded music or its library, remove PikPak player cache, clean Edge or Outlook WebView caches, or repeat the same local cache cleanup manually or on a schedule.
---

# Clean Windows App Caches

Use the bundled `scripts/clean-windows-app-caches.ps1` for deterministic cleanup.

## Workflow

1. Run the script without `-Execute` to preview targets and sizes.
2. Show the user the preview. Explain that Apple Music databases and offline media are preserved.
3. Obtain explicit approval immediately before deletion unless the user's current message already clearly requests deletion.
4. Run again with `-Execute` using elevated permission when required.
5. Report measured bytes removed and any locked targets. Never weaken permissions or take ownership to delete a locked cache.

## Commands

Preview:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/clean-windows-app-caches.ps1
```

Clean the conservative default set:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/clean-windows-app-caches.ps1 -Execute
```

Also clean Edge and Outlook WebView caches:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/clean-windows-app-caches.ps1 -Execute -IncludeBrowserCaches
```

## Guardrails

- Delete only the exact allowlisted targets encoded in the script.
- In Apple Music, delete only `.jpeg` artwork. Preserve `.musicdb`, `.sqlite`, `.itdb`, `.frag`, `.initfrag`, `.descriptor`, `.m3u8`, media packages, playlists, settings, and all other files.
- Treat NVIDIA `UpdateFramework\ota-artifacts` as downloaded update residue, not the installed driver.
- Treat PikPak `Profiles\player-cache` as transient playback cache.
- For Windows `Whesvc`, delete only files that Windows permits. If the protected service holds files open, skip and report them.
- Browser caches are optional because running apps may recreate them immediately and may hold files open.
- Stop Apple Music or PikPak only when execution needs their caches released. Do not stop unrelated processes.
- Do not clean `WinSxS`, `System32`, `SoftwareDistribution`, driver store, pagefile, hibernation file, user documents, downloads, recycle bin, or arbitrary Temp content through this skill.
- Do not interpret modified file size as growth unless a historical size baseline exists.

## Scheduling

Use this skill to define the safe cleanup behavior. Use a Codex automation only to schedule a recurring preview or cleanup request. Prefer a recurring preview/report unless the user explicitly authorizes unattended deletion. Local automations require the computer to be awake and Codex running, and elevated cleanup may still require approval.
