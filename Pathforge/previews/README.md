# 3D model previews

The prototype is already a **3D Roblox game**. The server creates volumetric Parts for the battlefield, walls, towers, core, enemies and summons. The client uses an angled strategy camera. The simple models deliberately support testing the maze mechanic before investing in production art.

## Current implemented geometry

![Current 3D placeholder models](current-3d-models.png)

This Blender illustration reconstructs the sizes, colors and shapes in `WorldService.lua`: block towers, the Sniper barrel, Summoner orb, Engineer cross, color-coded enemies, a five-stud wall mount and the teal core. The presentation board, text and lighting are for this render. **This is not a Roblox Studio screenshot.** The game has not been visually tested in Studio.

`current-3d-models.blend` is the editable presentation scene. Reproduce it with Blender 4.3 using `blender -b --python tools/render_models.py` from the project root. It is not a replacement imported asset pack; the current runtime shapes are authored in Luau.

## Proposed finished design

![Proposed 3D art direction](proposed-3d-art-direction.png)

This is AI-generated concept art for a future visual upgrade. **These finished designs have not been modeled, rigged, imported or implemented.** It shows:

- **Brawler:** orange armored fist bastion.
- **Sniper:** blue elevated precision turret.
- **Summoner:** purple rune pedestal, crystal and sentinel companions.
- **Banker:** gold-trimmed vault and coins.
- **Engineer:** teal repair outpost with an articulated wrench arm.
- **Enemies:** green Walker, yellow Runner, armored Tank, red Berserker and teal Healer.
- A wall-mounted turret, a ground turret and the glowing bastion core.

Use the sheet as a style target. Gameplay footprint, height, attachment points, collision/query bounds, visual effects and performance budgets must be established when making actual game-ready assets. The deployed prototype continues to use its original simple parts.
