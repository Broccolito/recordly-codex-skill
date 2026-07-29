---
name: recordly-app-demo
description: Install, verify, operate, and clean up Recordly on macOS to create polished app-window demos with Codex Computer Use, enlarged and smoothed cursor rendering, click-driven auto-zooms, project saves, and MP4 or GIF exports. Use when Codex must record a desktop app rather than a raw full-screen capture, test whether Recordly can be driven by an agent, create a Screen Studio-style walkthrough, or manage a Recordly recording without a native MCP or CLI.
---

# Recordly App Demo

Use Recordly through Computer Use to record a single application window and turn physical pointer movement and clicks into polished cursor motion and zooms. Treat Recordly as a GUI-only tool: it currently has no verified native MCP, public automation API, or agent CLI.

## Choose the outcome first

Clarify or infer the requested outcome:

- **Live automation test:** record a short disposable clip, inspect the editor, then discard it unless the user asks to keep it.
- **Editable project:** save a `.recordly` project.
- **Final video:** export MP4 by default, or GIF when explicitly requested.
- **Both:** save the project before exporting.

Do not save or export a test merely because Recordly opened the editor. Ask or infer from the user's explicit request.

## 1. Prepare a safe target

1. Open the target app on a non-sensitive, stable view.
2. Prefer a dedicated app window over a display capture.
3. Hide notifications and unrelated windows when practical.
4. Keep microphone and webcam disabled unless the user explicitly wants them.
5. Plan a short path of meaningful interactions before recording.

Never expose credentials, patient data, private messages, or unrelated desktop content in a recording.

## 2. Install and verify Recordly

On macOS, prefer the bundled installer:

```bash
bash scripts/install_recordly_macos.sh --dry-run
bash scripts/install_recordly_macos.sh
```

The script downloads the latest architecture-matched DMG from the official `webadderallorg/Recordly` GitHub releases, verifies its published SHA-256, mounts it read-only, checks the app signature, and installs it to `/Applications`.

Security rules:

- Use only `https://recordly.dev/` and `https://github.com/webadderallorg/Recordly`.
- Do not remove quarantine, bypass Gatekeeper, or accept a broken signature silently.
- If `codesign --verify --deep --strict` fails, stop and report it. Prefer a newer fixed release or build from audited source.
- Use `--allow-invalid-signature` only after the user explicitly accepts that exact risk.
- Do not overwrite an existing installation automatically.

See [references/computer-use-workflow.md](references/computer-use-workflow.md) for manual verification commands and the observed packaging caveat.

## 3. Grant only required permissions

Recordly may need:

- **Screen & System Audio Recording:** required to capture the window.
- **Accessibility:** required for global cursor tracking.

Restart Recordly after granting a permission. Do not enable microphone or camera access unless the recording needs them.

Changing macOS privacy permissions is security-sensitive. Follow the active Computer Use confirmation policy.

## 4. Drive Recordly with Computer Use

Read and follow the available `computer-use` skill before controlling macOS apps. Use its `node_repl` plus `sky` interface.

Use these stable identifiers when available:

- Recordly app: `/Applications/Recordly.app`
- Recordly bundle ID: `dev.recordly.app`
- Target app: prefer its full `.app` path when duplicate bundle IDs exist

Workflow:

1. Inspect Recordly with `get_app_state`.
2. Open the source chooser.
3. Select the target under **WINDOWS**, not the primary screen.
4. Confirm the source button now names the target app.
5. Leave microphone and webcam off unless requested.
6. Click **Record** and wait for the countdown.
7. Focus the target app.
8. Perform the planned walkthrough with coordinate-based pointer actions.
9. Return to Recordly and click **Stop**.
10. Wait for **Recordly Editor** to finish preparing the clip.

The source list refreshes dynamically. Re-read the accessibility tree immediately before selecting the target; never reuse stale element indices.

## 5. Generate real cursor telemetry

This is the key agent-control detail:

- Accessibility `element_index` activation may invoke a control without physically moving the pointer.
- Recordly may then capture no useful cursor path or click moment.
- For cursor tracing and auto-zoom, map safe coordinates from a fresh screenshot and use coordinate-based `sky.click` or `sky.drag`.

Use deliberate motion:

1. Move to one meaningful control.
2. Pause roughly 1–2 seconds.
3. Click.
4. Allow the resulting view to settle for roughly 1.5–2.5 seconds.
5. Move to the next meaningful control.

Do not click rapidly merely to create effects. The recording should remain understandable.

## 6. Apply click-driven zooms

Use zoom to emphasize an intentional click or a resulting state change.

Recommended timing:

- Begin the zoom about 0.2–0.4 seconds before the click.
- Hold through the click and resulting state for about 1.2–2.0 seconds.
- Leave the opening and closing moments unzoomed.
- Merge nearby clicks into one zoom when they occur within about 2 seconds in the same region.
- Avoid more than one new zoom every 3–5 seconds in a normal walkthrough.
- Start around 1.5×. Increase only when the target is genuinely small.

After a coordinate-driven recording, Recordly may create purple **1.5× Auto** regions automatically. If it does not:

1. Click **Suggest Zooms from Cursor**.
2. Inspect every suggestion against the click timing.
3. Remove irrelevant zooms and adjust late, early, or overly long regions.
4. Add a manual zoom only when cursor telemetry did not capture an important click.

Zooms should explain interaction, not decorate every pointer movement.

## 7. Tune the cursor

Open the **Cursor** panel and verify:

- **Show Cursor:** on
- **Cursor Size:** typically 1.5×–2.5×
- **Motion Blur:** enough to smooth movement without smearing
- **Click Bounce:** visible but not distracting
- **Cursor Sway:** subtle
- **Loop Cursor:** off unless creating a looping GIF

Preview at several timestamps. Confirm the rendered cursor follows the coordinate actions and does not duplicate the system cursor.

## 8. Save or export

### Save an editable project

Use **File → Save Project…** or `Cmd+S`.

1. Choose an explicit folder.
2. Use a meaningful `.recordly` filename.
3. Confirm the file exists after saving.
4. Remember that the project references source media; do not move or delete its managed recording files until the project is no longer needed.

### Export a final artifact

Open **Export** and prefer MP4 for normal demos.

1. Choose the requested aspect ratio and output dimensions.
2. Use a sensible quality preset; 1080p is a practical default.
3. Export to an explicit destination.
4. Verify the resulting file exists, has non-zero size, and plays.
5. Check the first, middle, and last frames for framing, cursor rendering, and zoom timing.

### Discard a test

If the user does not want an artifact:

1. Close the editor.
2. Choose **Discard & Close**.
3. Identify session-created recording and cursor files exactly before deleting leftovers.
4. Never broadly delete the Recordly data directory when it may contain the user's prior projects.

## 9. Report the result

State:

- whether the target app window was captured successfully;
- whether coordinate clicks produced cursor telemetry;
- how many auto-zoom regions appeared;
- cursor size/effects used;
- whether a project or export was saved and its exact path;
- any permission, signature, or automation limitation;
- what temporary artifacts were removed.

Do not claim MCP control. Describe this workflow accurately as Computer Use driving Recordly's GUI.

## Detailed UI patterns

Read [references/computer-use-workflow.md](references/computer-use-workflow.md) when installing Recordly, handling dynamic source selection, mapping coordinates, verifying zoom regions, or cleaning up a disposable test.
