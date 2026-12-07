# Pack integration — Pathforge v11

The user supplied Quaternius Ultimate Nature (150 Blend files), Ultimate Fantasy RTS (128 Blend files), Ultimate Animated Characters (52 Blend files), and Kenney UI Pack 2.0. The final instruction is to **use the character animations, keep the existing character models**. This build follows that instruction: no supplied character mesh appears in the game, its portraits, previews or import bundle.

## Play the update

Download `dist/Pathforge-Assets-v11-Studio.zip` from its GitHub file page with **Download raw file ↓**, extract it, and open `Pathforge-Assets-v11.rbxlx` through **File → Open from File** in Roblox Studio. Press **Play (F5)**.

The adapted character motion uses ordinary native Parts and **requires no uploaded animation IDs or Mesh API setting**. For the additional scenery meshes and small UI icons, enable **Experience Settings → Security → Allow Mesh / Image APIs**. The corresponding published-experience setting is **Creator Dashboard → Configure → Settings → Enable Mesh / Image APIs**; availability is controlled by Roblox. Geometry and pixels are embedded as data inside the place. No HTTP or third-party code insertion setting is required.

The edit gallery and inventory retain the existing native models. Imported scenery appears during Play. If Mesh/Image creation fails, native scenery and ordinary labeled buttons remain usable. A single client Output message identifies the mesh fallback. Character animation remains independent of that fallback.

## Character animation, without character model replacements

`import_character_animations.py` reads the supplied Knight Male armature's shared 17-action library with script execution disabled. It samples the **actual source motion** at 20 Hz, converts rotation deltas to Roblox coordinates, and retargets torso, head, two arms and two legs to the existing block-part characters. Hip bob is bounded to 0.1 studs at normal scale. Source root travel is discarded so navigation stays server owned. Shortest-path quaternion interpolation and a small pose transition blend avoid hard state changes.

| In-game state | Source clip |
|---|---|
| Standing | Idle |
| Moving enemies / Royal troops | Walk; Runner and Berserker use Run |
| Brawler, normal melee enemies, Guard | Punch |
| Berserker and Royal Swordsman attacking | SwordSlash |
| Sniper, Pyromancer, Healer, Royal Archer attacking | Shoot_OneHanded, adapted to existing equipment |
| Engineer repairing | PickUp, adapted as a repair action |

The native boots, clothing, heads, weapons and Brawler progression ornaments follow the appropriate body group. Match speed scales clip time from 1× to 5×; solo and siege keep their existing authority rules. The update changes cosmetic part poses only: no Root movement, HP, damage, range, targeting, inventory identity or route state. Animations use the existing bounded client art loop; quality settings cap animated models at 18/40/90, within 190 studs of the camera.

This is a **retarget to six rigid body groups**, not a replacement skinned character or R15 rig. The current parts have no separate elbow/knee joints, so those source bends are approximated by the group motion. Seven clips drive the live state machine; the remaining ten are preserved for later uses, not claimed as connected actions. Death is not played before removal yet. Roblox live posing and weapon alignment still require the acceptance checks below.

## Scenery and simple UI

Seven selected Quaternius meshes replace tree, pine, rock and small-house terrain art, plus house/market/watchtower backdrops in the lobby and village. Existing terrain masks/colliders and protected routes are retained. Source bounds are limited to the existing footprints. Core, portals, towers, enemies, Royal troops, building supplies and utility stations keep their own models.

Seven small Kenney icons supplement close, confirm, favorite, back/next, start and Auto Skip controls. The rest of the UI retains plain charcoal surfaces, readable text and blue selection. There are no ornate frames or gradients. The actual TextButton.Text property remains the action label even when images are unavailable.

`AssetMeshFactory` constructs each scenery template on the client with EditableMesh vertices/faces/colors/normals, sharing it across clones. One worker serializes allocation and keeps its backing data alive. `ImportedArtController` accepts **StaticImportedArt** anchors only, follows their roots and hides native cosmetics only after success. It never replaces characters. `KenneyUI` shares at most seven small EditableImages. Creating these locally avoids the non-replicating `Content.fromObject` server-content problem.

## Optional editor/import bundle

`dist/Pathforge-Imported-Assets-v11.zip` contains seven scenery OBJ/MTL pairs at target Y-up, stud-sized coordinates; an **armature-only FBX with no meshes** and all source actions; the sampled motion JSON; seven original Kenney PNGs and its exact supplied License.txt; filename/hash provenance; and labeled Blender source-reference images. These images are not Studio screenshots.

Use Studio's 3D Importer if you want conventional uploaded scenery assets. The OBJ files have feet/bottom at Y=0; keep each MTL beside its OBJ. The animation-only FBX retains source armature scale and is a motion/retargeting source, not a Roblox animation asset ID. Runtime uses the sampled native-part adapter, so no FBX import is required to play this build. External Texture.png references were absent from the model uploads; the runtime uses their flat material colors instead.

## Verification and rebuild

The asset checks compare exact packed buffers, non-degenerate geometry, extents and source files. Service doubles execute the actual mesh/image creation adapters, caching and unavailable-API fallbacks. Motion checks execute the actual sampler/state/group rules, validate normalized quaternions and original clip variation, and verify no character mesh is in the delivered asset manifest. The existing 139 gameplay cases remain mandatory. These checks do not establish live Studio rendering, permissions, animation appearance, physics or multiplayer acceptance.

```sh
blender --background --disable-autoexec --python-exit-code 1 --python tools/import_asset_packs.py -- --input /path/to/extracted-packs
blender --background --disable-autoexec --python-exit-code 1 --python tools/import_character_animations.py -- --input /path/to/extracted-packs
python3 tools/import_ui_pack.py --input /path/to/extracted-kenney-ui
python3 tools/verify.py --luau-bin /path/to/official/luau/tools
python3 tools/package.py --output-dir /path/to/downloads
```

The model input folders are `characters/Blends`, `nature/Blends` and `rts/Blends`. Original archives and unused source models stay outside the repo. `manifest.json` records selected scenery filenames/hashes; `animations/clips.json` records the armature source hash, channel mapping and clip samples. See `ASSET-PACKS.md` for license evidence; no Quaternius license document was present in the uploaded model-only archives.
