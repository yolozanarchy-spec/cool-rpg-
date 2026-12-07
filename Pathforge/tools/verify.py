"""Compile actual sources, run the simulation tests/benchmark, rebuild/read the place."""
from pathlib import Path
import argparse
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('--luau-bin', type=Path, help='Directory containing luau and luau-compile; otherwise use PATH')
a = parser.parse_args()

def exe(name):
    return str(a.luau_bin / name) if a.luau_bin else name

subprocess.run([sys.executable, str(ROOT / 'tools/create_models.py')], check=True)
log = []
files = sorted((ROOT / 'src').rglob('*.lua'))
for file in files:
    result = subprocess.run([exe('luau-compile'), '--null', str(file)], capture_output=True, text=True)
    if result.returncode:
        sys.stderr.write(result.stderr)
        raise SystemExit(result.returncode)
log.append(f'PASS: all {len(files)} actual Luau sources compiled.')
commands = [[exe('luau'), 'tests/run.luau'], [exe('luau'), 'tests/update.luau'], [exe('luau'), 'tests/minigames.luau'], [exe('luau'), 'tests/polish.luau'], [exe('luau'), 'tests/lobby.luau'], [exe('luau'), 'tests/continuous.luau'], [exe('luau'), 'tests/inventory_king.luau'], [exe('luau'), 'tests/hub_rework.luau'], [exe('luau'), 'tests/terrain_build.luau'], [exe('luau'), 'tests/portal_routes.luau'], [sys.executable, 'tests/check_route_visuals.py', '--luau', exe('luau')], [sys.executable, 'tests/check_ui_labels.py', '--luau', exe('luau')]]
commands.extend(( [exe('luau'), 'tests/benchmark.luau'], [exe('luau'), 'tests/benchmark_king.luau'], [exe('luau'), 'tests/models.luau'], [sys.executable, 'tools/build_place.py'], [sys.executable, 'tests/check_model_xml.py']))
commands.insert(0,[sys.executable,'tests/check_imported_assets.py','--luau',exe('luau')])
commands.insert(1,[exe('luau'),'tests/character_motion.luau'])
commands.insert(2,[sys.executable,'tests/check_character_adapter.py','--luau',exe('luau')])
for command in commands:
    result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
    print(result.stdout, end='')
    if result.returncode:
        sys.stderr.write(result.stderr)
        raise SystemExit(result.returncode)
    log.append(result.stdout.strip())
text = '\n\n'.join(log) + '\n\nRoblox Studio, physical lobby pads, live UI/camera/controller/multiplayer, and actual DataStore operations were NOT tested.\n'
(ROOT / 'docs' / 'validation.txt').write_text(text)
print(log[0])
