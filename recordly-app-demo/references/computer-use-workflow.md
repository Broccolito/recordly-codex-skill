# Recordly Computer Use Workflow

## Contents

- [Known identifiers and paths](#known-identifiers-and-paths)
- [Installation verification](#installation-verification)
- [Bootstrap Computer Use](#bootstrap-computer-use)
- [Select an app window](#select-an-app-window)
- [Record coordinate-driven clicks](#record-coordinate-driven-clicks)
- [Verify the editor](#verify-the-editor)
- [Save and export](#save-and-export)
- [Clean up a disposable test](#clean-up-a-disposable-test)
- [Observed release caveat](#observed-release-caveat)

## Known identifiers and paths

| Item | Value |
| --- | --- |
| Official site | `https://recordly.dev/` |
| Official repository | `https://github.com/webadderallorg/Recordly` |
| macOS app | `/Applications/Recordly.app` |
| Bundle ID | `dev.recordly.app` |
| Typical user data | `~/Library/Application Support/Recordly` |
| Typical managed recordings | `~/Library/Application Support/Recordly/recordings` |

The user may configure another recordings directory. Inspect
`recordings-settings.json` before assuming the default.

## Installation verification

Resolve the current architecture:

```bash
uname -m
```

Use `Recordly-arm64.dmg` for Apple Silicon and `Recordly-x64.dmg` for Intel.
Verify the downloaded file against the same release's `SHA256SUMS.txt`:

```bash
shasum -a 256 Recordly-arm64.dmg
```

Inspect and validate the app before copying it:

```bash
codesign -dv --verbose=4 "/Volumes/<Recordly volume>/Recordly.app"
codesign --verify --deep --strict --verbose=4 \
  "/Volumes/<Recordly volume>/Recordly.app"
spctl --assess --type execute --verbose=4 \
  "/Volumes/<Recordly volume>/Recordly.app"
```

A stapled notarization ticket does not compensate for a failed code-signature
verification.

## Bootstrap Computer Use

Read the active `computer-use` skill and initialize its runtime exactly as that
skill instructs. Then inspect Recordly:

```js
var recordlyState = await sky.get_app_state({
  app: "/Applications/Recordly.app",
  disableDiff: true,
});
nodeRepl.write(recordlyState.text);
```

If a target app has duplicate bundle identifiers, address it by full path:

```js
var targetState = await sky.get_app_state({
  app: "/Applications/Target.app",
  disableDiff: true,
});
```

## Select an app window

1. Query a fresh Recordly state.
2. Click the source pop-up.
3. Query again immediately.
4. Find the current button whose label matches the target window under
   `WINDOWS`.
5. Click that current element index in the same call when possible.

Example pattern:

```js
var chooser = await sky.get_app_state({
  app: "dev.recordly.app",
  disableDiff: true,
});
var match = chooser.text.match(/\n\s*(\d+) button Biorouter\b/);
if (!match) throw new Error("Target window is not visible");
await sky.click({
  app: "dev.recordly.app",
  element_index: Number(match[1]),
});
```

The chooser can refresh while open, invalidating an index. Re-query and retry
instead of guessing.

## Record coordinate-driven clicks

First emit a target-app screenshot to map safe coordinates:

```js
var fs = await import("node:fs/promises");
var { fileURLToPath } = await import("node:url");
var target = await sky.get_app_state({
  app: "/Applications/Target.app",
  disableDiff: true,
});
if (target.screenshot) {
  await nodeRepl.emitImage({
    bytes: await fs.readFile(fileURLToPath(target.screenshot.url)),
    mimeType: "image/png",
  });
}
```

After the Recordly countdown, use physical coordinate actions:

```js
await sky.click({ app: "/Applications/Target.app", x: 90, y: 195 });
await new Promise((resolve) => setTimeout(resolve, 2000));
await sky.click({ app: "/Applications/Target.app", x: 90, y: 255 });
await new Promise((resolve) => setTimeout(resolve, 2000));
```

Coordinates are examples only. Derive them from the fresh screenshot.

An accessibility action such as this may change the app without moving the
pointer and therefore may not produce Recordly cursor telemetry:

```js
await sky.click({ app: "/Applications/Target.app", element_index: 42 });
```

Use it for ordinary UI automation, but not for interactions meant to trigger
cursor-follow zooms.

## Verify the editor

After stopping, wait for `Window: "Recordly Editor"`.

Evidence of successful click-driven analysis includes timeline items such as:

```text
draggable 1.5× Auto
```

Open the Cursor panel and inspect:

```text
Show Cursor, Value: on
Cursor Size
Cursor Motion Blur
Cursor Click Bounce
Bounce Speed
Cursor Sway
```

If no automatic regions appear, click `Suggest Zooms from Cursor`. A message
such as `No clear interaction moments found` means the actions were too fast,
did not move the physical pointer, or did not contain stable click moments.

## Save and export

Use the native save panel for `.recordly` projects. After selecting a folder,
re-query the save dialog before clicking its current `Save` element.

For export, use the Recordly `Export` menu and verify the destination with
read-only filesystem checks. Do not treat the managed source MP4 as the final
edited export.

## Clean up a disposable test

Prefer the editor's `Discard & Close`. If a crash or interrupted close leaves
managed files:

1. Confirm Recordly is not recording.
2. Inspect `recordings-settings.json` for a custom recordings directory.
3. List files created during the known test time.
4. Match the exact `recording-<timestamp>.mp4` and
   `.mp4.cursor.json` pair.
5. Delete only those confirmed test files.
6. Verify no `.recordly` project or export exists at the attempted destination.

Do not delete the entire Recordly support directory when it may predate the
test.

## Observed release caveat

On 2026-07-29, the official macOS arm64 v1.3.3 asset matched GitHub's published
SHA-256 and carried a stapled notarization ticket, but
`codesign --verify --deep --strict` failed and the embedded ASAR integrity hash
did not match the packaged ASAR. Treat this as a release-specific packaging
warning, not proof that every later release is broken. Always re-check the
current asset rather than copying this conclusion forward.
