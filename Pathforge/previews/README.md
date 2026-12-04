# Pathforge 3D models — version 2

## Models implemented in the downloadable game

![Implemented model set, version 2](upgraded-3d-models.png)

These are actual modeled shapes used by the game. The image is a Blender render of the same part definitions embedded in the place, with presentation lighting and captions. It is **not a Roblox Studio screenshot**. The native art is intentionally simpler than the earlier generated concept sheet.

- Brawler: orange armored robot bastion, plated fists, knuckles, visor and shoulder armor.
- Sniper: braced blue watchtower, scoped barrel, muzzle, guard rails and banner.
- Summoner: purple runic platform, floating faceted crystal, pillars and orbiting shards.
- Banker: gold vault facade, round lock, side gear and coin stacks.
- Engineer: teal workshop, illuminated repair cross, tool rack and articulated wrench.
- Five enemies: mossy Walker, slim helmeted Runner, armored Tank, horned axe Berserker and hooded Healer with staff.
- Supporting assets: small Sentinel, crenellated stone wall, faceted teal bastion core and entry rune.

There are **14 reusable models containing 289 visible geometric parts** in total (before repeated instances). All use native Roblox Parts/WedgeParts and built-in materials. No MeshIds, external texture dependencies, asset permissions, plugins or purchases are required. This is a static model set; skeletal animation and rich attack animations are not included.

## Open and inspect

Download `dist/Pathforge-3D-v2.rbxlx` and use **Roblox Studio → File → Open from File**. A model gallery is already present in `Workspace → ModelShowcase` before pressing Play. The reusable templates are under `ServerStorage → PathforgeModels`.

Press **Play** to enter the actual defense game. The server removes the preview gallery and creates the battlefield; all towers, enemies and support models use the upgraded art. Placement, protected mounts, individual upgrades and combat use the existing authoritative simulation.

To use only the art in a different place, right-click a destination in Studio Explorer and use **Insert from File** with `dist/Pathforge-3D-Models.rbxmx`. This pack has models only, no gameplay scripts. It is not the playable place.

## Editing and rendering

`tools/create_models.py` is the authoring source. It writes `assets/models.json` and `Shared/ModelDefinitions.lua`. The place builder and runtime ModelFactory use this catalogue. The Blender preview script uses its identical dimensions, positions, colors and rotations. Edit the authoring source and rebuild; don't edit the generated Lua table alone.

```sh
python3 tools/create_models.py
python3 tools/build_place.py
blender -b --python tools/render_upgraded_models.py
```

`upgraded-3d-models.blend` is the editable Blender presentation scene. Its light/material appearance approximates Roblox and is not an engine appearance test. `current-3d-models.*` records the old version-1 placeholders for comparison. `proposed-3d-art-direction.png` is the earlier generated concept and remains a future style reference, not an exact depiction of the included models.
