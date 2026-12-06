# Full-resolution Vulkan effects

Full Resolution SSR and experimental Full Resolution DoF use the scene's internal resolution. Both default off and require RenoDX Frame Gen Support. In-game frame generation may be off.

SSR traces one ray per eligible scene pixel, using the merged opaque and water depth. Hit coordinates, color history and resolve use that resolution. The game supplies roughness filtering and reflection strength.

DoF replays supported desktop near/far split and blur passes into scene-resolution color targets. The native Apply pass samples the composite. Unsupported layouts and blur variants retain the native path.

To check SSR, toggle it on a reflective surface and pan the camera. For DoF, use a dialogue or photo view with visible background blur and compare focus transitions. Check again after changing render resolution.
