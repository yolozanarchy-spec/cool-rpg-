"""Build an asset-free Roblox XML place from the actual source tree. Needs lxml."""
from pathlib import Path
from lxml import etree
import argparse

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('--output', type=Path, default=ROOT / 'dist' / 'Pathforge.rbxlx')
args = parser.parse_args()
root = etree.Element('roblox', version='4')
for value in ('null', 'nil'):
    etree.SubElement(root, 'External').text = value
serial = 0

def item(parent, cls, name, source=None):
    global serial
    serial += 1
    node = etree.SubElement(parent, 'Item', {'class': cls, 'referent': f'RBX{serial:08d}'})
    props = etree.SubElement(node, 'Properties')
    etree.SubElement(props, 'string', name='Name').text = name
    if source is not None:
        etree.SubElement(props, 'ProtectedString', name='Source').text = etree.CDATA(source)
    return node, props

def directory(parent, path):
    for child in sorted(path.iterdir()):
        if child.is_dir():
            node, _ = item(parent, 'Folder', child.name)
            directory(node, child)
        elif child.suffix == '.lua':
            name = child.stem
            cls = 'ModuleScript'
            if name.endswith('.server'):
                name, cls = name[:-7], 'Script'
            elif name.endswith('.client'):
                name, cls = name[:-7], 'LocalScript'
            item(parent, cls, name, child.read_text())

workspace, _ = item(root, 'Workspace', 'Workspace')
item(workspace, 'Camera', 'Camera')
rs, _ = item(root, 'ReplicatedStorage', 'ReplicatedStorage')
shared, _ = item(rs, 'Folder', 'Shared')
directory(shared, ROOT / 'src/ReplicatedStorage/Shared')
remotes, _ = item(rs, 'Folder', 'Remotes')
for name in ('Action', 'State', 'Feedback', 'Effects'):
    item(remotes, 'RemoteEvent', name)
ss, _ = item(root, 'ServerScriptService', 'ServerScriptService')
directory(ss, ROOT / 'src/ServerScriptService')
sp, _ = item(root, 'StarterPlayer', 'StarterPlayer')
sps, _ = item(sp, 'StarterPlayerScripts', 'StarterPlayerScripts')
directory(sps, ROOT / 'src/StarterPlayer/StarterPlayerScripts')
item(root, 'StarterGui', 'StarterGui')
item(root, 'Lighting', 'Lighting')
players, props = item(root, 'Players', 'Players')
etree.SubElement(props, 'bool', name='CharacterAutoLoads').text = 'false'
args.output.parent.mkdir(parents=True, exist_ok=True)
xml = etree.tostring(root, xml_declaration=True, encoding='utf-8', pretty_print=True)
args.output.write_bytes(xml)
# Read the final artifact back and verify ALL actual sources, script roles, and remotes.
parsed = etree.parse(str(args.output))
actual = [s.text for s in parsed.findall('.//ProtectedString')]
expected = [p.read_text() for p in (ROOT / 'src').rglob('*.lua')]
assert sorted(actual) == sorted(expected)
assert len(parsed.findall('.//Item[@class="Script"]')) == 1
assert len(parsed.findall('.//Item[@class="LocalScript"]')) == 1
assert len(parsed.findall('.//Item[@class="RemoteEvent"]')) == 4
print(f'PASS: {args.output}: {len(xml):,} bytes, {len(actual)} exact script sources, correct entrypoints and 4 remotes')
