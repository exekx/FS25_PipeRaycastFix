# Pipe Raycast Fix - Changelog

Changelog 1.0.0.0:
- ADDED: Post-load hook (`Dischargeable.onPostLoad`) that automatically raises `dischargeNode.raycast.yOffset` to at least `1.5 m` on all vehicles with `spec_pipe` and `spec_dischargeable`.
- ADDED: Automatic `dischargeNode.maxDistance` compensation by the exact `yOffset` delta so effective unloading depth/reach is preserved.
- ADDED: Enforcement of vertical world `-Y` raycast direction (`useWorldNegYDirection = true`) for reliable trailer detection on slopes and uneven terrain.
- ADDED: Full support for both primary (`specPipe.dischargeNodeIndex`) and multi-node mapped pipes (`specPipe.dischargeNodeMapping`), singleplayer and multiplayer (`multiplayer supported="true"`), with `Logging.devInfo` diagnostics.
