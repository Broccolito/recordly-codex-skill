# Recordly Codex Skill

A reusable Codex skill for recording polished macOS app-window demos with
[Recordly](https://recordly.dev/) through Computer Use.

It covers:

- verified download and installation from the official Recordly GitHub release;
- macOS Screen Recording and Accessibility setup;
- selecting a single app window instead of the entire display;
- physical coordinate clicks so Recordly captures real cursor telemetry;
- enlarged and smoothed cursor rendering;
- click-triggered auto-zoom timing and review;
- `.recordly` project saves and MP4 or GIF exports;
- safe cleanup for disposable tests.

Recordly does not currently expose a verified native MCP, public automation API,
or agent CLI. This skill drives its GUI and is explicit about that limitation.

## Install

Copy the skill folder into the global Codex skills directory:

```bash
mkdir -p "${CODEX_HOME:-$HOME/.codex}/skills"
cp -R recordly-app-demo "${CODEX_HOME:-$HOME/.codex}/skills/"
```

Then invoke it in Codex:

```text
Use $recordly-app-demo to record a polished walkthrough of my app window.
```

## Important security check

The bundled installer verifies the release checksum and strict macOS code
signature. It refuses to overwrite an existing app or install a signature-invalid
bundle by default.

On July 29, 2026, the official Recordly macOS arm64 v1.3.3 asset matched its
published checksum but failed strict code-signature validation. Re-check the
current release; do not silently bypass this failure.

## Licensing

This Codex skill is MIT licensed. Recordly itself is a separate project licensed
under AGPL-3.0; no Recordly binary or source code is included here.
