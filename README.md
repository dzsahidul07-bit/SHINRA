# SHINRA

A Godot 4 third-person samurai village adventure prototype, configured for landscape mobile screens.

## Implemented in the current prototype
- Procedural Japanese-inspired village with houses, trees, a torii shrine landmark and lantern lighting
- Stylized procedural samurai character with clothing, armor details and a visible katana
- Third-person follow camera with mouse/touch drag look
- Keyboard movement and run controls
- Android touch movement buttons, run and sword-strike button
- Dusk procedural sky, warm directional lighting, soft shadows and volumetric fog
- Rain and drifting leaves
- Instanced grass with a wind-sway shader
- Wet-looking ground material and filmic tonemapping
- 1280x720 landscape viewport and mobile-compatible GL renderer

## Controls
- Keyboard: WASD / Arrow keys to move, Shift to run
- Mouse: hold right mouse button and drag to look
- Touch: on-screen movement buttons; drag the right side of the screen to look; RUN and STRIKE buttons

## Open and run
Open the repository in Godot 4.3 or newer and run `scenes/main.tscn`.

## Not yet production-complete
The samurai is currently assembled from procedural meshes; it is not an imported rigged/skeletal character and does not yet have authored animation clips or IK. The village uses procedural materials rather than a complete set of authored PBR texture maps. Combat is currently a visual sword-swing only; there are no enemies, quests, save system, sound design, or full adventure progression. An Android APK has not yet been exported or tested on a physical device.

## Validation
GitHub Actions runs a headless Godot editor import/parse check on pushes and pull requests to `main`.
