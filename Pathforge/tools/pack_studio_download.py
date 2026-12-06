"""A small ZIP download avoids browsers displaying the XML place as a web page."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from hashlib import sha256
from lxml import etree
import shutil

ROOT=Path(__file__).resolve().parents[1]
place=ROOT/'dist/Pathforge-Hub-v8.rbxlx'
archive=ROOT/'dist/Pathforge-Hub-v8-Studio.zip'
assert place.exists(), 'Build the place first with tools/build_place.py'
instructions="""PATHFORGE — HUB AND INTERFACE v8

1. Extract this ZIP. In Roblox Studio choose File > Open from File and open
   Pathforge-Hub-v8.rbxlx. Press Play (F5). No XML copying is needed.
2. The central plaza has standing signs and small E / gamepad X / touch
   prompts. Loadout Hall, Mutation Shrine and Recruitment Workshop have
   separate menus. The Info board explains the game.
3. INVENTORY also opens from the screen side. Scroll owned cards, search,
   filter and sort. Each duplicate keeps its own ID and mutation. Select
   for a larger 3D model, description and every normal base stat.
4. Press Equip, pick Slot 1-6 in the smaller popup and Confirm. Favorite and
   Lock Mutation are saved per owned unit. Locked units can still equip.
   Queued/playing inventory is view-only; match time keeps running.
5. Mutation Shrine: choose/apply/replace, optional compatible random reroll,
   swap two units' mutations, or clear to Normal. Applying/rerolling/swapping
   costs one talent chart; clearing is free and refunds nothing. Locks,
   ownership, compatibility, station range and match rules are validated.
6. Recruitment Workshop: direct recruitment and crates cost 100 Forge Coins.
   Ten implemented towers have equal 1/10 crate odds. The obtained model/ID
   is shown after purchase. Charts cost 75 coins at the Mutation Shrine.
7. Green battle pad starts Solo. Red attacks with energy; blue defends in a
   1v1 siege. The first on either side hosts and confirms before others
   join. Both must Ready. Siege uses fixed 1x and no normal-wave Auto Skip.
8. Solo starts once with START RUN. Later waves continue without pauses.
   AUTO SKIP overlaps the next wave three game seconds after spawning ends;
   SEND WAVE does it manually. Speed is 1x-5x. Build/upgrade during combat;
   sell and relocate during initial setup. Rewards wait for actual clears.
9. A valid entry is picked from four previewed candidates before setup.
   Plan/minimap show the pool and route. Choose one or Random From Pool
   before starting. The entry never surprise-switches during waves.
10. Hotbar slots show model, tower, mutation badge/label and placement price.
    Click a tower or tap E/X for the right-side inspector. The world-space
    black popup is gone; interaction hints hide while placing.
11. Brawler, Sniper, Engineer and Pyromancer are character models. Banker,
    Summoner, King, Tesla and Artillery keep object/structure identities.
    King sends healthy Guard, Swordsman and Archer troops from the Core.

The UI uses plain solid colors and native widgets. Ten towers are playable;
six catalogue designs, co-op and unit selling remain planned. Placed tower
levels reset each run; collection units do not have persistent power levels.
Cloud collection saving needs a published experience with DataStore access.
Failure is explicitly session-only and never overwrites existing saved data.
Linux verification is automated only; real Studio UI/controller/multiplayer/
DataStore integration remains unrun. Source, results and acceptance checklist:
https://github.com/yolozanarchy-spec/cool-rpg-/tree/pathforge-prototype/Pathforge
"""
with ZipFile(archive,'w',ZIP_DEFLATED) as z:
    z.write(place,place.name)
    z.writestr('OPEN-IN-ROBLOX-STUDIO.txt',instructions)
with ZipFile(archive) as z:
    assert z.testzip() is None
    assert set(z.namelist())=={'Pathforge-Hub-v8.rbxlx','OPEN-IN-ROBLOX-STUDIO.txt'}
    content=z.read(place.name)
    assert sha256(content).digest()==sha256(place.read_bytes()).digest()
    assert sorted(n.text for n in etree.fromstring(content).findall('.//ProtectedString')) == sorted(p.read_text() for p in (ROOT/'src').rglob('*.lua'))
output=Path('/workspace/shared')
if output.is_dir():shutil.copy2(archive,output/archive.name)
print(f'PASS: {archive}: {archive.stat().st_size:,} bytes; verified place at ZIP root, CRCs and source hash')
