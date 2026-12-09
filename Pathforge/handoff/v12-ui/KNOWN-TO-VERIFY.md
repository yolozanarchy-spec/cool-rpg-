# Presentation points for the next AI to verify

These are follow-up checks, not claims that a live Studio session failed. The supplied images reconstruct the current source and cannot establish exact engine text metrics or controller behavior.

1. **Capture real Studio images first.** Open the included playable place, use Play, and compare the main menus and field HUD against these states. Check desktop, a narrow viewport and gamepad focus. Keep the original character models.
2. **Combat corner controls.** Check the small inventory and Forfeit/Lobby buttons against the field controls and minimap at 1280 × 760. They come from a separately scaled hub canvas, so confirm their bounds and focus in Studio before changing coordinates.
3. **Blacksmith wording.** Its instruction still says “green zone,” while the current shared accent is gold and the timing zone uses that accent. Align the wording or color when polishing the UI.
4. **Rigid animation adaptation.** Existing motion drives six native body groups. Check weapon/head attachment, rapid attacks, mounted/boss scale, 1×–5× timing and actual client cost. Separate elbow/knee motion and death playback are not wired.
5. **Optional scenery/icons.** Check enabled and disabled Mesh/Image APIs and real client allocation limits. Native fallback must stay usable. The main castle buildings and character models do not require those APIs.
6. **Engine acceptance remains outstanding.** Real avatar/pad interaction, profile lease/save behavior, multiplayer transport, live route rendering and actual camera/physics are outside the successful CLI/service-double tests. Use editable-project/docs/TESTING.md.

Do not implement the concept pictures' alternative mutation benefits, fake balances, saved loadout presets or planned tower abilities while fixing presentation. Preserve the existing server rules.
