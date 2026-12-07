# Supplied art packs for Pathforge — v11

All four recommended packs were supplied by the user. V11 uses seven scenery meshes and seven Kenney UI icons, and adapts the character pack’s original animations onto the existing native characters. The user explicitly requested animations without character model replacements. See [integration details and setup](ASSET-INTEGRATION.md).

| Pack | Official download page | Use in Pathforge | Formats / license evidence |
|---|---|---|---|
| Kenney UI Pack | https://kenney.nl/assets/ui-pack | Buttons, card frames, panels, health/XP bars and small controls; recolor to the existing plain palette. | PNG assets; included license identifies Kenney Vleugels and CC0, including personal/commercial use. |
| Quaternius Ultimate Fantasy RTS | https://quaternius.com/packs/ultimatefantasyrts.html | Castle walls, bridges, village/utility buildings and building upgrade stages. | Creator lists 128 models, FBX/OBJ/glTF/Blend and CC0; free personal/commercial use. |
| Quaternius Ultimate Nature Pack | https://quaternius.com/packs/ultimatenature.html | Better trees, rocks and foliage for the light generated layouts and outside-grid scenery. | Creator lists 150 models, FBX/OBJ/Blend and CC0. |
| Quaternius Ultimate Animated Character Pack | https://quaternius.com/packs/ultimatedanimatedcharacter.html | Idle/walk/run/attack motion for the existing native characters; supplied character models are excluded. | Creator lists 52 models, FBX/OBJ/Blend, animation support and CC0; free personal/commercial use. |

The character page's `ultimatedanimatedcharacter.html` spelling is the creator's actual published filename. Animation/rigs need adaptation to Roblox; an OBJ alone does not preserve a rig. Prefer **FBX**, matching **PNG textures**, UI **PNG** files, and the included license. Keep original folder structure/names. Split uploads into ZIPs under 32 MiB, or send selected FBX/texture folders if a full pack is large. A source .blend is useful when provided.

The game constructs selected scenery and icons locally from embedded data through optional Roblox Mesh/Image APIs. Character motion is sampled into a native-part retargeter and requires no uploaded animation IDs. The optional import ZIP includes scenery OBJ/MTL and an armature-only animation FBX, with no character meshes.

## Verification sources

The creator's download domains were blocked by this environment's outbound policy. The recommendations were checked against published source pages and pack license files through public GitHub, rather than claiming a live download from those domains.

- [Kenney pack attribution/original link](https://github.com/ereborstudios/kenney-ui-pack/blob/main/README.md) and [included CC0 license](https://github.com/ereborstudios/kenney-ui-pack/blob/main/license.txt). The mirror's asset tree includes PNG sprites.
- [Quaternius official published Fantasy RTS page](https://github.com/Quaternius/quaternius.github.io/blob/main/packs/ultimatefantasyrts.html).
- [Quaternius official published Nature page](https://github.com/Quaternius/quaternius.github.io/blob/main/packs/ultimatenature.html).
- [Quaternius official published Character page](https://github.com/Quaternius/quaternius.github.io/blob/main/packs/ultimatedanimatedcharacter.html).

The supplied Kenney UI Pack 2.0 includes its exact License.txt, retained in assets/imported/kenney-ui/License.txt. It permits personal, educational and commercial use under CC0. The three Quaternius uploads contain only Blend files and no license documents; their CC0 provenance is the creator’s published pack pages above. The manifests record original filenames and SHA-256 hashes. No license document is invented or attributed to those archives.

The final build reads seven selected scenery blends and one motion-source armature. Blender auto-execution and per-file script loading were disabled. No embedded script, installer or absent external texture was run/downloaded. Character mesh data is excluded from the final game/import bundle; the armature-only FBX was checked for zero mesh objects.
