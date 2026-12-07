# V12 presentation update

The current game has a redesigned navy/gold interface and castle lobby. To deliver the requested update faster, no new reference renders were made. The images below illustrate earlier native models, source motion and scenery only; they do not show the v12 menus or lobby. Use the current Studio ZIP and Play to inspect those.

[Current v12 Studio ZIP](https://github.com/yolozanarchy-spec/cool-rpg-/blob/pathforge-prototype/Pathforge/dist/Pathforge-Lobby-v12-Studio.zip) → Download raw file ↓.

# Pathforge references — motion and scenery v11

![Original native characters using the supplied animation data](Pathforge-Native-Motion-v11.png)

These are the existing native character models posed with the actual Luau sampler’s exported clip samples. The supplied character models are excluded. Rigid native body groups approximate source motion; separate elbow/knee joints are not added. This image shows selected static poses, not a recorded gameplay animation.

![Supplied scenery models](Pathforge-Imported-Scenery-v11.png)

The scenery image renders the seven embedded source meshes. **Both images are labeled Blender references, not Roblox Studio screenshots.** Live posing, lighting, UI, replication and Mesh/Image API behavior still need Studio acceptance. [Setup and exact integration details](../docs/ASSET-INTEGRATION.md).

[Current Studio download](https://github.com/yolozanarchy-spec/cool-rpg-/blob/pathforge-prototype/Pathforge/dist/Pathforge-Assets-v11-Studio.zip) → Download raw file ↓.

## Earlier native-model references (archived)

![Specialist character models, source-derived render](characters-v8.png)

V8 replaces Brawler, Sniper, Engineer and Pyromancer with people carrying distinct equipment. These are exact native model geometries; the UI and live animation are not shown. The older v5 tower/lobby images below are archived version references and do not depict the v8 hub or its reworked Pyromancer.

![King and Royal army, source-derived render](king-v7-army.png)

The new King deploys Guard, Swordsman and Archer troops from the Bastion Core. These four models use the exact shipped native-part catalogue. Captioned HP values are normal base stats. The inventory uses these models in ViewportFrames, but its UI is not pictured here.

![New collection towers, source-derived render](collection-v5-towers.png)

![Three-platform lobby illustration, not a Studio screenshot](lobby-v5-platforms.png)

The new tower image renders the same native geometry embedded in the game. The lobby illustration reproduces the platform/island/beacon/chest arrangement in LobbyWorld, with presentation labels and lighting. **Neither image is a Roblox Studio gameplay screenshot, and neither pictures the runtime UI.** Inspect them as visual references, not proof of live engine behavior.

The current native catalogue contains **25 reusable models / 579 visible parts**: ten playable towers, three Royal troop types, five enemies, a sentinel, wall, portal, core and three station buildings. Procedural lobby/environment, connecting wall combinations, Brawler evolution and repeated instances are additional geometry. All use native Parts/WedgeParts, with no external MeshIds, paid assets or textures. Six later tower designs are catalogue plans, not implemented models.

Open the [current Studio ZIP](https://github.com/yolozanarchy-spec/cool-rpg-/blob/pathforge-prototype/Pathforge/dist/Pathforge-Hub-v8-Studio.zip), extract, then File → Open from File → Pathforge-Hub-v8.rbxlx. The edit gallery displays the ten tower models and three Royal troop models. Press Play to enter the lobby. The insertable Pathforge-3D-Models.rbxmx pack has models only, not gameplay scripts.

Editable presentation scenes are characters-v8.blend, king-v7-army.blend, collection-v5-towers.blend and lobby-v5-platforms.blend. Regenerate source geometry before rendering:

```sh
python3 tools/create_models.py
blender -b --python tools/render_characters_v8.py
blender -b --python tools/render_king_v7.py
blender -b --python tools/render_collection_v5.py
blender -b --python tools/render_lobby_v5.py
```

## Archived visual comparisons

## Before and after

| View | Before | After v4 |
|---|---|---|
| Native model set | [v2/v3 geometry render](upgraded-3d-models.png) | [v4 geometry render](polished-v4-models.png) |
| Example battlefield | [v3 render](before-v3-battlefield.png) | [v4 render](polished-v4-battlefield.png) |

![Polished example battlefield — render, not a Studio screenshot](polished-v4-battlefield.png)

The field render uses actual native dimensions and a real server-validated illustrative maze from `assets/polish_example_layout.json`. That fixture has a separate $10,000 budget and 59 walls, not the default starting save. Lighting, framing, trees and wall presentation are approximations of the source adapters. Runtime HUD, animation, mini-game windows and particles are not pictured. Neither the before nor after field image is a gameplay screenshot.

Version 4 adds pitched tower roofs, brighter shared stone/metal trim, larger Brawler fists/sigil and three village buildings. Runtime connecting walls use `ModelFactory.wall`; level 5/10/15/20 Brawler pieces use `ModelFactory.evolve`, so those combinations are additional to the reusable catalogue. The legacy renders/Blender files remain for comparison, not as depictions of the current download.

The v4 model/battlefield renders remain accurate references for that previous version. The four batch-one towers and three-platform lobby are shown separately above. The older AI concept image is a future style reference, not implemented geometry. Native rigs use procedural cosmetic posing rather than skeletal animation; actual animation/UI/controller behavior is still unrun in Studio.
