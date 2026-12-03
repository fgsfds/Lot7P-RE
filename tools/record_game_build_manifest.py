"""Record a source-build manifest after exact qualification against pinned originals.

This maintenance tool requires comparison oracles. The production builder does not.
No reference bytes or original relocation records are stored in its manifest.
"""
from pathlib import Path
import sys, json, hashlib, argparse
sys.path.insert(0, str(Path(__file__).resolve().parent))
import verify as v
from le import parse

class SourceBytes(bytes):
    def __new__(cls, raw, parts):
        value = super().__new__(cls, raw)
        value.parts = parts
        return value

    def __getitem__(self, key):
        result = super().__getitem__(key)
        if not isinstance(key, slice):
            return result
        first, stop, step = key.indices(len(self))
        if step != 1:
            return result
        parts = []
        cursor = 0
        for part in self.parts:
            lo, hi = max(cursor, first), min(cursor+part['size'], stop)
            if hi > lo:
                item = dict(part)
                item['start'] = part.get('start', 0)+lo-cursor
                item['size'] = hi-lo
                parts.append(item)
            cursor += part['size']
        return SourceBytes(result, parts)

    def __add__(self, other):
        parts = other.parts if isinstance(other, SourceBytes) else [{'unattributed': True, 'size': len(other)}]
        return SourceBytes(bytes(self)+bytes(other), self.parts+parts)

    def __radd__(self, other):
        parts = other.parts if isinstance(other, SourceBytes) else [{'unattributed': True, 'size': len(other)}]
        return SourceBytes(bytes(other)+bytes(self), parts+self.parts)

def assemble_with_provenance(nasm,directory,name,defines,original_assemble,register):
    code=original_assemble(nasm,directory,name,*defines)
    if name!='game/close_runtime_streams':
        return register(name,defines,code)
    helper_defines=[];seen=[]
    for define in defines:
        changed=False
        for symbol,delta in [('CODE_BASE',9),('FUNCTION_25284',-9)]:
            prefix='-D'+symbol+'='
            if define.startswith(prefix):
                helper_defines.append(prefix+str(int(define[len(prefix):],0)+delta))
                seen.append(symbol);changed=True;break
        if not changed:helper_defines.append(define)
    if sorted(seen)!=['CODE_BASE','FUNCTION_25284']:
        raise ValueError('Shared close provenance requires unique entry/call definitions')
    entries=assemble_with_provenance(nasm,directory,'game/close_runtime_streams_entries',defines,original_assemble,register)
    helper=assemble_with_provenance(nasm,directory,'game/close_runtime_streams_body',tuple(helper_defines),original_assemble,register)
    if len(code)!=70 or len(entries)!=9 or len(helper)!=61 or entries+helper!=code:
        raise ValueError('Shared close source composition differs from complete reference context')
    return entries+helper


def append_source_piece(pieces,part,offset):
    piece=dict(part,offset=offset)
    if piece not in pieces:pieces.append(piece)


def canonicalize_port_reader_aliases(manifest):
    """Keep the full helper entry when two verified views cover the same bytes."""
    legacy='src/game/read_port.asm';canonical='src/game/read_port_byte.asm';removed=0
    assemblies=manifest['assemblies']
    for image in manifest['images']:
        old=[p for p in image['pieces'] if assemblies[p['assembly']]['source']==legacy]
        for piece in old:
            if piece['start']!=0 or piece['size']!=8 or assemblies[piece['assembly']]['size']!=8:
                raise ValueError('Legacy port reader alias must be a complete eight-byte view')
            matches=[p for p in image['pieces'] if assemblies[p['assembly']]['source']==canonical and
                     p['offset']==piece['offset'] and p['start']==0 and p['size']==8 and assemblies[p['assembly']]['size']==8]
            if len(matches)!=1:raise ValueError('Legacy port reader alias requires one identical complete canonical placement')
            image['pieces'].remove(piece);removed+=1
    return removed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('references', type=Path, help='pinned comparison oracles; never needed by build_game.py')
    parser.add_argument('--nasm', type=Path, required=True)
    parser.add_argument('--output', type=Path, default=v.ROOT/'tools/game_build_manifest.json')
    args = parser.parse_args()
    archive = args.references
    nasm = args.nasm.resolve(strict=True)
    images = {}
    for (version, name), digest in v.TARGETS.items():
        if name == '75.EXE':
            continue
        blob = (archive/version/name).read_bytes()
        prefix_size = parse(blob)[2]
        images[len(blob)] = {'version': version, 'program': name, 'size': len(blob),
                             'sha256': digest, 'prefix_size': prefix_size, 'pieces': []}
    assemblies = []
    assembly_ids = {}
    unattributed = []
    original_assemble, original_compare = v.assemble, v.compare

    def register(name, defines, code):
        key = (name, defines)
        if key not in assembly_ids:
            assembly_ids[key] = len(assemblies)
            assemblies.append({'source': 'src/'+name+'.asm', 'defines': list(defines), 'size': len(code)})
        return SourceBytes(code, [{'assembly': assembly_ids[key], 'start': 0, 'size': len(code)}])

    def assemble(nasm, directory, name, *defines):
        return assemble_with_provenance(nasm,directory,name,defines,original_assemble,register)

    def compare(blob, offset, expected, label):
        original_compare(blob, offset, expected, label)
        image = images.get(len(blob))
        if image is None or offset+len(expected) <= image['prefix_size'] or not expected:
            return
        if not isinstance(expected, SourceBytes):
            unattributed.append({'image': image['version']+'/'+image['program'], 'offset': offset,
                                 'size': len(expected), 'label': label,
                                 'sha256': hashlib.sha256(expected).hexdigest()})
            return
        cursor = offset
        for part in expected.parts:
            if part['size']:
                if part.get('unattributed'):
                    unattributed.append({'image': image['version']+'/'+image['program'], 'offset': cursor,
                                         'size': part['size'], 'label': label})
                else:
                    append_source_piece(image['pieces'],part,cursor)
            cursor += part['size']
        assert cursor == offset+len(expected)

    v.assemble, v.compare = assemble, compare
    v.verify(archive, nasm)
    if unattributed:
        raise ValueError('Comparisons without assembly-source provenance: '+repr(unattributed))
    launcher_pieces = []
    for name, offset in sorted(v.LAUNCHER_SPANS.items(), key=lambda item: item[1]):
        index = assembly_ids['launcher/'+name, ()]
        launcher_pieces.append({'assembly': index, 'start': 0, 'size': assemblies[index]['size'], 'offset': offset})
    images_list = list(images.values())+[{'version': 'shared', 'program': '75.EXE',
        'size': v.LAUNCHER_SIZE, 'sha256': v.LAUNCHER_HASH, 'prefix_size': 0, 'pieces': launcher_pieces}]
    result = {'format': 1, 'assemblies': assemblies, 'images': images_list}
    canonicalize_port_reader_aliases(result)
    args.output.write_text(json.dumps(result, indent=2)+'\n', encoding='utf-8', newline='\n')
    print('Recorded', len(assemblies), 'assembly invocations with complete source provenance')


if __name__=='__main__':main()
