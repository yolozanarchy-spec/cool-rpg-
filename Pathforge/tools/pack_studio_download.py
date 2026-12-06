"""A small ZIP download avoids browsers displaying the XML place as a web page."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from hashlib import sha256
from lxml import etree
import shutil

ROOT=Path(__file__).resolve().parents[1]
place=ROOT/'dist/Pathforge-Inventory-v7.rbxlx'
archive=ROOT/'dist/Pathforge-Inventory-v7-Studio.zip'
assert place.exists(), 'Build the place first with tools/build_place.py'
instructions="""PATHFORGE — INVENTORY AND ROYAL ARMY v7

1. Extract this ZIP. In Roblox Studio choose File > Open from File and open
   Pathforge-Inventory-v7.rbxlx. No XML copying is required.
2. Press Play (F5). Green starts solo, red/blue queues a siege, purple opens
   the inventory. The side-screen INVENTORY button also works anywhere.
3. Inventory shows a four-column grid. Duplicate towers are separate owned
   units with separate IDs/mutations. Click a card for its larger 3D model,
   behavior description and all normal base stats. Use MUTATIONS to choose
   one mutation for that specific unit, then equip it into one of six slots.
4. Queued/playing inventory is view only. Return to the lobby to edit or buy.
   The game keeps running while inspecting. Opening closes station work
   without reward. Crates cost 100 Forge Coins; each of ten towers has 1/10
   odds. Direct recruitment costs 100; a talent chart costs 75.
5. Recruit/equip the new King. It summons Guard, Swordsman and Archer troops
   from the current Bastion Core. They march around walls, fight and have
   health. Six normal troops per King; hard caps are twelve per owner and
   36 Royal troops per match. The existing Summoner keeps local Sentinels.
6. Solo: build first and press START RUN once. Later waves continue with no
   preparation breaks. AUTO SKIP sends the next wave three game seconds
   after spawning finishes, overlapping survivors. SEND WAVE does this
   manually. Rewards wait for actual clears. Speed remains 1x-5x.
7. Build/upgrade during combat; selling and relocation are initial-setup
   actions. Siege is 1v1 with host settings, fixed 1x and no Auto Skip.
8. Use Return to Lobby after results; leaving a live match forfeits it.

Ten towers are playable; six catalogue designs remain planned and cannot drop.
Collection persistence needs a published experience with DataStore access.
Loading failure is explicitly session-only and never overwrites cloud data.
Roblox Studio rendering/controller/multiplayer/DataStore checks remain unrun
in the Linux build environment. See the source for executed automated checks:
https://github.com/yolozanarchy-spec/cool-rpg-/tree/pathforge-prototype/Pathforge
"""
with ZipFile(archive,'w',ZIP_DEFLATED) as z:
    z.write(place,place.name)
    z.writestr('OPEN-IN-ROBLOX-STUDIO.txt',instructions)
with ZipFile(archive) as z:
    assert z.testzip() is None
    assert set(z.namelist())=={'Pathforge-Inventory-v7.rbxlx','OPEN-IN-ROBLOX-STUDIO.txt'}
    content=z.read(place.name)
    assert sha256(content).digest()==sha256(place.read_bytes()).digest()
    assert sorted(n.text for n in etree.fromstring(content).findall('.//ProtectedString')) == sorted(p.read_text() for p in (ROOT/'src').rglob('*.lua'))
output=Path('/workspace/shared')
if output.is_dir():shutil.copy2(archive,output/archive.name)
print(f'PASS: {archive}: {archive.stat().st_size:,} bytes; verified place at ZIP root, CRCs and source hash')
