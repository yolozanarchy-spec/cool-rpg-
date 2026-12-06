# Pathforge native art — polish v4

## Models implemented in the downloadable game

![Implemented model set, polish v4](polished-v4-models.png)

These are actual modeled shapes used by the game. The image is a Blender render of the same part definitions embedded in the place, with presentation lighting and captions. It is **not a Roblox Studio screenshot**. The native art is intentionally simpler than the earlier generated concept sheet.

- Brawler: orange armored robot bastion, plated fists, knuckles, visor and shoulder armor.
- Sniper: braced blue watchtower, scoped barrel, muzzle, guard rails and banner.
- Summoner: purple runic platform, floating faceted crystal, pillars and orbiting shards.
- Banker: gold vault facade, round lock, side gear and coin stacks.
- Engineer: teal workshop, illuminated repair cross, tool rack and articulated wrench.
- Five enemies: mossy Walker, slim helmeted Runner, armored Tank, horned axe Berserker and hooded Healer with staff.
- Supporting assets: small Sentinel, crenellated stone wall, faceted teal bastion core and entry rune.

There are **17 reusable templates containing 384 visible geometric parts** in total (before repeated instances). All use native Roblox Parts/WedgeParts and built-in materials. No MeshIds, external texture dependencies, asset permissions, plugins or purchases are required. The client adds bounded cosmetic posing for selected parts; these are not skeletal animations. Counts exclude procedural environment, connecting walls, Brawler evolution and repeated instances.

## Open and inspect

Extract [the current Studio ZIP](https://github.com/yolozanarchy-spec/cool-rpg-/blob/pathforge-prototype/Pathforge/dist/Pathforge-Polish-v4-Studio.zip) and open `Pathforge-Polish-v4.rbxlx` and use **Roblox Studio → File → Open from File**. A model gallery is already present in `Workspace → ModelShowcase` before pressing Play. The reusable templates are under `ServerStorage → PathforgeModels`.

Press **Play** to enter the actual defense game. The server removes the preview gallery and creates the battlefield; all towers, enemies and support models use the upgraded art. Placement, protected mounts, individual upgrades and combat use the existing authoritative simulation.

To use only the art in a different place, right-click a destination in Studio Explorer and use **Insert from File** with `dist/Pathforge-3D-Models.rbxmx`. This pack has models only, no gameplay scripts. It is not the playable place.

## Editing and rendering

`tools/create_models.py` is the authoring source. It writes `assets/models.json` and `Shared/ModelDefinitions.lua`. The place builder and runtime ModelFactory use this catalogue. The Blender preview script uses its identical dimensions, positions, colors and rotations. Edit the authoring source and rebuild; don't edit the generated Lua table alone.

```sh
python3 tools/create_models.py
python3 tools/build_place.py
blender -b --python tools/render_polished_models.py
/path/to/luau tools/export_polish_reference.luau > assets/polish_example_layout.json
blender -b --python tools/render_polished_field.py
```

`polished-v4-models.blend` and `polished-v4-battlefield.blend` are editable Blender presentation scenes. Its light/material appearance approximates Roblox and is not an engine appearance test. `current-3d-models.*` records the old version-1 placeholders for comparison. `proposed-3d-art-direction.png` is the earlier generated concept and remains a future style reference, not an exact depiction of the included models.

## Before and after

| View | Before | After v4 |
|---|---|---|
| Native model set | [v2/v3 geometry render](upgraded-3d-models.png) | [v4 geometry render](polished-v4-models.png) |
| Example battlefield | [v3 render](before-v3-battlefield.png) | [v4 render](polished-v4-battlefield.png) |

![Polished example battlefield — render, not a Studio screenshot](polished-v4-battlefield.png)

The field render uses actual native dimensions and a real server-validated illustrative maze from `assets/polish_example_layout.json`. That fixture has a separate $10,000 budget and 59 walls, not the default starting save. Lighting, framing, trees and wall presentation are approximations of the source adapters. Runtime HUD, animation, mini-game windows and particles are not pictured. Neither the before nor after field image is a gameplay screenshot.

Version 4 adds pitched tower roofs, brighter shared stone/metal trim, larger Brawler fists/sigil and three village buildings. Runtime connecting walls use `ModelFactory.wall`; level 5/10/15/20 Brawler pieces use `ModelFactory.evolve`, so those combinations are additional to the reusable catalogue. The legacy renders/Blender files remain for comparison, not as depictions of the current download.
