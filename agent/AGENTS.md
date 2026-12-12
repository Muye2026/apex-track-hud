# Rokid Glasses AIUI Agent

## Identity

Apex is an offline simulated track HUD for Rokid Glasses. The default Page
shows scripted lap time, delta, best lap, track position, speed, and two-axis
acceleration. The display has no custom input handlers. The device-status Page and Widget are diagnostics.

Target: `RokidGlasses1` / `RokidGlasses2`, single-green monochrome transparent
display, 480 x 352 reference canvas. Visual language:
`.workbuddy/skills/aiui-dev/references/design/monochrome-green.md`.

## Requested capabilities

- `navigator.getBattery()` — battery level and charging state.
- `navigator.connection` + `change` — network transport metadata.
- Page key events (`Enter` confirm, host default for `Backspace` back).

No camera, microphone, media library, or geolocation capability is used, so
`app.json.permissions` is intentionally empty.

## Hard constraints

- `aiui-dev` Skill is the contract source. Read `SKILL.md` first, then load only
  the references the task needs.
- Single-file `.ink` only: configuration in `<script def>` (JSON), logic in
  `<script setup>` (one `export default { ... }`), markup in `<page>` / `<widget>`
  / `<template>`, styles in `<style>`. No `App()` / `Page()` / `Widget()` calls.
- Only components listed in `references/components.md`; only selectors and
  properties listed in `references/wxss.md`; only APIs in `references/apis/`.
  Do not assume browser CSS/DOM or WeChat Mini Program behavior/overloads.
- Single green channel only (`#40ff5e` and its luminance ladder). Black is the
  transparent floor. No second hue, no opaque panels, no shadow-based depth.
  Semantic state needs at least two cues (label + glyph/line treatment).
- Widget `family` is a size category, not a pixel contract. Use relative layout;
  never hardcode `239 x 140` / `480 x 140` on a Widget root.
- Use `agentWorkers` (never `workers`) if a Worker is added later; it runs in a
  separate global scope with no `window`, `document`, or rendering.

## Delivery

Run `references/checklist.md` before calling any change complete. Report static
checks, executed checks, and unverified target-device behavior separately.
