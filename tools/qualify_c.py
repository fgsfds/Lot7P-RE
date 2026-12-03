"""Qualify complete C routines/constant arrays and their pinned LE tuples.

This is an analysis command. The source-only production build does not import it.
"""

import argparse
import hashlib
import json
from pathlib import Path

from build_c import REPLACEMENTS, compile_replacements, bind_replacement, Rel32Fragment, Abs32Fragment, Mixed32Fragment
from le import parse
from omf_leaf import FADE_TICK_TEMPLATE, FORMAT_PARSER_MODULE_TEMPLATE
from verify import ENGINE_HELPER_LAYOUTS, MAP_LOAD_LAYOUT, TARGETS, compare_fixups, COMMUNICATIONS_COPY_OFFSETS, RUNTIME_GLOBALS


def require_no_intersecting_fixups(pages, start, size):
    # le.parse accepts only source kind 7: each relocation writes a dword.
    # Target-record width (2/4) does not change that source operand width.
    for page_index, page in enumerate(pages):
        for source, _, _, _ in page:
            address = page_index * 4096 + source
            if address < start+size and address+4 > start:
                raise ValueError(f"LE relocation intersects C leaf at {address:#x}")


def qualify_data_object(reference, assembly, fragment, manifest):
    """Check complete manifest placements in the stored part of LE object 2."""
    entry = REPLACEMENTS[assembly]
    if entry.get("kind") != "data" or not isinstance(fragment, bytes) or not fragment:
        raise ValueError("LE data-object qualification requires a complete plain C data leaf")
    if manifest.get("format") != 1:
        raise ValueError("Unsupported source-build manifest format")
    results, seen = [], set()
    for image in manifest["images"]:
        placements = [(piece, manifest["assemblies"][piece["assembly"]])
                      for piece in image["pieces"]
                      if manifest["assemblies"][piece["assembly"]]["source"] == assembly]
        if not placements:
            continue
        version, name = image["version"], image["program"]
        expected = TARGETS[version, name]
        blob = (Path(reference) / version / name).read_bytes()
        if (hashlib.sha256(blob).hexdigest() != expected or
                image["sha256"] != expected or image["size"] != len(blob)):
            raise ValueError(f"Unpinned reference or manifest: {version}/{name}")
        layout, pages, data_at = parse(blob)
        data_start = data_at + layout.code_pages * 4096
        if layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096:
            raise ValueError("Unsupported stored LE data pages")
        stored_end = data_start + (layout.data_pages-1)*4096 + layout.final_page_size
        for piece, invocation in placements:
            if (invocation["size"] != len(fragment) or piece["start"] != 0 or
                    piece["size"] != len(fragment)):
                raise ValueError("C data qualification requires complete unsliced placements")
            offset = piece["offset"]
            if (type(offset) is not int or offset < data_start or
                    offset+len(fragment) > min(len(blob), data_start+layout.data_size, stored_end)):
                raise ValueError("C data placement lies outside the stored LE data object")
            key = version, name, offset
            if key in seen:
                raise ValueError("Duplicate C data placement")
            seen.add(key)
            if blob[offset:offset+len(fragment)] != fragment:
                raise ValueError(f"{version}/{name}: C data differs at {offset:#x}")
            start = offset-data_at
            compare_fixups(pages, start, len(fragment), {}, f"{version}/{name} C data")
            require_no_intersecting_fixups(pages, start, len(fragment))
            results.append(dict(source=assembly, version=version, program=name,
                                le_object=2, object_offset=offset-data_start,
                                page_offset=start, file_offset=offset,
                                size=len(fragment), kind="data",
                                sha256=hashlib.sha256(fragment).hexdigest(),
                                omf_rel32_targets=[], le_fixups=[]))
    if not results:
        raise ValueError("C data leaf has no complete manifest placements")
    return results


ERRNO_RUNTIME_ANCHORS={
    ('retail-1.00','LAART000.DAT'):'3567c1d25122e5e895bba0727d9cf809e5c2e060d67fc46de3563ebf833ceded',
    ('retail-1.00','LTART000.DAT'):'aa379d0fc5c068c0f9c5ffc25885fd60a285b0f9ec09d8f29821f743c94c325a',
    ('patched-1994-11-04','LAART000.DAT'):'ec1f64c156ac0a51dcb159f8f0bb24e21ca81e50354c7780a95ce16d28050991',
    ('patched-1994-11-04','LTART000.DAT'):'a72dda59bc3f541e4496dd5f72c8acf1159de3e10ac9eeb4a7a338955b0e6085'}


def runtime_errno_target(blob,manifest,version,name):
    """Resolve the BSS errno word from the independent complete startup constructor."""
    identity=TARGETS.get((version,name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest()!=identity:
        raise ValueError('Errno anchor requires a pinned reference')
    layout,pages,data_at=parse(blob)
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if manifest.get('format')!=1 or len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Errno startup manifest identity differs')
    placements=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']=='src/game/runtime_entry.asm']
    if len(placements)!=1:raise ValueError('Errno requires one complete startup placement')
    piece,entry=placements[0];start=layout.entry
    if (piece['start']!=0 or piece['size']!=721 or entry['size']!=721 or piece['offset']!=data_at+start
            or not 0<=start<=min(layout.code_size,len(blob)-data_at)-721):
        raise ValueError('Errno startup is sliced or outside CODE')
    raw=blob[data_at+start:data_at+start+721]
    if hashlib.sha256(raw).hexdigest()!=ERRNO_RUNTIME_ANCHORS.get((version,name)):
        raise ValueError('Complete errno startup anchor differs')
    if raw[494]!=0xb9 or raw[499]!=0xbf or raw[504:522]!=bytes.fromhex('2bcf8ad1c1e9022bc0f3ab8aca80e103f3aa'):
        raise ValueError('Errno BSS zeroing constructor differs')
    end=int.from_bytes(raw[495:499],'little');begin=int.from_bytes(raw[500:504],'little')
    expected={1:(2,end,4),6:(2,begin,2)}
    compare_fixups(pages,start+494,28,expected,'errno startup BSS constructor')
    require_expected_intersecting_fixups(pages,start+494,28,expected,unique=True)
    slot=end-39192
    if layout.data_pages<1 or not 1<=layout.final_page_size<=4096:raise ValueError('Invalid errno DATA pages')
    stored=(layout.data_pages-1)*4096+layout.final_page_size
    if (data_at+layout.code_pages*4096+stored>len(blob) or not 0<=stored<=begin<=slot<=end-4
            or end>layout.data_size or slot%4):raise ValueError('Errno word outside aligned zeroed BSS')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+slot,4)
    return slot


HEAP_TAIL_DATA_ANCHORS = {('patched-1994-11-04', 'LAART000.DAT'): {'src/game/engine_data.asm': [14576,
                                                                       976,
                                                                       'c1f9beaead654a0f8345b3eda6c56b4e846bb30ae10aa2b19e9d3460a1db4623'],
                                          'src/game/runtime_initialized_state.asm': [15552,
                                                                                     864,
                                                                                     '3783db1941bd1d1059b9323a5e8a4b7b00d40bee18029a25dd64c5f0bfa3d320'],
                                          'src/game/sound_driver_data.asm': [16416,
                                                                             2044,
                                                                             'ddf9657bd43482f26565c5d105adfcc2a1bc883d053117bb330ab1a6011d3258']},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/engine_data.asm': [14808,
                                                                       976,
                                                                       'c1f9beaead654a0f8345b3eda6c56b4e846bb30ae10aa2b19e9d3460a1db4623'],
                                          'src/game/runtime_initialized_state.asm': [15784,
                                                                                     864,
                                                                                     '7ff969c1ac11b3f78c8ac6baf0fa676e718fa7623fe2f3c8c3ce9b1dbc3848df'],
                                          'src/game/sound_driver_data.asm': [16648,
                                                                             2044,
                                                                             'ddf9657bd43482f26565c5d105adfcc2a1bc883d053117bb330ab1a6011d3258']},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/engine_data.asm': [6208,
                                                                976,
                                                                'c1f9beaead654a0f8345b3eda6c56b4e846bb30ae10aa2b19e9d3460a1db4623'],
                                   'src/game/runtime_initialized_state.asm': [7184,
                                                                              864,
                                                                              '085ce1e40a8424c216ab01bb1c33fe951e1cbb783e4903eea6b5aa0962284905'],
                                   'src/game/sound_driver_data.asm': [8048,
                                                                      2044,
                                                                      'ddf9657bd43482f26565c5d105adfcc2a1bc883d053117bb330ab1a6011d3258']},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/engine_data.asm': [6108,
                                                                976,
                                                                'c1f9beaead654a0f8345b3eda6c56b4e846bb30ae10aa2b19e9d3460a1db4623'],
                                   'src/game/runtime_initialized_state.asm': [7084,
                                                                              864,
                                                                              '1923cdbb58a814713828c1487f1c6930b09524a79cec0520916c7ebbae347af3'],
                                   'src/game/sound_driver_data.asm': [7948,
                                                                      2044,
                                                                      'ddf9657bd43482f26565c5d105adfcc2a1bc883d053117bb330ab1a6011d3258']}}

def heap_tail_targets(blob,manifest,version,name):
    """Resolve heap globals from three complete independent initialized DATA parents."""
    identity=TARGETS.get((version,name))
    anchors=HEAP_TAIL_DATA_ANCHORS.get((version,name))
    if blob is None or identity is None or anchors is None or hashlib.sha256(blob).hexdigest()!=identity:
        raise ValueError('Heap tail requires a pinned reference and DATA anchors')
    layout,pages,data_at=parse(blob)
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if (manifest.get('format')!=1 or len(images)!=1 or images[0]['sha256']!=identity
            or images[0]['size']!=len(blob)):
        raise ValueError('Heap-tail manifest identity differs')
    if layout.data_pages<1 or not 1<=layout.final_page_size<=4096:
        raise ValueError('Heap-tail stored DATA pages differ')
    stored=(layout.data_pages-1)*4096+layout.final_page_size
    data_start=data_at+layout.code_pages*4096
    if stored>layout.data_size or data_start+stored>len(blob):
        raise ValueError('Heap-tail DATA extent exceeds image')
    for source,(begin,size,digest) in anchors.items():
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces']
              if manifest['assemblies'][p['assembly']]['source']==source]
        if len(rows)!=1:raise ValueError('Missing unique complete heap DATA anchor')
        piece,entry=rows[0]
        if (piece['start']!=0 or piece['size']!=size or entry['size']!=size
                or not 0<=begin<=stored-size or piece['offset']!=data_start+begin
                or hashlib.sha256(blob[piece['offset']:piece['offset']+size]).hexdigest()!=digest):
            raise ValueError('Complete heap DATA parent differs')
    engine,engine_size,_=anchors['src/game/engine_data.asm']
    initialized,initialized_size,_=anchors['src/game/runtime_initialized_state.asm']
    sound,sound_size,_=anchors['src/game/sound_driver_data.asm']
    if (engine_size,initialized_size,sound_size)!=(976,864,2044) or engine+engine_size!=initialized or initialized+initialized_size!=sound:
        raise ValueError('Heap DATA parents or adjacency differ')
    head=engine+engine_size-16;last=initialized+24;program_break=sound+1988
    sentinel=initialized+20
    initial=b''.join(n.to_bytes(4,'little') for n in (sentinel,0,0xffffffff,0,0,0,sentinel,sentinel))
    if blob[data_start+initialized:data_start+initialized+32]!=initial:
        raise ValueError('Heap cursor/sentinel initialization differs')
    expected={offset:(2,sentinel,2) for offset in (0,24,28)}
    require_canonical_page_fixups(pages,layout.code_pages*4096+initialized,32,expected)
    for target in (head,last,program_break):
        if target%4 or not 0<=target<=min(stored,layout.data_size)-4:
            raise ValueError('Heap global is not an aligned stored DATA dword')
    for target in (head,program_break):
        if blob[data_start+target:data_start+target+4]!=bytes(4):
            raise ValueError('Heap head/program break initial value differs')
        require_no_intersecting_fixups(pages,layout.code_pages*4096+target,4)
    return {'HEAP_BLOCK_HEAD':head,'HEAP_LAST_REGION':last,'PROGRAM_BREAK':program_break}



RUNTIME_CALLBACK_CODE_ANCHORS = {('retail-1.00', 'LAART000.DAT'): {'format_floating_argument': [227460, 215, '727caa2e643d6cc1aeb34bf35795f6915bdb0d2439a230db5c333f61f0334325'], 'scan_floating_argument': [227743, 14, 'f9f4195ecd4e81e27f8111f709ff4e79a34b0a875b804413cc82017124082ce0']}, ('retail-1.00', 'LTART000.DAT'): {'format_floating_argument': [195428, 215, '727caa2e643d6cc1aeb34bf35795f6915bdb0d2439a230db5c333f61f0334325'], 'scan_floating_argument': [195711, 14, 'f9f4195ecd4e81e27f8111f709ff4e79a34b0a875b804413cc82017124082ce0']}, ('patched-1994-11-04', 'LAART000.DAT'): {'format_floating_argument': [227156, 215, '727caa2e643d6cc1aeb34bf35795f6915bdb0d2439a230db5c333f61f0334325'], 'scan_floating_argument': [227439, 14, 'f9f4195ecd4e81e27f8111f709ff4e79a34b0a875b804413cc82017124082ce0']}, ('patched-1994-11-04', 'LTART000.DAT'): {'format_floating_argument': [195396, 215, '727caa2e643d6cc1aeb34bf35795f6915bdb0d2439a230db5c333f61f0334325'], 'scan_floating_argument': [195679, 14, 'f9f4195ecd4e81e27f8111f709ff4e79a34b0a875b804413cc82017124082ce0']}}


def runtime_callback_init_targets(blob,manifest,version,name):
    """Anchor the two DATA slots and both complete CODE handlers independently."""
    identity=TARGETS.get((version,name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest()!=identity:
        raise ValueError('Runtime callbacks require a pinned reference')
    layout,pages,data_at=parse(blob)
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if manifest.get('format')!=1 or len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Runtime callback manifest identity differs')
    def locate(source,size):
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(rows)!=1:raise ValueError('Runtime callback anchor must have one placement')
        piece,entry=rows[0]
        if piece['start']!=0 or piece['size']!=size or entry['size']!=size:
            raise ValueError('Runtime callback anchor must be complete and unsliced')
        return piece['offset']
    begin,size,digest=VOICE_INIT_DATA_ANCHORS[version,name]
    parent=locate('src/game/runtime_voice_music_fpu_data.asm',size)
    if layout.data_pages<1 or not 1<=layout.final_page_size<=4096:raise ValueError('Invalid callback DATA pages')
    stored=(layout.data_pages-1)*4096+layout.final_page_size
    data_start=data_at+layout.code_pages*4096
    if (stored>layout.data_size or data_start+stored>len(blob) or begin<0 or begin+size>stored
            or parent!=data_start+begin or hashlib.sha256(blob[parent:parent+size]).hexdigest()!=digest):
        raise ValueError('Complete callback DATA parent differs or exceeds stored DATA')
    if (begin+24)%4 or begin+32>0x10000:raise ValueError('Callback pointer slots are unaligned or exceed target width')
    old={i:(1,int.from_bytes(blob[parent+24+i:parent+28+i],'little'),4) for i in (0,4)}
    require_canonical_page_fixups(pages,layout.code_pages*4096+begin+24,8,old)
    targets={'FLOAT_OUTPUT_CALLBACK':(2,begin+24,2),'FLOAT_INPUT_CALLBACK':(2,begin+28,2)}
    for source,define in [('format_floating_argument','FLOAT_OUTPUT_HANDLER'),('scan_floating_argument','FLOAT_INPUT_HANDLER')]:
        start,length,digest=RUNTIME_CALLBACK_CODE_ANCHORS[version,name][source]
        at=locate('src/game/'+source+'.asm',length)
        if (not 0<=start<=layout.code_size-length or at!=data_at+start or at+length>len(blob)
                or hashlib.sha256(blob[at:at+length]).hexdigest()!=digest):
            raise ValueError('Complete callback CODE handler differs or exceeds CODE')
        require_no_intersecting_fixups(pages,start,length)
        targets[define]=(1,start,4)
    scanner=REPLACEMENTS.get('src/game/scan_floating_argument.asm')
    if (not scanner or scanner['symbol']!='lot7p_scan_floating_argument_' or scanner['size']!=14
            or scanner.get('kind','code')!='code' or scanner.get('le_object',1)!=1):
        raise ValueError('Runtime input callback C contract differs')
    return targets



EXIT_CALLBACK_ANCHORS = {('retail-1.00', 'LAART000.DAT'): [187490, 996508, 7184, '085ce1e40a8424c216ab01bb1c33fe951e1cbb783e4903eea6b5aa0962284905'], ('retail-1.00', 'LTART000.DAT'): [155458, 998188, 7084, '1923cdbb58a814713828c1487f1c6930b09524a79cec0520916c7ebbae347af3'], ('patched-1994-11-04', 'LAART000.DAT'): [187186, 1006508, 15552, '3783db1941bd1d1059b9323a5e8a4b7b00d40bee18029a25dd64c5f0bfa3d320'], ('patched-1994-11-04', 'LTART000.DAT'): [155426, 1006936, 15784, '7ff969c1ac11b3f78c8ac6baf0fa676e718fa7623fe2f3c8c3ce9b1dbc3848df']}
EXIT_DISPATCH_TEMPLATE=bytes.fromhex('53528b1d0000000089dac7050000000020000000c1e20285d2740e83ea048b82000000004bffd0ebee5a5bc3')


def exit_callback_targets(blob,manifest,version,name):
    """Anchor registration's stored dispatcher slot and zero-initialized BSS state."""
    identity=TARGETS.get((version,name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest()!=identity:
        raise ValueError('Exit callbacks require a pinned reference')
    layout,pages,data_at=parse(blob)
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if manifest.get('format')!=1 or len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Exit callback manifest identity differs')
    def locate(source,size):
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(rows)!=1:raise ValueError('Exit callback anchor must have one placement')
        piece,entry=rows[0]
        if piece['start']!=0 or piece['size']!=size or entry['size']!=size:raise ValueError('Exit callback anchor is sliced')
        return piece['offset']
    start,count,parent_base,parent_digest=EXIT_CALLBACK_ANCHORS[version,name]
    table=count+4
    if (locate('src/game/shared_library_2dc62.asm',44)!=data_at+start
            or locate('src/game/shared_library_2dc8e.asm',50)!=data_at+start+44
            or not 0<=start<=min(layout.code_size,len(blob)-data_at)-94):
        raise ValueError('Exit dispatcher/registration context is not complete and adjacent')
    code=bytearray(EXIT_DISPATCH_TEMPLATE)
    code[4:8]=code[12:16]=count.to_bytes(4,'little');code[32:36]=table.to_bytes(4,'little')
    if blob[data_at+start:data_at+start+44]!=code:raise ValueError('Complete exit dispatcher differs')
    require_canonical_page_fixups(pages,start,44,{4:(2,count,4),12:(2,count,4),32:(2,table,4)})
    runtime_errno_target(blob,manifest,version,name) # Full startup hash and BSS-zeroing contract.
    boot=data_at+layout.entry
    end=int.from_bytes(blob[boot+495:boot+499],'little');begin=int.from_bytes(blob[boot+500:boot+504],'little')
    require_canonical_page_fixups(pages,layout.entry+494,28,{1:(2,end,4),6:(2,begin,2)})
    if count%4 or not begin<=count<table+128<=end<=layout.data_size:
        raise ValueError('Exit count/32-entry table exceed aligned zeroed BSS')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+count,132)
    # All direct relocated references into this BSS state belong to these two routines.
    expected_refs=[(start+o,count,4) for o in (4,12,57,66,72)]+[(start+o,table,4) for o in (32,79)]
    actual_refs=[(i*4096+source,target,width) for i,page in enumerate(pages) for source,obj,target,width in page if obj==2 and count<=target<table+128]
    if sorted(actual_refs)!=sorted(expected_refs):raise ValueError('Exit count/table have unexpected relocated aliases')
    parent=locate('src/game/runtime_initialized_state.asm',864)
    if layout.data_pages<1 or not 1<=layout.final_page_size<=4096:raise ValueError('Invalid exit callback DATA pages')
    stored=(layout.data_pages-1)*4096+layout.final_page_size;data_start=data_at+layout.code_pages*4096
    if (stored>layout.data_size or data_start+stored>len(blob) or parent_base<0 or parent_base+864>stored
            or parent!=data_start+parent_base or hashlib.sha256(blob[parent:parent+864]).hexdigest()!=parent_digest):
        raise ValueError('Complete exit dispatcher DATA parent differs')
    slot=parent_base+32
    if slot%4 or slot>0xffff:raise ValueError('Exit dispatcher slot exceeds aligned target width')
    initial=int.from_bytes(blob[parent+32:parent+36],'little')
    if initial>=layout.code_size:raise ValueError('Initial exit dispatcher is outside CODE')
    require_canonical_page_fixups(pages,layout.code_pages*4096+slot,4,{0:(1,initial,4)})
    from omf_leaf import EXIT_REGISTER_TEMPLATE
    registration=bytearray(EXIT_REGISTER_TEMPLATE)
    for site,target in ((3,slot),(7,start),(13,count),(22,count),(28,count),(35,table)):
        registration[site:site+4]=target.to_bytes(4,'little')
    if blob[data_at+start+44:data_at+start+94]!=registration:
        raise ValueError('Complete exit registrar state transition differs')
    require_canonical_page_fixups(pages,start+44,50,{3:(2,slot,2),7:(1,start,4),13:(2,count,4),22:(2,count,4),28:(2,count,4),35:(2,table,4)})
    return {'STATE_1C30':(2,slot,2),'CODE_2DC62':(1,start,4),'STATE_F349C':(2,count,4),'STATE_F34A0':(2,table,4)}


def heap_growth_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import HEAP_GROWTH_TEMPLATE,HEAP_GROWTH_BINDING,HEAP_GROWTH_PUBLIC
    entry=REPLACEMENTS['src/game/initialize_heap_growth.asm']
    if (entry.get('symbol')!=HEAP_GROWTH_PUBLIC or entry.get('size')!=11 or entry.get('kind','code')!='code' or
            entry.get('entry_offset',0)!=0 or entry.get('data_ranges',[])!=[]):
        raise ValueError('Wrong complete heap-growth code attribution')
    fields=[dict(symbol='HEAP_GROW_SIZE',target=2,width=2,delta=None,sites=[2])]
    if (type(fragment) is not Abs32Fragment or fragment.data!=HEAP_GROWTH_TEMPLATE or fragment.bindings!=(HEAP_GROWTH_BINDING,) or
            row['source']!='initialize_heap_growth' or row['size']!=11 or edition.get('size',11)!=11 or
            edition.get('fields',row['fields'])!=fields or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete heap-growth initializer')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    if manifest.get('format')!=1:raise ValueError('Wrong heap-growth manifest format')
    state=dma_validator_targets(blob,manifest,version,name)
    layout,pages,data_at=parse(blob);data_start=data_at+layout.code_pages*4096
    stored=(layout.data_pages-1)*4096+layout.final_page_size;target=state['DMA_ERROR']-4
    if (target%4 or not 0<=target<=min(stored,layout.data_size,0x10000)-4 or
            blob[data_start+target:data_start+target+4]!=(16).to_bytes(4,'little')):
        raise ValueError('Heap-growth slot is not the aligned initialized dword before DMA error')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+target,4)
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if len(images)!=1:raise ValueError('Heap-growth requires unique image')
    matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']=='src/game/initialize_heap_growth.asm']
    if len(matches)!=1:raise ValueError('Heap-growth requires unique placement')
    p,a=matches[0]
    if p['start']!=0 or p['size']!=11 or a['size']!=11 or p['offset']!=data_at+start or not 0<=start<=min(layout.code_size,len(blob)-data_at)-11:
        raise ValueError('Heap-growth placement is sliced, displaced or outside CODE')
    if edition.get('values',{}).get('HEAP_GROW_SIZE')!=target or ('HEAP_GROW_SIZE' in defines and defines['HEAP_GROW_SIZE']!=target):
        raise ValueError('Wrong independently anchored heap-growth target')
    defines['HEAP_GROW_SIZE']=target;expected={2:(2,target,2)}
    require_canonical_page_fixups(pages,start,11,expected)
    b=HEAP_GROWTH_BINDING
    return expected,[dict(offset=2,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=2)]


def absolute_leaf_targets(fragment, row, edition, mapping, start, version, name, defines, blob=None):
    """Resolve the observed CS alphabet load and require its exact LE declaration."""
    if row.get('source') in ('available_stack_bytes','voice_operation_30140'):
        return runtime_small_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source') in ('voice_support_35be8','voice_support_35bfb'):
        return voice_critical_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='initialize_heap_growth':
        return heap_growth_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='shared_library_2dc62':
        from omf_leaf import EXIT_DISPATCH_BINDINGS,EXIT_DISPATCH_C_TEMPLATE
        if fragment.bindings!=EXIT_DISPATCH_BINDINGS or fragment.data!=EXIT_DISPATCH_C_TEMPLATE:
            raise ValueError('Wrong complete exit-dispatch fragment')
        manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
        targets=exit_callback_targets(blob,manifest,version,name)
        fields=[dict(symbol='STATE_F349C',target=2,width=4,delta=None,sites=[4,12]),dict(symbol='STATE_F34A0',target=2,width=4,delta=None,sites=[32])]
        if edition.get('fields',row['fields'])!=fields:raise ValueError('Exit dispatch LE roles differ')
        expected={};absolute=[]
        for binding in fragment.bindings:
            obj,target,width=targets[binding.define]
            if (obj,width)!=(2,4) or edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):
                raise ValueError('Exit dispatch definition differs from independent state anchor')
            defines[binding.define]=target;expected[binding.offset]=(obj,target,width)
            absolute.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=obj,target_offset=target,record_width=width))
        return expected,absolute
    if row.get('source')=='shared_library_2dc8e':
        from omf_leaf import EXIT_REGISTER_BINDINGS,EXIT_REGISTER_TEMPLATE
        if fragment.bindings!=EXIT_REGISTER_BINDINGS or fragment.data!=EXIT_REGISTER_TEMPLATE:
            raise ValueError('Wrong complete exit-registration fragment')
        manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
        targets=exit_callback_targets(blob,manifest,version,name)
        expected={};absolute=[];fields={}
        for binding in fragment.bindings:
            obj,target,width=targets[binding.define]
            field=fields.setdefault(binding.define,dict(symbol=binding.define,target=obj,width=width,delta=target-start if obj==1 else None,sites=[]))
            field['sites'].append(binding.offset)
            if ((obj==2 and edition.get('values',{}).get(binding.define)!=target)
                    or (binding.define in defines and defines[binding.define]!=target)):
                raise ValueError('Exit registration definition differs from independent anchor')
            defines[binding.define]=target;expected[binding.offset]=(obj,target,width)
            absolute.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=obj,target_offset=target,record_width=width))
        if edition.get('fields',row['fields'])!=list(fields.values()):raise ValueError('Exit registration LE roles differ')
        return expected,absolute
    if row.get('source')=='initialize_runtime_callbacks':
        from omf_leaf import RUNTIME_CALLBACK_INIT_BINDINGS,RUNTIME_CALLBACK_INIT_TEMPLATE
        if fragment.bindings!=RUNTIME_CALLBACK_INIT_BINDINGS or fragment.data!=RUNTIME_CALLBACK_INIT_TEMPLATE:
            raise ValueError('Wrong complete runtime callback initializer')
        manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
        targets=runtime_callback_init_targets(blob,manifest,version,name)
        expected={};absolute=[];fields=[]
        for binding in fragment.bindings:
            obj,target,width=targets[binding.define]
            fields.append(dict(symbol=binding.define,target=obj,width=width,delta=target-start if obj==1 else None,sites=[binding.offset]))
            if ((obj==2 and edition.get('values',{}).get(binding.define)!=target)
                    or (binding.define in defines and defines[binding.define]!=target)):
                raise ValueError('Runtime callback initializer definition differs from independent anchor')
            defines[binding.define]=target;expected[binding.offset]=(obj,target,width)
            absolute.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=obj,target_offset=target,record_width=width))
        if edition.get('fields',row['fields'])!=fields:raise ValueError('Runtime callback LE roles differ')
        return expected,absolute
    if row.get('source')=='heap_tail_size':
        from omf_leaf import HEAP_TAIL_BINDINGS,HEAP_TAIL_TEMPLATE
        if fragment.bindings!=HEAP_TAIL_BINDINGS or fragment.data!=HEAP_TAIL_TEMPLATE:
            raise ValueError('Wrong complete heap-tail fragment')
        manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
        targets=heap_tail_targets(blob,manifest,version,name)
        fields=[dict(symbol=b.define,target=2,width=2,delta=None,sites=[b.offset]) for b in fragment.bindings]
        if edition.get('fields',row['fields'])!=fields:
            raise ValueError('Heap-tail DATA relocation roles differ')
        expected={};absolute=[]
        for binding in fragment.bindings:
            target=targets[binding.define]
            if (edition.get('values',{}).get(binding.define)!=target
                    or (binding.define in defines and defines[binding.define]!=target)):
                raise ValueError('Heap-tail definition differs from independent DATA parent')
            defines[binding.define]=target;expected[binding.offset]=(2,target,2)
            absolute.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,
                                 target_object=2,target_offset=target,record_width=2))
        return expected,absolute

    binding, = fragment.bindings
    if binding.offset==1:
        from omf_leaf import ERRNO_ADDRESS_BINDING
        if fragment.bindings!=(ERRNO_ADDRESS_BINDING,) or row.get('source')!='errno_address':
            raise ValueError('Wrong errno getter role')
        manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
        slot=runtime_errno_target(blob,manifest,version,name)
        if (edition.get('fields',row['fields'])!=[dict(symbol='ERRNO_VALUE',target=2,width=4,delta=None,sites=[1])]
                or edition.get('values',{}).get('ERRNO_VALUE')!=slot
                or ('ERRNO_VALUE' in defines and defines['ERRNO_VALUE']!=slot)):
            raise ValueError('Errno getter differs from independently anchored DATA word')
        defines['ERRNO_VALUE']=slot
        return {1:(2,slot,4)},[dict(offset=1,symbol=binding.symbol,target_source=binding.target_source,target_object=2,target_offset=slot,record_width=4)]
    if binding.offset == 2:
        if (binding.symbol, binding.define, binding.target_source) != (
                "_lot7p_music_fade_task", "MUSIC_FADE_TASK", "src/game/cancel_music_fade.asm"):
            raise ValueError("Fade predicate requires its canonical task-pointer anchor")
        slot = fade_task_target(blob, version, name)
        fields = edition.get("fields", row["fields"])
        if fields != [dict(symbol="MUSIC_FADE_TASK", target=2, width=2, delta=None, sites=[2])]:
            raise ValueError("Fade predicate LE field differs")
        if edition.get("values", {}).get("MUSIC_FADE_TASK") != slot:
            raise ValueError("Fade predicate differs from independent cancel-task anchor")
        if binding.define in defines and defines[binding.define] != slot:
            raise ValueError("Conflicting fade task definition")
        defines[binding.define] = slot
        return {2: (2, slot, 2)}, [dict(offset=2, symbol=binding.symbol,
            target_source=binding.target_source, target_object=2,
            target_offset=slot, record_width=2)]
    targets = [item for item in ENGINE_HELPER_LAYOUTS
               if item["source"] == Path(binding.target_source).stem]
    if len(targets) != 1:
        raise ValueError("Unknown or ambiguous C absolute target")
    target_row = targets[0]
    editions = [item for item in target_row["editions"]
                if (item["version"], item["name"]) == (version, name)]
    target_entry = REPLACEMENTS.get(binding.target_source)
    if (len(editions) != 1 or target_row["fields"] or target_row["size"] != 37 or
            not target_entry or target_entry.get("kind") != "data" or
            target_entry.get("le_object", 1) != 1 or target_entry["symbol"] != binding.symbol):
        raise ValueError("Absolute lookup must select the qualified code-object digit alphabet")
    if editions[0].get("size", target_row["size"]) != 37 or editions[0].get("fields"):
        raise ValueError("Unsupported absolute target edition layout")
    target = (mapping[0] + mapping[3] - 0x40c4 + target_row["offset"] +
              editions[0].get("offset_delta", 0))
    fields = edition.get("fields", row["fields"])
    expected_field = dict(symbol=binding.define, target=1, width=4,
                          delta=target-start, sites=[binding.offset])
    if fields != [expected_field]:
        raise ValueError("Absolute target differs from the complete declared LE field")
    if binding.define in defines and defines[binding.define] != target:
        raise ValueError("Conflicting C absolute target definition")
    defines[binding.define] = target
    expected = {binding.offset: (1, target, 4)}
    evidence = [dict(offset=binding.offset, symbol=binding.symbol,
                     target_source=binding.target_source, target_object=1,
                     target_offset=target, record_width=4)]
    return expected, evidence


FADE_TICK_FIELDS = [dict(symbol=symbol, target=2, width=width, delta=delta, sites=sites)
    for symbol,width,delta,sites in (
        ('FADE_STEP',4,4596,[8]), ('FADE_ACCUMULATOR',4,4652,[14,28]),
        ('FADE_TICKS_REMAINING',4,4644,[22,77]), ('FADE_TARGET',4,4592,[37]),
        ('MUSIC_FADE_TASK',2,None,[55]), ('FADE_LAST_VALUE',4,4648,[63,86]))]


def fade_tick_pointer_target(blob, version, name, *, return_state=False):
    """Resolve cancellation's pointer from the complete independent tick callback."""
    if blob is None or hashlib.sha256(blob).hexdigest() != TARGETS.get((version, name)):
        raise ValueError('Fade tick requires a pinned reference')
    rows = [r for r in ENGINE_HELPER_LAYOUTS if r['source'] == 'music_fade_tick']
    if len(rows) != 1 or rows[0]['size'] != 104:
        raise ValueError('Missing unique complete fade-tick anchor')
    row = rows[0]
    editions = [e for e in row['editions'] if (e['version'],e['name']) == (version,name)]
    if len(editions) != 1:
        raise ValueError('Missing unique fade-tick edition')
    edition = editions[0]
    if (edition.get('size',row['size']) != 104 or
            edition.get('fields',row['fields']) != FADE_TICK_FIELDS):
        raise ValueError('Fade-tick complete fields differ')
    slot = edition.get('values',{}).get('MUSIC_FADE_TASK')
    layout,pages,data_at = parse(blob)
    if type(slot) is not int or slot%4 or not 0 <= slot <= 0xffff or slot+4 > layout.data_size:
        raise ValueError('Fade-tick pointer outside aligned DATA')
    mapping = MAP_LOAD_LAYOUT[version,name]
    start = mapping[0]+mapping[3]-0x40c4+row['offset']+edition.get('offset_delta',0)
    if not 0 <= start <= min(layout.code_size,len(blob)-data_at)-104:
        raise ValueError('Fade-tick anchor outside CODE')
    code = bytearray(FADE_TICK_TEMPLATE);expected = {}
    for field in FADE_TICK_FIELDS:
        target = slot if field['delta'] is None else mapping[6]+field['delta']
        if target < 0 or target+4 > layout.data_size:
            raise ValueError('Fade-tick state field outside DATA')
        for site in field['sites']:
            code[site:site+4] = target.to_bytes(4,'little')
            expected[site] = (2,target,field['width'])
    for symbol,sites in (('SET_MUSIC_CONTROL',(42,91)),('REMOVE_TASK',(49,))):
        target = edition.get('calls',{}).get(symbol)
        if type(target) is not int:
            raise ValueError('Missing fade-tick callback call')
        for site in sites:
            code[site:site+4] = (target-site-4).to_bytes(4,'little',signed=True)
    if blob[data_at+start:data_at+start+104] != code:
        raise ValueError('Complete fade-tick anchor bytes differ')
    compare_fixups(pages,start,104,expected,'fade-tick anchor')
    require_expected_intersecting_fixups(pages,start,104,expected,unique=True)
    if layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096:
        raise ValueError('Invalid fade-tick DATA pages')
    stored = (layout.data_pages-1)*4096+layout.final_page_size
    base = data_at+layout.code_pages*4096
    if stored > layout.data_size or base+stored > len(blob):
        raise ValueError('Invalid fade-tick DATA extent')
    if slot < stored and (slot+4 > stored or blob[base+slot:base+slot+4] != bytes(4)):
        raise ValueError('Fade-tick task initial pointer differs')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+slot,4)
    if return_state:
        return {f['symbol']:(mapping[6]+f['delta'],f['width'])
                for f in FADE_TICK_FIELDS if f['delta'] is not None}
    return slot


def fade_task_target(blob, version, name):
    """Identify the pointer through both accesses in the complete cancel writer."""
    if blob is None or hashlib.sha256(blob).hexdigest() != TARGETS.get((version, name)):
        raise ValueError("Fade anchor requires a pinned reference")
    anchors = [r for r in ENGINE_HELPER_LAYOUTS if r["source"] == "cancel_music_fade"]
    if len(anchors) != 1 or anchors[0]["size"] != 30:
        raise ValueError("Missing unique complete fade-cancel anchor")
    row = anchors[0]
    editions = [e for e in row["editions"] if (e["version"], e["name"]) == (version, name)]
    if len(editions) != 1:
        raise ValueError("Missing unique fade-cancel edition")
    edition = editions[0]
    if edition.get("fields", row["fields"]) != [dict(symbol="MUSIC_FADE_TASK", target=2,
                                                       width=2, delta=None, sites=[4, 23])]:
        raise ValueError("Fade-cancel anchor fields differ")
    slot = edition.get("values", {}).get("MUSIC_FADE_TASK")
    layout, pages, data_at = parse(blob)
    if type(slot) is not int or slot % 4 or not 0 <= slot <= 0xffff or slot+4 > layout.data_size:
        raise ValueError("Fade task slot is not a complete aligned DATA pointer")
    mapping = MAP_LOAD_LAYOUT[version, name]
    start = mapping[0]+mapping[3]-0x40c4+row["offset"]+edition.get("offset_delta", 0)
    if start < 0 or start+30 > layout.code_size or data_at+start+30 > len(blob):
        raise ValueError("Fade-cancel anchor outside CODE")
    raw = bytearray.fromhex("53528b150000000085d2740f89d031dbe800000000891d000000005a5bc3")
    raw[4:8] = raw[23:27] = slot.to_bytes(4, "little")
    call = edition.get("calls", {}).get("REMOVE_TASK")
    if type(call) is not int:
        raise ValueError("Missing fade-cancel task-removal call")
    raw[17:21] = (call-21).to_bytes(4, "little", signed=True)
    if blob[data_at+start:data_at+start+30] != raw:
        raise ValueError("Complete fade-cancel anchor bytes differ")
    expected = {4: (2, slot, 2), 23: (2, slot, 2)}
    compare_fixups(pages, start, 30, expected, "fade-cancel anchor")
    require_expected_intersecting_fixups(pages, start, 30, expected, unique=True)
    stored = (layout.data_pages-1)*4096+layout.final_page_size
    if stored > layout.data_size or data_at+layout.code_pages*4096+stored > len(blob):
        raise ValueError("Invalid fade DATA extent")
    if slot < stored:
        address = data_at+layout.code_pages*4096+slot
        if slot+4 > stored or blob[address:address+4] != bytes(4):
            raise ValueError("Fade task initial pointer differs")
    require_no_intersecting_fixups(pages, layout.code_pages*4096+slot, 4)
    return slot


MIXED_ASSEMBLY_TARGETS = {
    "src/game/runtime_platform_36ea4.asm": "lot7p_runtime_platform_36ea4_",
    "src/game/runtime_platform_37378.asm": "lot7p_runtime_platform_37378_",
    "src/game/create_task.asm": "lot7p_create_task_",
    "src/game/activate_tasks.asm": "lot7p_activate_tasks_",
    "src/game/remove_task.asm": "lot7p_remove_task_",
    "src/game/shared_library_2e08d.asm": "lot7p_format_parse_flags_",
    "src/game/close_handle.asm": "lot7p_close_handle_",
    "src/game/release_memory.asm": "lot7p_release_memory_",
    "src/game/shared_library_2dda3.asm": "lot7p_temp_name_seed_",
    "src/game/write_handle.asm": "lot7p_write_handle_",
    "src/game/shared_library_2e64e.asm": "lot7p_write_text_byte_",
    "src/game/copy_bytes.asm": "lot7p_copy_bytes_",
    "src/game/raw_write_handle.asm": "lot7p_raw_write_handle_",
    "src/game/seek_handle.asm": "lot7p_seek_handle_",
    "src/game/errno_address.asm": "lot7p_errno_address_",
    "src/game/read_console_input.asm": "lot7p_read_console_input_",
    "src/game/read_stream_handle.asm": "lot7p_read_stream_handle_",
    "src/game/allocate_memory.asm": "lot7p_allocate_memory_",
    "src/game/is_terminal.asm": "lot7p_is_terminal_",
    "src/game/tell_handle.asm": "lot7p_tell_handle_",
    "src/game/open_shared_handle.asm": "lot7p_open_shared_handle_",
    "src/game/allocate_stream_buffer.asm": "lot7p_allocate_stream_buffer_",
    "src/game/shared_library_2ddae.asm": "lot7p_format_output_",
    "src/game/scan_formatted_input.asm": "lot7p_scan_formatted_input_",
    "src/game/shared_library_2ddae.asm": "lot7p_format_output_",
}


def printf_stream_target(blob, manifest, version, name):
    """Resolve the packed stdout record from its tracked data-source placement."""
    if manifest.get("format") != 1:
        raise ValueError("Unsupported stream manifest format")
    images = [image for image in manifest["images"]
              if (image["version"], image["program"]) == (version, name)]
    if len(images) != 1 or images[0]["sha256"] != hashlib.sha256(blob).hexdigest():
        raise ValueError("Stream manifest identity differs from reference")
    placements = [piece for piece in images[0]["pieces"]
                  if manifest["assemblies"][piece["assembly"]]["source"] ==
                  "src/game/runtime_initialized_state.asm" and
                  piece["start"] <= 142 and 168 <= piece["start"]+piece["size"]]
    if len(placements) != 1:
        raise ValueError("Expected one complete stdout source placement")
    piece = placements[0]
    layout, pages, data_at = parse(blob)
    data_start = data_at+layout.code_pages*4096
    address = piece["offset"]+142-piece["start"]
    stored_end = data_start+(layout.data_pages-1)*4096+layout.final_page_size
    if (layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096 or
            address < data_start or address+26 > min(len(blob), data_start+layout.data_size, stored_end)):
        raise ValueError("Stdout record lies outside stored data object")
    expected = bytes.fromhex("0000000000000000000000000200000001000000000000000000")
    if blob[address:address+26] != expected:
        raise ValueError("Stdout record bytes differ from declared layout")
    require_no_intersecting_fixups(pages, address-data_at, 26)
    return address-data_start


def runtime_stream_global_targets(blob, manifest, version, name):
    """Resolve the stored mode word and BSS list head through independent data anchors."""
    identity = TARGETS.get((version, name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest() != identity:
        raise ValueError("Stream global targets require a pinned reference")
    if manifest.get("format") != 1:
        raise ValueError("Unsupported stream-global manifest")
    images = [image for image in manifest["images"]
              if (image["version"], image["program"]) == (version, name)]
    if len(images) != 1 or images[0]["sha256"] != identity or images[0]["size"] != len(blob):
        raise ValueError("Stream-global manifest identity differs")
    placements = [piece for piece in images[0]["pieces"]
                  if manifest["assemblies"][piece["assembly"]]["source"] ==
                  "src/game/runtime_initialized_state.asm" and
                  piece["start"] <= 637 and 645 <= piece["start"]+piece["size"]]
    if len(placements) != 1:
        raise ValueError("Expected one complete stream-global anchor placement")
    piece = placements[0]
    layout, pages, data_at = parse(blob)
    if layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096:
        raise ValueError("Invalid stored DATA extent for stream globals")
    stored_size = (layout.data_pages-1)*4096+layout.final_page_size
    data_start = data_at+layout.code_pages*4096
    address = piece["offset"]+637-piece["start"]
    if (stored_size > layout.data_size or data_start+stored_size > len(blob) or
            address < data_start or address+8 > data_start+stored_size):
        raise ValueError("Stream-global anchors lie outside stored DATA")
    if blob[address:address+4] != bytes.fromhex("00010000"):
        raise ValueError("Default stream translation word differs")
    require_no_intersecting_fixups(pages, address-data_at, 4)
    head = int.from_bytes(blob[address+4:address+8], "little")
    expected = {0:(2, head, 4)}
    compare_fixups(pages, address+4-data_at, 4, expected, "stream-list anchor")
    require_expected_intersecting_fixups(pages, address+4-data_at, 4, expected, unique=True)
    if head < stored_size or head+4 > layout.data_size:
        raise ValueError("Stream-list slot is not a complete BSS word")
    require_no_intersecting_fixups(pages, layout.code_pages*4096+head, 4)
    mode = address-data_start
    if mode > 0xffff:
        raise ValueError("Mode-word target exceeds its qualified 16-bit record width")
    return {"DEFAULT_STREAM_TRANSLATION":(mode, 2), "STREAM_LIST":(head, 4)}


def runtime_standard_stream_targets(blob, manifest, version, name):
    """Resolve both ends of the twenty-slot array from its complete stored layout."""
    globals_ = runtime_stream_global_targets(blob, manifest, version, name)
    image = next(image for image in manifest["images"]
                 if (image["version"], image["program"]) == (version, name))
    pieces = [piece for piece in image["pieces"]
              if manifest["assemblies"][piece["assembly"]]["source"] ==
              "src/game/runtime_initialized_state.asm" and
              piece["start"] <= 116 and 637 <= piece["start"]+piece["size"]]
    if len(pieces) != 1:
        raise ValueError("Expected one complete standard-stream array placement")
    layout, pages, data_at = parse(blob)
    data_start = data_at+layout.code_pages*4096
    stored_size = (layout.data_pages-1)*4096+layout.final_page_size
    piece = pieces[0]
    address = piece["offset"]+116-piece["start"]
    if address < data_start or address+521 > min(len(blob), data_start+stored_size,
                                                data_start+layout.data_size):
        raise ValueError("Standard-stream array lies outside stored DATA")
    records = b"".join(b"".join(value.to_bytes(4, "little") for value in
                       (0, 0, 0, flags, handle, 0))+bytes(2)
                       for handle, flags in enumerate((1, 2, 2, 3, 2)))+bytes(390)
    if blob[address:address+521] != records+b"a":
        raise ValueError("Standard-stream array or its end marker differs")
    require_no_intersecting_fixups(pages, address-data_at, 521)
    begin, end = address-data_start, address-data_start+520
    if end+1 != globals_["DEFAULT_STREAM_TRANSLATION"][0] or end > 0xffff:
        raise ValueError("Standard-stream bounds disagree with their mode-word anchor or record width")
    return {"STANDARD_STREAMS":(begin, 2), "STANDARD_STREAMS_END":(end, 2)}


def runtime_handle_targets(blob, manifest, version, name):
    """Resolve the mutable count/pointer from the complete stored initial table."""
    identity = TARGETS.get((version, name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest() != identity:
        raise ValueError("Handle targets require a pinned reference")
    images = [image for image in manifest["images"]
              if (image["version"], image["program"]) == (version, name)]
    if (manifest.get("format") != 1 or len(images) != 1 or
            images[0]["sha256"] != identity or images[0]["size"] != len(blob)):
        raise ValueError("Handle manifest identity differs")
    pieces = [piece for piece in images[0]["pieces"]
              if manifest["assemblies"][piece["assembly"]]["source"] ==
              "src/game/runtime_file_and_opl_data.asm" and
              piece["start"] <= 28 and 116 <= piece["start"]+piece["size"]]
    if len(pieces) != 1:
        raise ValueError("Expected one complete initialized handle-table placement")
    layout, pages, data_at = parse(blob)
    if layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096:
        raise ValueError("Invalid stored handle DATA extent")
    data_start = data_at+layout.code_pages*4096
    stored_size = (layout.data_pages-1)*4096+layout.final_page_size
    piece = pieces[0]
    address = piece["offset"]+28-piece["start"]
    if (stored_size > layout.data_size or data_start+stored_size > len(blob) or
            address < data_start or address+88 > data_start+stored_size):
        raise ValueError("Initial handle-table fields lie outside stored DATA")
    initial = b"".join(value.to_bytes(4, "little") for value in (20, 1, 2, 2, 3, 2))+bytes(60)
    if blob[address:address+84] != initial:
        raise ValueError("Initial handle count/table differs")
    require_no_intersecting_fixups(pages, address-data_at, 84)
    count, table, pointer = address-data_start, address+4-data_start, address+84-data_start
    if count % 4 or pointer > 0xffff:
        raise ValueError("Handle fields must be aligned and fit 16-bit target records")
    if int.from_bytes(blob[address+84:address+88], "little") != table:
        raise ValueError("Initial handle pointer does not address its declared table")
    expected = {0:(2, table, 2)}
    compare_fixups(pages, address+84-data_at, 4, expected, "handle-table pointer")
    require_expected_intersecting_fixups(pages, address+84-data_at, 4, expected, unique=True)
    return {"HANDLE_TABLE_COUNT":(count, 2), "HANDLE_FLAGS_POINTER":(pointer, 2)}


DOS_ERROR_ANCHORS = {
    "DOS_ERROR_VALUE":("_lot7p_dos_error_value", "src/game/dos_error_address.asm"),
    "DOS_MAJOR_VERSION":("_lot7p_dos_major_version", "src/game/sound_driver_data.asm"),
    "DOS_ERROR_TABLE":("_lot7p_dos_error_table", "src/game/runtime_file_and_opl_data.asm"),
}


def runtime_dos_error_targets(blob, manifest, version, name):
    """Resolve version/table DATA and the BSS slot through independent writers/readers."""
    handles = runtime_handle_targets(blob, manifest, version, name)
    image = next(image for image in manifest["images"]
                 if (image["version"], image["program"]) == (version, name))
    layout, pages, data_at = parse(blob)
    data_start = data_at+layout.code_pages*4096
    stored_size = (layout.data_pages-1)*4096+layout.final_page_size

    def locate(source, start, end, code=False):
        pieces = [piece for piece in image["pieces"]
                  if manifest["assemblies"][piece["assembly"]]["source"] == source and
                  piece["start"] <= start and end <= piece["start"]+piece["size"]]
        if len(pieces) != 1:
            raise ValueError("Missing or duplicate complete DOS-error anchor placement")
        piece = pieces[0]
        address = piece["offset"]+start-piece["start"]
        lower = data_at if code else data_start
        upper = (min(len(blob), data_at+layout.code_size, data_start) if code else
                 min(len(blob), data_start+stored_size, data_start+layout.data_size))
        if address < lower or address+end-start > upper:
            raise ValueError("DOS-error anchor outside its stored object")
        return address

    table = locate("src/game/runtime_file_and_opl_data.asm", 4, 24)
    if blob[table:table+20] != bytes.fromhex("000901010b06040505050203ffff0708060801ff"):
        raise ValueError("DOS error-to-errno table differs")
    require_no_intersecting_fixups(pages, table-data_at, 20)
    table_target = table-data_start
    if table_target+24 != handles["HANDLE_TABLE_COUNT"][0]:
        raise ValueError("DOS error table disagrees with independent handle-state anchor")
    major = locate("src/game/sound_driver_data.asm", 2042, 2044)
    if blob[major:major+2] != bytes(2):
        raise ValueError("Initial DOS version bytes differ")
    require_no_intersecting_fixups(pages, major-data_at, 2)
    major_target = major-data_start
    if max(major_target+1, table_target) > 0xffff:
        raise ValueError("DOS DATA targets exceed their 16-bit record width")
    writer = locate("src/game/runtime_entry.asm", 150, 174, code=True)
    expected_writer = (bytes.fromhex("bb524148502bc0b430cd21a2")+
                       major_target.to_bytes(4, "little")+bytes.fromhex("8825")+
                       (major_target+1).to_bytes(4, "little")+bytes.fromhex("8bc8"))
    if blob[writer:writer+24] != expected_writer:
        raise ValueError("DOS version writer does not address its declared bytes")
    expected = {12:(2, major_target, 2), 18:(2, major_target+1, 2)}
    compare_fixups(pages, writer-data_at, 24, expected, "DOS version writer")
    require_expected_intersecting_fixups(pages, writer-data_at, 24, expected, unique=True)
    getter = locate("src/game/dos_error_address.asm", 0, 6, code=True)
    raw = blob[getter:getter+6]
    if raw[0] != 0xb8 or raw[5] != 0xc3:
        raise ValueError("DOS-error address getter differs")
    slot = int.from_bytes(raw[1:5], "little")
    if slot % 4 or slot < stored_size or slot+4 > layout.data_size:
        raise ValueError("DOS-error slot is not an aligned complete BSS dword")
    expected = {1:(2, slot, 4)}
    compare_fixups(pages, getter-data_at, 6, expected, "DOS-error getter")
    require_expected_intersecting_fixups(pages, getter-data_at, 6, expected, unique=True)
    require_no_intersecting_fixups(pages, layout.code_pages*4096+slot, 4)
    return {"DOS_ERROR_VALUE":(slot, 4), "DOS_MAJOR_VERSION":(major_target, 2),
            "DOS_ERROR_TABLE":(table_target, 2)}


COPY_BYTES_SIZE = 37
COPY_BYTES_SHA256 = "ec802c5948e3fadafa0f5604100444f53e64602c9f993c3b04336813b3f249f7"


def copy_bytes_target(blob, version, name):
    """Resolve the assembly copy leaf from the independent communications layout."""
    if blob is None:
        raise ValueError("Copy target qualification requires the pinned reference bytes")
    mapping = MAP_LOAD_LAYOUT[version, name]
    target = mapping[0]+mapping[3]+0x4bf1+COMMUNICATIONS_COPY_OFFSETS[version, name]
    layout, pages, data_at = parse(blob)
    if (target < 0 or target+COPY_BYTES_SIZE >
            min(layout.code_size, layout.code_pages*4096, len(blob)-data_at)):
        raise ValueError("Copy target lies outside the stored CODE object")
    code = blob[data_at+target:data_at+target+COPY_BYTES_SIZE]
    if hashlib.sha256(code).hexdigest() != COPY_BYTES_SHA256:
        raise ValueError("Copy target bytes differ from the qualified assembly leaf")
    require_no_intersecting_fixups(pages, target, COPY_BYTES_SIZE)
    return target


def runtime_character_class_target(blob, manifest, version, name):
    """Tie the complete stored ctype table to two independent decimal-reader uses."""
    identity = TARGETS.get((version, name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest() != identity:
        raise ValueError("Character table requires a pinned reference")
    images = [image for image in manifest.get("images", [])
              if (image["version"], image["program"]) == (version, name)]
    if (manifest.get("format") != 1 or len(images) != 1 or
            images[0]["sha256"] != identity or images[0]["size"] != len(blob)):
        raise ValueError("Character-table manifest identity differs")
    placements = [piece for piece in images[0]["pieces"]
                  if manifest["assemblies"][piece["assembly"]]["source"] == "src/game/shared_data.asm"
                  and piece["start"] <= 3728 and 3985 <= piece["start"]+piece["size"]]
    if len(placements) != 1:
        raise ValueError("Expected one complete character-table source placement")
    layout, pages, data_at = parse(blob)
    if layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096:
        raise ValueError("Invalid stored character-table DATA extent")
    stored_size = (layout.data_pages-1)*4096+layout.final_page_size
    data_start = data_at+layout.code_pages*4096
    piece = placements[0]
    address = piece["offset"]+3728-piece["start"]
    target = address-data_start
    if (stored_size > layout.data_size or data_start+stored_size > len(blob) or
            not 0 <= target <= 0xffff or address+257 > data_start+stored_size):
        raise ValueError("Character table lies outside stored DATA or its record width")
    if hashlib.sha256(blob[address:address+257]).hexdigest() != "b82b50ac02333075690f9a8b85e8b817da47b71ca2b8dfb427e253dc9dc18523":
        raise ValueError("Complete character table differs")
    require_no_intersecting_fixups(pages, address-data_at, 257)
    readers = [row for row in ENGINE_HELPER_LAYOUTS if row["source"] == "ascii_to_integer"]
    if len(readers) != 1 or readers[0]["size"] != 81:
        raise ValueError("Expected complete independent decimal-reader anchor")
    row = readers[0]
    editions = [e for e in row["editions"] if (e["version"], e["name"]) == (version, name)]
    if len(editions) != 1:
        raise ValueError("Expected one decimal-reader edition")
    mapping = MAP_LOAD_LAYOUT[version, name]
    start = mapping[0]+mapping[3]-0x40c4+row["offset"]+editions[0].get("offset_delta", 0)
    if not 0 <= start <= min(layout.code_size, layout.code_pages*4096, len(blob)-data_at)-81:
        raise ValueError("Decimal reader lies outside stored CODE")
    code = bytearray(blob[data_at+start:data_at+start+81])
    for site in (12, 46):
        if int.from_bytes(code[site:site+4], "little") != target:
            raise ValueError("Decimal reader selects a different character table")
        code[site:site+4] = bytes(4)
    if hashlib.sha256(code).hexdigest() != "5b51c1454152441b4b3075c80b7178da5617075fdaebbbb84f7e36d856f15c5b":
        raise ValueError("Complete decimal-reader anchor differs")
    expected = {12:(2, target, 2), 46:(2, target, 2)}
    compare_fixups(pages, start, 81, expected, "character-table reader")
    require_expected_intersecting_fixups(pages, start, 81, expected, unique=True)
    return target


FADE_STATE_SYMBOLS = {
    'FADE_STEP':('_lot7p_fade_step',4596),
    'FADE_ACCUMULATOR':('_lot7p_fade_accumulator',4652),
    'FADE_TICKS_REMAINING':('_lot7p_fade_ticks',4644),
    'FADE_TARGET':('_lot7p_fade_target',4592),
    'FADE_LAST_VALUE':('_lot7p_fade_last',4648),
}


def music_backend_control_target(blob, version, name, *, return_device=False):
    """Tie the internal backend entry to the complete public wrapper's tail branch."""
    if blob is None or hashlib.sha256(blob).hexdigest()!=TARGETS.get((version,name)):
        raise ValueError('Music backend requires a pinned reference')
    def entry(source,size):
        rows=[r for r in ENGINE_HELPER_LAYOUTS if r['source']==source]
        if len(rows)!=1 or rows[0]['size']!=size:
            raise ValueError('Missing canonical music backend anchor')
        row=rows[0];editions=[e for e in row['editions'] if (e['version'],e['name'])==(version,name)]
        if len(editions)!=1:
            raise ValueError('Missing unique music backend edition')
        return row,editions[0]
    wrapper,edition=entry('set_music_control',32)
    container,backend_edition=entry('audio_backend_dispatch_2b608',2365)
    fields=[dict(symbol='MUSIC_DEVICE',target=2,width=2,delta=None,sites=[20])]
    if edition.get('size',32)!=32 or edition.get('fields',wrapper['fields'])!=fields:
        raise ValueError('Music wrapper fields differ')
    layout,pages,data_at=parse(blob);mapping=MAP_LOAD_LAYOUT[version,name]
    base=mapping[0]+mapping[3]-0x40c4
    start=base+wrapper['offset']+edition.get('offset_delta',0)
    target=base+container['offset']+backend_edition.get('offset_delta',0)+0x488
    if not 0<=start<=min(layout.code_size,len(blob)-data_at)-32 or not 0<=target<=layout.code_size-3:
        raise ValueError('Music backend anchor outside CODE')
    device=edition.get('values',{}).get('MUSIC_DEVICE')
    if type(device) is not int or device%4 or not 0<=device<=0xffff or device+4>layout.data_size:
        raise ValueError('Music wrapper device outside aligned DATA')
    if edition.get('calls',{}).get('FUNCTION_2BA90')!=target-start:
        raise ValueError('Music wrapper does not name the backend interior entry')
    code=bytearray.fromhex('85c07d0231c03dff0000007c05b8ff000000833d00000000ff0f8500000000c3')
    code[20:24]=device.to_bytes(4,'little');code[27:31]=(target-start-31).to_bytes(4,'little',signed=True)
    if blob[data_at+start:data_at+start+32]!=code or blob[data_at+target:data_at+target+3]!=bytes.fromhex('535152'):
        raise ValueError('Complete music wrapper or backend entry differs')
    expected={20:(2,device,2)}
    compare_fixups(pages,start,32,expected,'music backend wrapper')
    require_expected_intersecting_fixups(pages,start,32,expected,unique=True)
    return device if return_device else target
def music_query_or_error_target(blob, version, name, *, error=False, return_device=False, return_backend=False):
    """Validate a complete independent wrapper and its canonical backend entry."""
    if blob is None or hashlib.sha256(blob).hexdigest()!=TARGETS.get((version,name)):
        raise ValueError('Music query/error requires a pinned reference')
    def entry(source,size):
        rows=[r for r in ENGINE_HELPER_LAYOUTS if r['source']==source]
        if len(rows)!=1 or rows[0]['size']!=size:
            raise ValueError('Missing complete music query/error anchor')
        row=rows[0];editions=[e for e in row['editions'] if (e['version'],e['name'])==(version,name)]
        if len(editions)!=1 or editions[0].get('size',size)!=size:
            raise ValueError('Missing unique music query/error edition')
        return row,editions[0]
    size=20 if error else 16
    row,edition=entry('reset_music_error' if error else 'get_music_control',size)
    container,backend=entry('audio_backend_dispatch_2b608',2365)
    field='MUSIC_ERROR' if error else 'MUSIC_DEVICE';site=12 if error else 2
    fields=[dict(symbol=field,target=2,width=2,delta=None,sites=[site])]
    if edition.get('fields',row['fields'])!=fields:
        raise ValueError('Music query/error fields differ')
    layout,pages,data_at=parse(blob);mapping=MAP_LOAD_LAYOUT[version,name]
    base=mapping[0]+mapping[3]-0x40c4
    start=base+row['offset']+edition.get('offset_delta',0)
    target=base+container['offset']+backend.get('offset_delta',0)+(0x558 if error else 0x4e4)
    if not 0<=start<=min(layout.code_size,len(blob)-data_at)-size or not 0<=target<=min(layout.code_size,len(blob)-data_at)-2:
        raise ValueError('Music query/error anchor outside CODE')
    slot=edition.get('values',{}).get(field)
    if type(slot) is not int or slot%4 or not 0<=slot<=0xffff or slot+4>layout.data_size:
        raise ValueError('Music query/error field outside aligned DATA')
    call='FUNCTION_2BB60' if error else 'FUNCTION_2BAEC'
    if edition.get('calls',{}).get(call)!=target-start:
        raise ValueError('Music query/error does not name the backend interior')
    code=bytearray.fromhex('52e80000000031d231c08915000000005ac38bc0' if error else
                           '833d00000000ff0f850000000031c0c3')
    operand=2 if error else 9
    code[site:site+4]=slot.to_bytes(4,'little')
    code[operand:operand+4]=(target-start-operand-4).to_bytes(4,'little',signed=True)
    prefix=bytes.fromhex('5357' if error else '5352')
    if blob[data_at+start:data_at+start+size]!=code or blob[data_at+target:data_at+target+2]!=prefix:
        raise ValueError('Complete music query/error bytes differ')
    expected={site:(2,slot,2)}
    compare_fixups(pages,start,size,expected,'music query/error anchor')
    require_expected_intersecting_fixups(pages,start,size,expected,unique=True)
    return target if return_backend else (slot if error or return_device else target)


START_FADE_FIELDS = [dict(symbol=s,target=t,width=w,delta=d,sites=sites)
    for s,t,w,d,sites in (
        ('MUSIC_FADE_TASK',2,2,None,[9,30,162]),('MUSIC_DEVICE',2,2,None,[58]),
        ('FADE_TICKS_REMAINING',2,4,4644,[97]),('FADE_LAST_VALUE',2,4,4648,[115]),
        ('FADE_TARGET',2,4,4592,[121]),('FADE_ACCUMULATOR',2,4,4652,[132]),
        ('FADE_STEP',2,4,4596,[147]),('MUSIC_FADE_CALLBACK',1,4,-104,[152]),
        ('MUSIC_ERROR',2,2,None,[172]))]


def fade_state_targets(blob, version, name, *, return_error=False):
    """Resolve callback state through the entire independent 200-byte producer."""
    if blob is None or hashlib.sha256(blob).hexdigest() != TARGETS.get((version,name)):
        raise ValueError('Fade state requires a pinned reference')
    rows = [r for r in ENGINE_HELPER_LAYOUTS if r['source']=='start_music_fade']
    if len(rows)!=1 or rows[0]['size']!=200:
        raise ValueError('Missing complete fade producer')
    row=rows[0];editions=[e for e in row['editions'] if (e['version'],e['name'])==(version,name)]
    if len(editions)!=1:
        raise ValueError('Missing unique fade producer edition')
    edition=editions[0]
    if edition.get('size',200)!=200 or edition.get('fields',row['fields'])!=START_FADE_FIELDS:
        raise ValueError('Fade producer fields differ')
    layout,pages,data_at=parse(blob);mapping=MAP_LOAD_LAYOUT[version,name]
    start=mapping[0]+mapping[3]-0x40c4+row['offset']+edition.get('offset_delta',0)
    if not 0<=start<=min(layout.code_size,len(blob)-data_at)-200:
        raise ValueError('Fade producer outside CODE')
    code=bytearray(blob[data_at+start:data_at+start+200]);expected={};targets={}
    for f in START_FADE_FIELDS:
        target=(edition.get('values',{}).get(f['symbol']) if f['delta'] is None else
                (start if f['target']==1 else mapping[6])+f['delta'])
        bound=layout.code_size if f['target']==1 else layout.data_size
        if type(target) is not int or target<0 or target+4>bound or (f['width']==2 and target>0xffff):
            raise ValueError('Fade producer target outside its object')
        targets[f['symbol']]=(target,f['width'])
        for site in f['sites']:
            if int.from_bytes(code[site:site+4],'little')!=target:
                raise ValueError('Fade producer operand selects a different target')
            code[site:site+4]=bytes(4);expected[site]=(f['target'],target,f['width'])
    for symbol,site in (('REMOVE_TASK',24),('GET_MUSIC_CONTROL',74),('CREATE_TASK',157),('ACTIVATE_TASKS',188)):
        target=edition.get('calls',{}).get(symbol)
        if type(target) is not int or int.from_bytes(code[site:site+4],'little',signed=True)!=target-site-4:
            raise ValueError('Fade producer call differs')
        code[site:site+4]=bytes(4)
    if hashlib.sha256(code).hexdigest()!='1029e5b366283c0ad199f2a539a6897326d9bda1b40bcdf74d84aac50f27af77':
        raise ValueError('Complete fade producer opcode template differs')
    compare_fixups(pages,start,200,expected,'fade producer')
    require_expected_intersecting_fixups(pages,start,200,expected,unique=True)
    if targets['MUSIC_FADE_TASK'][0]!=fade_task_target(blob,version,name):
        raise ValueError('Fade producer pointer differs from cancel writer')
    return targets['MUSIC_ERROR'][0] if return_error else {key:targets[key] for key in FADE_STATE_SYMBOLS}


MUSIC_TAIL_ROLES = {
    'music_operation_00':('FUNCTION_2BB18','lot7p_backend_music_operation_00_',0x510,
        'a300000000c38bc0',{1:'STATE_1FF4'}),
    'music_operation_01':('FUNCTION_2BB50','lot7p_backend_music_operation_01_',0x548,
        'a100000000c38bc0',{1:'STATE_1FEC'}),
    'music_operation_02':('FUNCTION_2BB20','lot7p_backend_music_operation_02_',0x518,
        '833d0000000000740ac7050000000001000000c3',{2:'STATE_1FF0',11:'STATE_1FEC'}),
    'music_operation_03':('FUNCTION_2BB34','lot7p_backend_music_operation_03_',0x52c,
        '53833d0000000000740d31db891d00000000e8000000005bc38d4000',{3:'STATE_1FF0',14:'STATE_1FEC'}),
}


def music_tail_target(blob, version, name, source):
    """Cross-check the entire public tail and the complete selected backend routine."""
    if blob is None or hashlib.sha256(blob).hexdigest()!=TARGETS.get((version,name)) or source not in MUSIC_TAIL_ROLES:
        raise ValueError('Music tail requires a pinned reference and canonical role')
    define,_,offset,template,globals_=MUSIC_TAIL_ROLES[source]
    def entry(source,size):
        rows=[r for r in ENGINE_HELPER_LAYOUTS if r['source']==source]
        if len(rows)!=1 or rows[0]['size']!=size:
            raise ValueError('Missing complete music tail/backend layout')
        row=rows[0];editions=[e for e in row['editions'] if (e['version'],e['name'])==(version,name)]
        if len(editions)!=1 or editions[0].get('size',size)!=size:
            raise ValueError('Missing unique music tail/backend edition')
        return row,editions[0]
    public,public_e=entry(source,8)
    container,edition=entry('audio_backend_dispatch_2b608',2365)
    if public_e.get('fields',public['fields']):
        raise ValueError('Music tail must have no LE relocations')
    mapping=MAP_LOAD_LAYOUT[version,name];base=mapping[0]+mapping[3]-0x40c4
    start=base+public['offset']+public_e.get('offset_delta',0)
    container_start=base+container['offset']+edition.get('offset_delta',0)
    target=container_start+offset;code=bytearray.fromhex(template)
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at)
    if not 0<=start<=bound-8 or not 0<=target<=bound-len(code):
        raise ValueError('Music tail/backend outside CODE')
    if public_e.get('calls',{}).get(define)!=target-start:
        raise ValueError('Music tail does not identify its canonical backend interior')
    selected=[(site-offset,(f['symbol'],f['target'],f['width'],f['delta']))
        for f in edition.get('fields',container['fields']) for site in f['sites'] if offset<=site<offset+len(code)]
    fields=dict(selected)
    if len(fields)!=len(selected) or fields!={site:(symbol,2,2,None) for site,symbol in globals_.items()}:
        raise ValueError('Selected backend fields differ')
    expected={}
    for site,symbol in globals_.items():
        slot=edition.get('values',{}).get(symbol)
        if type(slot) is not int or slot%4 or not 0<=slot<=0xffff or slot+4>layout.data_size:
            raise ValueError('Music tail backend state outside aligned DATA')
        code[site:site+4]=slot.to_bytes(4,'little');expected[site]=(2,slot,2)
    if source=='music_operation_03':
        code[19:23]=(0x328-offset-23).to_bytes(4,'little',signed=True)
    public_code=b'\xe9'+(target-start-5).to_bytes(4,'little',signed=True)+bytes.fromhex('8d4000')
    if blob[data_at+start:data_at+start+8]!=public_code or blob[data_at+target:data_at+target+len(code)]!=code:
        raise ValueError('Complete music tail or selected backend bytes differ')
    compare_fixups(pages,start,8,{},'music tail')
    require_expected_intersecting_fixups(pages,start,8,{},unique=True)
    compare_fixups(pages,target,len(code),expected,'music tail backend')
    require_expected_intersecting_fixups(pages,target,len(code),expected,unique=True)
    return target


RUNTIME_ERROR_TEXT_OFFSETS=(3080,3088,3114,3136,3154,3170,3188,3206,3218,3236,3253,3273,3293,3317,3336,3353)
RUNTIME_ERROR_TEXT_SYMBOLS={
    'UNKNOWN_MUSIC_DEVICE_NAME':('_lot7p_unknown_runtime_error','src/game/shared_data.asm',10),
    'MUSIC_DEVICE_NAMES':('_lot7p_runtime_error_messages','src/game/runtime_file_and_opl_data.asm',18),
}


def runtime_error_text_targets(blob, manifest, version, name):
    """Resolve the complete sixteen-pointer errno table and shared text independently."""
    identity=TARGETS.get((version,name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest()!=identity:
        raise ValueError('Runtime error text requires a pinned reference')
    images=[i for i in manifest.get('images',[]) if (i['version'],i['program'])==(version,name)]
    if manifest.get('format')!=1 or len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Runtime error text manifest identity differs')
    layout,pages,data_at=parse(blob)
    if layout.data_pages<1 or not 1<=layout.final_page_size<=4096:
        raise ValueError('Invalid runtime error text DATA pages')
    data_start=data_at+layout.code_pages*4096
    stored=(layout.data_pages-1)*4096+layout.final_page_size
    if stored>layout.data_size or data_start+stored>len(blob):
        raise ValueError('Invalid runtime error text DATA extent')
    def locate(source,size):
        pieces=[p for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(pieces)!=1:
            raise ValueError('Missing unique full runtime error data placement')
        piece=pieces[0];entry=manifest['assemblies'][piece['assembly']]
        if piece['start']!=0 or piece['size']!=size or entry['size']!=size:
            raise ValueError('Runtime error data parent must be complete and unsliced')
        at=piece['offset']
        if at<data_start or at+size>min(len(blob),data_start+stored,data_start+layout.data_size):
            raise ValueError('Runtime error data outside stored DATA')
        return at
    shared=locate('src/game/shared_data.asm',4008)
    if hashlib.sha256(blob[shared:shared+4008]).hexdigest()!='de5cfd3efdf92e3ac9a74627b88c5b090c8ba086790c8fbce777f3d377d3d9bc':
        raise ValueError('Complete runtime shared text differs')
    require_no_intersecting_fixups(pages,shared-data_at,4008)
    parent=locate('src/game/runtime_file_and_opl_data.asm',2372)
    start=parent+2304;table=start+4
    if table-data_start<0 or (table-data_start)%4 or table+64>parent+2372 or table+64-data_start>0xffff:
        raise ValueError('Runtime error pointer table outside its aligned target extent')
    targets=[shared-data_start+offset for offset in RUNTIME_ERROR_TEXT_OFFSETS]
    if blob[start:table+64]!=(15).to_bytes(4,'little')+b''.join(t.to_bytes(4,'little') for t in targets):
        raise ValueError('Complete runtime error limit/table differs')
    expected={4+4*i:(2,t,2) for i,t in enumerate(targets)}
    compare_fixups(pages,start-data_at,68,expected,'runtime error pointer table')
    require_expected_intersecting_fixups(pages,start-data_at,68,expected,unique=True)
    unknown=shared-data_start+3383
    if max(unknown,table-data_start)>0xffff or blob[data_start+unknown:data_start+unknown+14]!=b'unknown error\0':
        raise ValueError('Runtime error fallback differs')
    return {'UNKNOWN_MUSIC_DEVICE_NAME':unknown,'MUSIC_DEVICE_NAMES':table-data_start}


RUNTIME_VECTOR_SERVICE_TEMPLATE=bytes.fromhex('5289da803d00000000027217803d0000000008770e1e8ed988c1b004b425cd211feb081e8ed9b425cd211f5ac3')


def runtime_vector_service_target(blob, version, name):
    """Validate the complete runtime vector service at entry+0x283 and both mode uses."""
    identity=TARGETS.get((version,name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest()!=identity or (version,name) not in RUNTIME_GLOBALS:
        raise ValueError('Runtime vector service requires a pinned reference and globals')
    layout,pages,data_at=parse(blob);target=layout.entry+0x283
    if not 0<=target<=min(layout.code_size,len(blob)-data_at)-45:
        raise ValueError('Runtime vector service outside CODE')
    mode=RUNTIME_GLOBALS[version,name][0]+34
    if type(mode) is not int or not 0<=mode<=0xffff or mode>=layout.data_size:
        raise ValueError('Runtime vector mode outside its DATA target width')
    if layout.data_pages<1 or not 1<=layout.final_page_size<=4096:
        raise ValueError('Invalid runtime vector DATA pages')
    stored=(layout.data_pages-1)*4096+layout.final_page_size
    if stored>layout.data_size or data_at+layout.code_pages*4096+stored>len(blob) or mode>=stored:
        raise ValueError('Runtime vector mode outside stored DATA')
    code=bytearray(RUNTIME_VECTOR_SERVICE_TEMPLATE)
    for site in (5,14):code[site:site+4]=mode.to_bytes(4,'little')
    if blob[data_at+target:data_at+target+45]!=code:
        raise ValueError('Complete runtime vector service differs')
    expected={site:(2,mode,2) for site in (5,14)}
    compare_fixups(pages,target,45,expected,'runtime vector service')
    require_expected_intersecting_fixups(pages,target,45,expected,unique=True)
    return target


NOTE_INITIALIZER_FIELDS=[{'symbol': 'MUSIC_RUNTIME_ACTIVE', 'target': 2, 'width': 2, 'delta': None, 'sites': [12]}, {'symbol': 'MUSIC_RUNTIME_FLAG', 'target': 2, 'width': 2, 'delta': None, 'sites': [18]}, {'symbol': 'MUSIC_CHANNELS', 'target': 2, 'width': 4, 'delta': None, 'sites': [23]}, {'symbol': 'STATE_F5B3C', 'target': 2, 'width': 4, 'delta': None, 'sites': [69]}, {'symbol': 'STATE_F5D7C', 'target': 2, 'width': 4, 'delta': None, 'sites': [151]}, {'symbol': 'STATE_F5D80', 'target': 2, 'width': 4, 'delta': None, 'sites': [158]}, {'symbol': 'CODE_33424', 'target': 1, 'width': 4, 'delta': 7508, 'sites': [173]}, {'symbol': 'CODE_3338C', 'target': 1, 'width': 4, 'delta': 7356, 'sites': [187]}]


def music_note_record_base(blob, version, name):
    """Resolve the 32 packed records through the complete independent initializer."""
    if blob is None or hashlib.sha256(blob).hexdigest()!=TARGETS.get((version,name)):
        raise ValueError('Note records require a pinned reference')
    rows=[r for r in ENGINE_HELPER_LAYOUTS if r['source']=='music_operation_316d0']
    if len(rows)!=1 or rows[0]['size']!=216:
        raise ValueError('Missing complete note-record initializer')
    row=rows[0];editions=[e for e in row['editions'] if (e['version'],e['name'])==(version,name)]
    if len(editions)!=1 or editions[0].get('size',216)!=216:
        raise ValueError('Missing unique note initializer edition')
    edition=editions[0]
    if edition.get('fields',row['fields'])!=NOTE_INITIALIZER_FIELDS:
        raise ValueError('Note initializer field layout differs')
    layout,pages,data_at=parse(blob);mapping=MAP_LOAD_LAYOUT[version,name]
    start=mapping[0]+mapping[3]-0x40c4+row['offset']+edition.get('offset_delta',0)
    if not 0<=start<=min(layout.code_size,len(blob)-data_at)-216:
        raise ValueError('Note initializer outside CODE')
    code=bytearray(blob[data_at+start:data_at+start+216]);expected={};targets={}
    for f in NOTE_INITIALIZER_FIELDS:
        target=(edition.get('values',{}).get(f['symbol']) if f['delta'] is None else
                (start if f['target']==1 else mapping[6])+f['delta'])
        bound=layout.code_size if f['target']==1 else layout.data_size
        if type(target) is not int or target<0 or target+4>bound or (f['width']==2 and target>0xffff):
            raise ValueError('Note initializer target outside its object/width')
        targets[f['symbol']]=target
        for site in f['sites']:
            if int.from_bytes(code[site:site+4],'little')!=target:
                raise ValueError('Note initializer operand differs')
            code[site:site+4]=bytes(4);expected[site]=(f['target'],target,f['width'])
    for symbol,site in (('FUNCTION_23A30',168),('FUNCTION_3564C',178),('FUNCTION_35614',192)):
        target=edition.get('calls',{}).get(symbol)
        if (type(target) is not int or not 0<=start+target<layout.code_size
                or int.from_bytes(code[site:site+4],'little',signed=True)!=target-site-4):
            raise ValueError('Note initializer call differs')
        code[site:site+4]=bytes(4)
    if hashlib.sha256(code).hexdigest()!='3785c1b20963e81095c766826220a88751c7d30e9dafe2921df37debf595d157':
        raise ValueError('Complete note initializer opcode template differs')
    compare_fixups(pages,start,216,expected,'note initializer')
    require_expected_intersecting_fixups(pages,start,216,expected,unique=True)
    base=targets['STATE_F5B3C']
    if layout.data_pages<1 or not 1<=layout.final_page_size<=4096:
        raise ValueError('Invalid note-record DATA pages')
    stored=(layout.data_pages-1)*4096+layout.final_page_size
    if (stored>layout.data_size or data_at+layout.code_pages*4096+stored>len(blob)
            or base<stored or base+32*18>layout.data_size
            or targets['STATE_F5D7C']!=base+32*18 or targets['STATE_F5D80']!=base+32*18+4):
        raise ValueError('Note records do not occupy their complete bounded BSS array')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+base,32*18)
    return base


PATCH_IO_ANCHORS={'dos_close_open_helpers': {'size': 36, 'fields': [{'symbol': 'STATE_37D4', 'target': 2, 'width': 2, 'delta': None, 'sites': [31]}], 'calls': [['FUNCTION_3B3C8', 9], ['FUNCTION_3B3C8', 25]], 'template': b'Sf\x8b\xd8\xb4>\xcd!\xe8\x00\x00\x00\x00[\xc3\x92\xb4=\xcd!r\x02\x89\x03\xe8\x00\x00\x00\x00\xc3\xa3\x00\x00\x00\x00\xc3'}, 'validate_patch_file': {'size': 232, 'fields': [{'symbol': 'PATCH_FILE_ERROR', 'target': 2, 'width': 4, 'delta': None, 'sites': [23]}, {'symbol': 'PATCH_FILE_SIGNATURE', 'target': 2, 'width': 2, 'delta': None, 'sites': [97]}, {'symbol': 'PATCH_FILE_VERSION', 'target': 2, 'width': 2, 'delta': None, 'sites': [133]}], 'calls': [['PATCH_FILE_OPEN', 9], ['PATCH_FILE_READ', 61], ['PATCH_FILE_CLOSE', 74], ['COMPARE_STRING_LIMIT', 104], ['PATCH_FILE_CLOSE', 115], ['COMPARE_PATCH_VERSION', 141], ['PATCH_FILE_CLOSE', 152], ['PATCH_FILE_READ', 183], ['PATCH_FILE_CLOSE', 196], ['PATCH_FILE_CLOSE', 216]], 'template': b'U\x89\xe5SQV\x89\xd6\xe8\x00\x00\x00\x00\x89\xc1\x85\xc0}\x12\xf7\xd8f\xa3\x00\x00\x00\x00\xb8\x10\x00\x00\x00\xe9\xb9\x00\x00\x00\x83\xf8\xffu\r\xb8\x11\x00\x00\x00\x8de\xf4^Y[]\xc3\xbb\x81\x00\x00\x00\xe8\x00\x00\x00\x00f=\x81\x00t\x14\x89\xc8\xe8\x00\x00\x00\x00\xb8\x0e\x00\x00\x00\x8de\xf4^Y[]\xc3\xbb\x08\x00\x00\x00\xba\x00\x00\x00\x00\x89\xf0\xe8\x00\x00\x00\x00\x85\xc0t\x14\x89\xc8\xe8\x00\x00\x00\x00\xb8\x0e\x00\x00\x00\x8de\xf4^Y[]\xc3\xba\x00\x00\x00\x00\x8dF\x08\xe8\x00\x00\x00\x00\x85\xc0}\x14\x89\xc8\xe8\x00\x00\x00\x00\xb8\x0f\x00\x00\x00\x8de\xf4^Y[]\xc3\xbb?\x00\x00\x00\x8d\x96\x81\x00\x00\x00\x89\xc8\xe8\x00\x00\x00\x00f=?\x00t\x14\x89\xc8\xe8\x00\x00\x00\x00\xb8\x0e\x00\x00\x00\x8de\xf4^Y[]\xc3\x89\xc8\xe8\x00\x00\x00\x001\xc0\x8de\xf4^Y[]\xc3\x8b\xc0'}}

def patch_io_targets(blob,version,name):
    """Validate complete independent DOS services and patch-header consumer."""
    if blob is None or hashlib.sha256(blob).hexdigest()!=TARGETS.get((version,name)):
        raise ValueError('Patch IO requires a pinned image')
    layout,pages,data_at=parse(blob);mapping=MAP_LOAD_LAYOUT[version,name];out={}
    stored=(layout.data_pages-1)*4096+layout.final_page_size
    if layout.data_pages<1 or not 1<=layout.final_page_size<=4096 or stored>layout.data_size or data_at+layout.code_pages*4096+stored>len(blob):
        raise ValueError('Patch IO DATA bounds differ')
    for source,spec in PATCH_IO_ANCHORS.items():
        rows=[r for r in ENGINE_HELPER_LAYOUTS if r['source']==source]
        if len(rows)!=1 or rows[0]['size']!=spec['size']:raise ValueError('Missing complete patch IO anchor')
        row=rows[0];editions=[e for e in row['editions'] if (e['version'],e['name'])==(version,name)]
        if len(editions)!=1:raise ValueError('Missing unique patch IO edition')
        e=editions[0]
        if e.get('size',row['size'])!=spec['size'] or e.get('fields',row['fields'])!=spec['fields']:raise ValueError('Patch IO anchor layout differs')
        start=mapping[0]+mapping[3]-0x40c4+row['offset']+e.get('offset_delta',0)
        if not 0<=start<=min(layout.code_size,len(blob)-data_at)-spec['size']:raise ValueError('Patch IO anchor outside CODE')
        code=bytearray(blob[data_at+start:data_at+start+spec['size']]);expected={}
        for f in spec['fields']:
            target=e.get('values',{}).get(f['symbol'])
            if type(target) is not int or not 0<=target<=layout.data_size-4 or (f['width']==2 and target>65535):raise ValueError('Patch IO field outside DATA')
            for site in f['sites']:
                if int.from_bytes(code[site:site+4],'little')!=target:raise ValueError('Patch IO operand differs')
                code[site:site+4]=bytes(4);expected[site]=(2,target,f['width'])
            if f['symbol']=='PATCH_FILE_ERROR':out['error']=target
        for symbol,site in spec['calls']:
            target=e.get('calls',{}).get(symbol)
            if type(target) is not int or not 0<=start+target<layout.code_size or int.from_bytes(code[site:site+4],'little',signed=True)!=target-site-4:raise ValueError('Patch IO anchor call differs')
            code[site:site+4]=bytes(4)
        if bytes(code)!=spec['template']:raise ValueError('Complete patch IO anchor bytes differ')
        compare_fixups(pages,start,spec['size'],expected,'patch IO anchor')
        require_expected_intersecting_fixups(pages,start,spec['size'],expected,unique=True)
        out[source]=start
    if out['error']!=music_note_record_base(blob,version,name)+618 or out['error']%2 or not stored<=out['error']<=layout.data_size-2:
        raise ValueError('Patch error differs from independent bounded BSS layout')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+out['error'],2)
    return out


def patch_validator_targets(blob,version,name):
    out=patch_io_targets(blob,version,name)
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    layout,pages,data_at=parse(blob);data_start=data_at+layout.code_pages*4096
    texts=runtime_error_text_targets(blob,manifest,version,name)
    out['PATCH_FILE_ERROR']=out['error']
    out['PATCH_FILE_SIGNATURE']=texts['UNKNOWN_MUSIC_DEVICE_NAME']+17
    out['PATCH_FILE_VERSION']=texts['UNKNOWN_MUSIC_DEVICE_NAME']+29
    for field,text in [('PATCH_FILE_SIGNATURE',b'GF1PATCH110\0'),('PATCH_FILE_VERSION',b'110\0')]:
        target=out[field]
        if not 0<=target<=65535 or blob[data_start+target:data_start+target+len(text)]!=text:raise ValueError('Wrong independent patch text')
    images=[i for i in manifest['images'] if (i['version'],i['program'])==(version,name)]
    if len(images)!=1:raise ValueError('Missing unique patch comparator image')
    pieces=[p for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']=='src/game/runtime_strings.asm']
    if len(pieces)!=1:raise ValueError('Missing unique complete prefix comparator block')
    p=pieces[0];a=manifest['assemblies'][p['assembly']];at=p['offset']
    if p['start']!=0 or p['size']!=204 or a['size']!=204 or not data_at<=at<=data_at+layout.code_size-204:raise ValueError('Prefix comparator block bounds differ')
    if hashlib.sha256(blob[at:at+204]).hexdigest()!='17a232b4793e8217e92fe47625b9d45c90f79ebffb96e92ea1474faf78ab7b9d':raise ValueError('Complete runtime string block differs')
    require_no_intersecting_fixups(pages,at-data_at,204)
    out['COMPARE_STRING_LIMIT']=at-data_at+31
    mapping=MAP_LOAD_LAYOUT[version,name]
    for define,source,size in [('PATCH_FILE_OPEN','patch_file_open',44),('PATCH_FILE_CLOSE','patch_file_close',28),('PATCH_FILE_READ','patch_file_read',48),('COMPARE_PATCH_VERSION','compare_strings_words',161)]:
        rows=[r for r in ENGINE_HELPER_LAYOUTS if r['source']==source]
        if len(rows)!=1 or rows[0]['size']!=size:raise ValueError('Wrong complete validator callee')
        r=rows[0];es=[e for e in r['editions'] if (e['version'],e['name'])==(version,name)]
        if len(es)!=1 or es[0].get('size',size)!=size:raise ValueError('Wrong validator callee edition')
        target=mapping[0]+mapping[3]-0x40c4+r['offset']+es[0].get('offset_delta',0)
        if not 0<=target<=layout.code_size-size:raise ValueError('Validator callee outside CODE')
        out[define]=target
    return out


VOICE_INIT_DATA_ANCHORS = {('retail-1.00', 'LAART000.DAT'): (12964,
                                   1336,
                                   '0924424dcd85409a806be62cc1e2219c700a7fa29c709e586fb1c8794de6d8e4'),
 ('retail-1.00', 'LTART000.DAT'): (12864,
                                   1324,
                                   '060e01bf8a139d81228d8ea7edd41713779cf1ae1cc4db2910854840d30908eb'),
 ('patched-1994-11-04', 'LAART000.DAT'): (21332,
                                          1336,
                                          '6c2e43d9546a0b5cc8e412688305b216abb2b0d838b924d781449caff675e18d'),
 ('patched-1994-11-04', 'LTART000.DAT'): (21564,
                                          1324,
                                          '4d819cc3857ddc1ff68bdd58ddccf8bdeb8aac97a87ec9bfc76fe30794cfc428')}

def voice_initializer_targets(blob,manifest,version,name):
    """Bound callback words through an independent complete initialized-data block."""
    if blob is None or hashlib.sha256(blob).hexdigest()!=TARGETS.get((version,name)):
        raise ValueError('Voice initialization requires a pinned reference')
    layout,pages,data_at=parse(blob)
    start,size,sha=VOICE_INIT_DATA_ANCHORS[version,name]
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if len(images)!=1:raise ValueError('Missing unique voice data image')
    rows=[]
    for piece in images[0]['pieces']:
        assembly=manifest['assemblies'][piece['assembly']]
        if assembly['source']=='src/game/runtime_voice_music_fpu_data.asm':rows.append((piece,assembly))
    if len(rows)!=1:raise ValueError('Missing unique complete voice data block')
    piece,assembly=rows[0];physical=data_at+layout.code_pages*4096+start
    stored=(layout.data_pages-1)*4096+layout.final_page_size
    if (layout.data_pages<1 or not 1<=layout.final_page_size<=4096 or stored>layout.data_size
            or data_at+layout.code_pages*4096+stored>len(blob)
            or start<0 or start+size>stored or size<136
            or piece['start']!=0 or piece['size']!=size or assembly['size']!=size
            or piece['offset']!=physical or hashlib.sha256(blob[physical:physical+size]).hexdigest()!=sha):
        raise ValueError('Complete voice data anchor differs or exceeds stored DATA')
    if blob[physical+84:physical+136]!=bytes(52) or (start+84)%4:
        raise ValueError('Voice callback region differs or is unaligned')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+start+84,52)
    state=music_note_record_base(blob,version,name)+640
    if state%4 or state<stored or state+4>layout.data_size:
        raise ValueError('Voice IO state outside aligned bounded BSS')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+state,4)
    targets={'STATE_F5DBC':state,'STATE_32F8':start+84}
    targets.update({f'STATE_{0x32fc+i*4:X}':start+88+i*4 for i in range(11)})
    if any(v>0xffff for k,v in targets.items() if k!='STATE_F5DBC'):
        raise ValueError('Voice callback operand exceeds DATA record width')
    return targets


def voice_callback_setter_target(blob,manifest,version,name,source='set_voice_callback_alternate'):
    """Select either complete setter, retaining its exact original entry."""
    if source not in ('set_voice_callback','set_voice_callback_alternate'):
        raise ValueError('Unknown callback setter source')
    if blob is None or hashlib.sha256(blob).hexdigest()!=TARGETS.get((version,name)):
        raise ValueError('Callback setter requires a pinned reference')
    rows=[r for r in ENGINE_HELPER_LAYOUTS if r['source']==source]
    if len(rows)!=1 or rows[0]['size']!=40 or rows[0]['fields']!=[]:
        raise ValueError('Missing unique complete alternate callback setter')
    row=rows[0];editions=[e for e in row['editions'] if (e['version'],e['name'])==(version,name)]
    if len(editions)!=1 or editions[0].get('size',40)!=40 or editions[0].get('fields',[])!=[] or editions[0].get('calls',{})!={}:
        raise ValueError('Invalid complete callback setter edition')
    layout,pages,data_at=parse(blob);mapping=MAP_LOAD_LAYOUT[version,name]
    target=mapping[0]+mapping[3]-0x40c4+row['offset']+editions[0].get('offset_delta',0)
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if len(images)!=1:raise ValueError('Missing callback setter image')
    pieces=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces']
            if manifest['assemblies'][p['assembly']]['source']=='src/game/'+source+'.asm']
    if len(pieces)!=1:raise ValueError('Missing unique alternate setter placement')
    piece,assembly=pieces[0]
    template=bytes.fromhex('5589e55389c3833800740485d2750b669cfa8913669d31c0eb05b8010000008d65fc5b5dc38d4000')
    if (not 0<=target<=min(layout.code_size,len(blob)-data_at)-40
            or piece['start']!=0 or piece['size']!=40 or assembly['size']!=40 or piece['offset']!=data_at+target
            or blob[data_at+target:data_at+target+40]!=template):
        raise ValueError('Complete alternate setter or canonical entry differs')
    require_no_intersecting_fixups(pages,target,40)
    return target




PORT_READER_CODE_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/read_port_byte.asm': (144608,
                                                                          8,
                                                                          'c2fea8efd05d30a531673734e1bbf8b5af3c162cfae6bbad9160aab020bb54fc'),
                                          'src/game/voice_support_35c58.asm': (219944,
                                                                               9,
                                                                               '2cfcf08c43044e1ff2f75d7ca28b346b5358a798452febc17a997033f4c9730b')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/read_port_byte.asm': (112896,
                                                                          8,
                                                                          'c2fea8efd05d30a531673734e1bbf8b5af3c162cfae6bbad9160aab020bb54fc'),
                                          'src/game/voice_support_35c58.asm': (188184,
                                                                               9,
                                                                               '2cfcf08c43044e1ff2f75d7ca28b346b5358a798452febc17a997033f4c9730b')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/read_port_byte.asm': (144976,
                                                                   8,
                                                                   'c2fea8efd05d30a531673734e1bbf8b5af3c162cfae6bbad9160aab020bb54fc'),
                                   'src/game/voice_support_35c58.asm': (220248,
                                                                        9,
                                                                        '2cfcf08c43044e1ff2f75d7ca28b346b5358a798452febc17a997033f4c9730b')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/read_port_byte.asm': (112976,
                                                                   8,
                                                                   'c2fea8efd05d30a531673734e1bbf8b5af3c162cfae6bbad9160aab020bb54fc'),
                                   'src/game/voice_support_35c58.asm': (188216,
                                                                        9,
                                                                        '2cfcf08c43044e1ff2f75d7ca28b346b5358a798452febc17a997033f4c9730b')}}
PORT_READER_SIZES={'read_port_byte':8,'voice_support_35c58':9}


def require_port_reader_editions(row):
    size=PORT_READER_SIZES[row['source']];editions=row.get('editions',[]);keys=[(e.get('version'),e.get('name')) for e in editions]
    if (type(row.get('size')) is not int or row['size']!=size or row.get('fields')!=[] or
            len(keys)!=4 or len(set(keys))!=4 or set(keys)!=set(PORT_READER_CODE_ANCHORS) or
            any(type(e.get('size',size)) is not int or e.get('size',size)!=size or e.get('fields',[])!=[] or e.get('calls',{})!={} for e in editions)):
        raise ValueError('Port readers require four unique complete editions without external operands')


def port_reader_context(blob,manifest,version,name):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:raise ValueError('Port readers require a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):raise ValueError('Port reader image identity differs')
    layout,pages,data_at=parse(blob);starts={}
    for source,(at,size,digest) in PORT_READER_CODE_ANCHORS[key].items():
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(rows)!=1:raise ValueError('Missing unique complete port reader context')
        p,a=rows[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=min(layout.code_size,len(blob)-data_at)-size:raise ValueError('Sliced or displaced port reader context')
        if hashlib.sha256(blob[data_at+at:data_at+at+size]).hexdigest()!=digest:raise ValueError('Complete port reader context differs')
        require_canonical_page_fixups(pages,at,size,{})
        starts[source]=at
    return starts


def qualify_port_reader(fragment,row,edition,start,version,name,blob):
    from omf_leaf import PORT_READER_TEMPLATES
    from build_c import inline_assembly_ranges,c_byte_kinds
    entry=REPLACEMENTS['src/game/'+row['source']+'.asm'];size=PORT_READER_SIZES[row['source']]
    kinds=c_byte_kinds(entry)
    if (type(fragment) is not bytes or fragment!=PORT_READER_TEMPLATES[entry['symbol']] or len(fragment)!=size or
            inline_assembly_ranges(entry)!=[[3,size-5]] or kinds.count(1)!=5 or kinds.count(3)!=size-5):
        raise ValueError('Wrong complete port reader or inline attribution')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    starts=port_reader_context(blob,manifest,version,name)
    if start!=starts['src/game/'+row['source']+'.asm']:raise ValueError('Displaced port reader public')


CALLBACK_SETTER_CODE_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/set_voice_callback.asm': (218204,
                                                                              40,
                                                                              '8f640d557a0710f0abf9231f2422eb5da925409b2c33a12599b9aae98645e3c2'),
                                          'src/game/set_voice_callback_alternate.asm': (218244,
                                                                                        40,
                                                                                        '8f640d557a0710f0abf9231f2422eb5da925409b2c33a12599b9aae98645e3c2'),
                                          'src/game/voice_support_355dc.asm': (218284,
                                                                               56,
                                                                               'ef7ead1aea845d1307998db12a0e75b038f752976213b3d7b841bebe75f1ae79'),
                                          'src/game/voice_support_35614.asm': (218340,
                                                                               56,
                                                                               'e63aabbe4afecd27ff320f89fbf61bfc52ab367c572d649afcb27d005b19969a'),
                                          'src/game/voice_support_3564c.asm': (218396,
                                                                               56,
                                                                               'e7eaedae1799b020e75721fa28d11d5e65ea7f7d08d10253e45e54d39dd564c8'),
                                          'src/game/voice_support_35684.asm': (218452,
                                                                               68,
                                                                               '6918f16d2ce32909163bfa97299c3ad19d54668c1becc012476f2478647827b6'),
                                          'src/game/voice_support_356c8.asm': (218520,
                                                                               32,
                                                                               '2c096ac42d13ca6f3a5450d5f1d1c751ab5c317c3246fd728039bd04e5de6cbc'),
                                          'src/game/voice_support_356e8.asm': (218552,
                                                                               32,
                                                                               'aad02b12d69012c6028675ae755563559587073bca1d9af2626921873c31954f'),
                                          'src/game/voice_support_35708.asm': (218584,
                                                                               32,
                                                                               '066caffb432f066b6c5b01691c0ffb12235ee9555290dd48a3e8227b9e1c20ad')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/set_voice_callback.asm': (186444,
                                                                              40,
                                                                              '8f640d557a0710f0abf9231f2422eb5da925409b2c33a12599b9aae98645e3c2'),
                                          'src/game/set_voice_callback_alternate.asm': (186484,
                                                                                        40,
                                                                                        '8f640d557a0710f0abf9231f2422eb5da925409b2c33a12599b9aae98645e3c2'),
                                          'src/game/voice_support_355dc.asm': (186524,
                                                                               56,
                                                                               'd3ac3da47996639862e1cfba90f585c08322121db7eed70998f7dae339b63612'),
                                          'src/game/voice_support_35614.asm': (186580,
                                                                               56,
                                                                               'd7e2d2c36c9e302b2e0b202c8e307e8f8a881110bc8bbb31f7e6c1498828a8bf'),
                                          'src/game/voice_support_3564c.asm': (186636,
                                                                               56,
                                                                               '759951f79beab3bbf0c77cf7e45ce84feb2ba1a14860b74dfbdee65a49bc1926'),
                                          'src/game/voice_support_35684.asm': (186692,
                                                                               68,
                                                                               '3b54073b36a48335eb9b4fdbf7513aa16aa1f7acd21685ee2fffb05ab801265e'),
                                          'src/game/voice_support_356c8.asm': (186760,
                                                                               32,
                                                                               '8b6596d5d3a09d4afc35c93d02f3114331f713655263853f65111ddba3c486f1'),
                                          'src/game/voice_support_356e8.asm': (186792,
                                                                               32,
                                                                               'acd4f06be63888c0e7c2a2c8081a01515990b41a28214564e6c882014f926e81'),
                                          'src/game/voice_support_35708.asm': (186824,
                                                                               32,
                                                                               '5d7dd34579a2c14082181e440f32ccb6dafa6f69243c9289d81fa1dee576434d')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/set_voice_callback.asm': (218508,
                                                                       40,
                                                                       '8f640d557a0710f0abf9231f2422eb5da925409b2c33a12599b9aae98645e3c2'),
                                   'src/game/set_voice_callback_alternate.asm': (218548,
                                                                                 40,
                                                                                 '8f640d557a0710f0abf9231f2422eb5da925409b2c33a12599b9aae98645e3c2'),
                                   'src/game/voice_support_355dc.asm': (218588,
                                                                        56,
                                                                        '69ab10bc87232d20539542f5431c117f9d890391dadc0b52405efcb665a39cf9'),
                                   'src/game/voice_support_35614.asm': (218644,
                                                                        56,
                                                                        '6dca29c1a67a1883444f828ff93bbdfcc87607ad2ee77485387db1135524fb04'),
                                   'src/game/voice_support_3564c.asm': (218700,
                                                                        56,
                                                                        'bb988079be0065483990a3ec297bb6eae6da411607c36941dbfcee7b091c2256'),
                                   'src/game/voice_support_35684.asm': (218756,
                                                                        68,
                                                                        '0d8f84a5894f7d72f7775b4f2944a634f6dde3f5d485779e247b67e647182a91'),
                                   'src/game/voice_support_356c8.asm': (218824,
                                                                        32,
                                                                        '1cd714f3ef0e2bcef61ea62bc401d865386de58a35122ced6e3d0bfcd33d3f42'),
                                   'src/game/voice_support_356e8.asm': (218856,
                                                                        32,
                                                                        '625ef3f45fd3de853f281131fe0a6584517f9f493912dac0954b302accf34901'),
                                   'src/game/voice_support_35708.asm': (218888,
                                                                        32,
                                                                        '3a46d0500cfa7c22b6a1ff8b4315f7452dd0858c7262040372d343fc30c96462')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/set_voice_callback.asm': (186476,
                                                                       40,
                                                                       '8f640d557a0710f0abf9231f2422eb5da925409b2c33a12599b9aae98645e3c2'),
                                   'src/game/set_voice_callback_alternate.asm': (186516,
                                                                                 40,
                                                                                 '8f640d557a0710f0abf9231f2422eb5da925409b2c33a12599b9aae98645e3c2'),
                                   'src/game/voice_support_355dc.asm': (186556,
                                                                        56,
                                                                        'bb4cdadb307fdb9908b9c9c0337217220cfc056a918edf18c05b2edee18b3984'),
                                   'src/game/voice_support_35614.asm': (186612,
                                                                        56,
                                                                        '94d25364d526bdc275be51b4f5972e98f723a10421df991128c77ed52abad280'),
                                   'src/game/voice_support_3564c.asm': (186668,
                                                                        56,
                                                                        'a1d59abaf310f0e0d95f023b912d9e5024581a0ceb75fac356a0967f1db2e675'),
                                   'src/game/voice_support_35684.asm': (186724,
                                                                        68,
                                                                        'd92a4264f5fa3cc2012d9ea16f52f8faf167cf2a7568ebb4f09a4454485fbaac'),
                                   'src/game/voice_support_356c8.asm': (186792,
                                                                        32,
                                                                        'a5a2eef217d59fedbbb7a3356b8234b80a342e0bb1d1fd1e938a929567ec40b6'),
                                   'src/game/voice_support_356e8.asm': (186824,
                                                                        32,
                                                                        '216df20fc8d0f2569af8e563525606fef029166d78323f57112c71e71bdebbcf'),
                                   'src/game/voice_support_35708.asm': (186856,
                                                                        32,
                                                                        'b1f91bef18d26f29e634a32dd424c9b39465d793632681fea0ab0fc4ec6566c0')}}
CALLBACK_SETTER_SOURCES=('set_voice_callback','set_voice_callback_alternate')


def require_callback_setter_editions(row):
    editions=row.get('editions',[]);keys=[(e.get('version'),e.get('name')) for e in editions]
    if (row.get('source') not in CALLBACK_SETTER_SOURCES or type(row.get('size')) is not int or row['size']!=40 or
            row.get('fields')!=[] or len(keys)!=4 or len(set(keys))!=4 or set(keys)!=set(CALLBACK_SETTER_CODE_ANCHORS) or
            any(type(e.get('size',40)) is not int or e.get('size',40)!=40 or e.get('fields',[])!=[] or e.get('calls',{})!={} for e in editions)):
        raise ValueError('Callback setters require four unique complete editions without external operands')


def callback_setter_context(blob,manifest,version,name):
    from omf_leaf import VOICE_CALLBACK_WRAPPER_BINDINGS,VOICE_INSTALLER_BINDINGS
    caller_bindings={**VOICE_INSTALLER_BINDINGS,**VOICE_CALLBACK_WRAPPER_BINDINGS}
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('Callback setters require a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):raise ValueError('Callback setter image identity differs')
    layout,pages,data_at=parse(blob);starts={};code={}
    base=voice_initializer_targets(blob,manifest,version,name)['STATE_32FC']
    for source,(at,size,digest) in CALLBACK_SETTER_CODE_ANCHORS[key].items():
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(rows)!=1:raise ValueError('Missing unique complete callback setter context')
        p,a=rows[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=min(layout.code_size,len(blob)-data_at)-size:
            raise ValueError('Sliced or displaced callback setter context')
        code[source]=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code[source]).hexdigest()!=digest:raise ValueError('Complete callback setter context differs')
        starts[source]=at
    for source,at in starts.items():
        expected={}
        if source.startswith('src/game/voice_support_'):
            role=Path(source).stem.removeprefix('voice_support_')
            for b in caller_bindings[role]:
                if b.kind=='abs32':
                    target=base+b.symbol_addend
                    if not 0<=b.symbol_addend<=40 or b.symbol_addend%4 or int.from_bytes(code[source][b.offset:b.offset+4],'little')!=target:
                        raise ValueError('Callback caller does not address its independent word slot')
                    expected[b.offset]=(2,target,2)
                else:
                    target=starts[b.target_source]
                    if int.from_bytes(code[source][b.offset:b.offset+4],'little',signed=True)!=target-(at+b.offset+4):
                        raise ValueError('Callback caller does not call the canonical setter entry')
        require_canonical_page_fixups(pages,at,len(code[source]),expected)
    return starts


def qualify_callback_setter(fragment,row,edition,start,version,name,blob):
    from omf_leaf import CALLBACK_STORE_TEMPLATE
    from build_c import inline_assembly_ranges,c_byte_kinds
    entry=REPLACEMENTS['src/game/'+row['source']+'.asm']
    kinds=c_byte_kinds(entry)
    if type(fragment) is not bytes or fragment!=CALLBACK_STORE_TEMPLATE or inline_assembly_ranges(entry)!=[[15,7]] or kinds.count(1)!=33 or kinds.count(3)!=7:
        raise ValueError('Wrong complete callback setter or inline attribution')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    starts=callback_setter_context(blob,manifest,version,name)
    if start!=starts['src/game/'+row['source']+'.asm']:raise ValueError('Displaced callback setter public')


VOICE_STARTUP_CODE_ANCHORS = {('retail-1.00', 'LAART000.DAT'): {'voice_support_35c70': [220272,
                                                           36,
                                                           '0c29ac24102bdc7294ca5d07faa741950726c91a198c92414978dbcbe163ea56'],
                                   'voice_support_35c94': [220308,
                                                           40,
                                                           '6b1c274c7aad6347b49e2b88668fc2274286487766610d517af5a1c7654d6bb2'],
                                   'voice_support_35ee4': [220900,
                                                           300,
                                                           'b4400c90babbf666dc7aca8e4600f8f106e03f3009d843dd9ed28f28c1bdec22'],
                                   'voice_support_355dc': [218588,
                                                           56,
                                                           '69ab10bc87232d20539542f5431c117f9d890391dadc0b52405efcb665a39cf9']},
 ('retail-1.00', 'LTART000.DAT'): {'voice_support_35c70': [188240,
                                                           36,
                                                           '5da55c32e57aff76d3c66f961389181ae751d8ce9378cf487feecb18799096a0'],
                                   'voice_support_35c94': [188276,
                                                           40,
                                                           '96708e67a8a1ac5c4215f819049f2ad668da7786a79a8fff8157a416a6559a3a'],
                                   'voice_support_35ee4': [188868,
                                                           300,
                                                           '65c8b46477bac512b315ace81281ce3fddbd104c38ad79c357530b63c17331c9'],
                                   'voice_support_355dc': [186556,
                                                           56,
                                                           'bb4cdadb307fdb9908b9c9c0337217220cfc056a918edf18c05b2edee18b3984']},
 ('patched-1994-11-04', 'LAART000.DAT'): {'voice_support_35c70': [219968,
                                                                  36,
                                                                  '1b933ae673e1038a737c791ecf2ce6bd0bbce3801f823310e21999bf65119670'],
                                          'voice_support_35c94': [220004,
                                                                  40,
                                                                  '93b138013d3b49745f91c212a0ceb419ff0f25a932a135d78bf880eb692af9b7'],
                                          'voice_support_35ee4': [220596,
                                                                  300,
                                                                  '437b478d007bbdf15413204dcfdc454128620c44debfcc86673ea9ac10d70602'],
                                          'voice_support_355dc': [218284,
                                                                  56,
                                                                  'ef7ead1aea845d1307998db12a0e75b038f752976213b3d7b841bebe75f1ae79']},
 ('patched-1994-11-04', 'LTART000.DAT'): {'voice_support_35c70': [188208,
                                                                  36,
                                                                  '06cc9a17d9c62fe476a6f4800f763d462b05b862106637a82713afab8fcfab95'],
                                          'voice_support_35c94': [188244,
                                                                  40,
                                                                  'ff9835843adf10c6275f7a86e595ba6b17734e0f5855d928c1783f5a7cb0d37e'],
                                          'voice_support_35ee4': [188836,
                                                                  300,
                                                                  '97e948930bc5724cc7f094bf987ab2999786678c9d736027059ebb76daedc825'],
                                          'voice_support_355dc': [186524,
                                                                  56,
                                                                  'd3ac3da47996639862e1cfba90f585c08322121db7eed70998f7dae339b63612']}}

def voice_startup_targets(blob,manifest,version,name):
    """Resolve startup state and complete foreign CODE entries independently."""
    if blob is None or hashlib.sha256(blob).hexdigest()!=TARGETS.get((version,name)):
        raise ValueError('Voice startup requires a pinned reference')
    layout,pages,data_at=parse(blob)
    base=voice_initializer_targets(blob,manifest,version,name)['STATE_32FC']-88
    note=music_note_record_base(blob,version,name)
    targets={'STATE_36EC':base+(1096 if name=='LAART000.DAT' else 1084),
             'STATE_336C':base+200,'STATE_F5DA9':note+621,'STATE_F5DAA':note+622}
    stored=(layout.data_pages-1)*4096+layout.final_page_size
    for symbol,width in [('STATE_36EC',1),('STATE_336C',4),('STATE_F5DA9',1),('STATE_F5DAA',1)]:
        target=targets[symbol]
        if target<0 or target+width>layout.data_size or (symbol in ('STATE_36EC','STATE_336C') and (target+width>stored or target>0xffff)) or (symbol in ('STATE_F5DA9','STATE_F5DAA') and target<stored):
            raise ValueError('Voice startup field outside its independent DATA/BSS bounds')
        require_no_intersecting_fixups(pages,layout.code_pages*4096+target,width)
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if len(images)!=1:raise ValueError('Missing unique voice startup image')
    aliases={'voice_support_35c70':'FUNCTION_35C70','voice_support_35c94':'FUNCTION_35C94',
             'voice_support_35ee4':'CODE_35EE4','voice_support_355dc':'FUNCTION_355DC'}
    for source,(start,size,sha) in VOICE_STARTUP_CODE_ANCHORS[version,name].items():
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']=='src/game/'+source+'.asm']
        if len(rows)!=1:raise ValueError('Missing unique complete startup CODE anchor')
        piece,assembly=rows[0]
        if (not 0<=start<=min(layout.code_size,len(blob)-data_at)-size
                or piece['start']!=0 or piece['size']!=size or assembly['size']!=size or piece['offset']!=data_at+start
                or hashlib.sha256(blob[data_at+start:data_at+start+size]).hexdigest()!=sha):
            raise ValueError('Complete startup CODE anchor or entry differs')
        targets[aliases[source]]=start
    if set(targets)!=set(('STATE_36EC','STATE_336C','STATE_F5DA9','STATE_F5DAA',*aliases.values())):
        raise ValueError('Incomplete startup CODE roles')
    return targets


DMA_ERROR_DATA_ANCHORS = {('retail-1.00', 'LAART000.DAT'): (10092,
                                   2372,
                                   '68582b86a0c3ecb8e5557883d7dcdcf12f75897403cfc90640607f342d45b9da'),
 ('retail-1.00', 'LTART000.DAT'): (9992,
                                   2372,
                                   '0ca15880b5a1806702510ce97ce044b5c05fc22a96007de4decd857660370faa'),
 ('patched-1994-11-04', 'LAART000.DAT'): (18460,
                                          2372,
                                          '5dba9d25a0b53a6972f643ac602bcc5e98f189f511a71c42a2f6dd6a207c5209'),
 ('patched-1994-11-04', 'LTART000.DAT'): (18692,
                                          2372,
                                          '8aba961d4522f56a375ec59c18609e97a18f3af12cb3f13d6dbf0b2cee6e13dd')}

def dma_validator_targets(blob,manifest,version,name):
    """Anchor the complete eight-channel CODE table and separate DATA error word."""
    if blob is None or hashlib.sha256(blob).hexdigest()!=TARGETS.get((version,name)):
        raise ValueError('DMA validation requires a pinned reference')
    layout,pages,data_at=parse(blob)
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if len(images)!=1:raise ValueError('Missing unique DMA image')
    def locate(source,size):
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(rows)!=1:raise ValueError('Missing unique complete DMA anchor')
        piece,assembly=rows[0]
        if piece['start']!=0 or piece['size']!=size or assembly['size']!=size:raise ValueError('Sliced or incomplete DMA anchor')
        return piece['offset']
    table=locate('src/game/dma_channel_descriptors.asm',256)-data_at
    if (table%4 or not 0<=table<=min(layout.code_size,len(blob)-data_at)-256
            or hashlib.sha256(blob[data_at+table:data_at+table+256]).hexdigest()!='e0831cc677e720e64523893974b6c63d036b186bfe403464bd2d7aba932916a2'):
        raise ValueError('Complete DMA table differs or exceeds CODE')
    require_no_intersecting_fixups(pages,table,256)
    start,size,sha=DMA_ERROR_DATA_ANCHORS[version,name]
    data_start=data_at+layout.code_pages*4096
    stored=(layout.data_pages-1)*4096+layout.final_page_size
    parent=locate('src/game/runtime_file_and_opl_data.asm',2372)
    if (size!=2372 or layout.data_pages<1 or not 1<=layout.final_page_size<=4096 or stored>layout.data_size
            or data_start+stored>len(blob) or start<0 or start+size>stored or parent!=data_start+start
            or hashlib.sha256(blob[parent:parent+size]).hexdigest()!=sha):
        raise ValueError('Complete DMA error parent differs or exceeds DATA')
    error=start+120
    if error%4 or error>0xffff or error+4>layout.data_size or blob[data_start+error:data_start+error+4]!=bytes(4):
        raise ValueError('DMA error outside aligned zero-initialized DATA')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+error,4)
    return {'DMA_CHANNELS':table,'DMA_ERROR':error}

MUSIC_OPERATION04_BACKEND_HASHES={('patched-1994-11-04', 'LAART000.DAT'): '0622dc554a0b2d79515365bdb4739ce3a74f6724463cae18b3779a96d3e0b8dc',
 ('patched-1994-11-04', 'LTART000.DAT'): '0c5bca74a876829ff2fdd2e68ca4c76d4633d65ba9fcf2c4a17f492228466c64',
 ('retail-1.00', 'LAART000.DAT'): 'a3bec8599ab72cf00357ec49f8df45ed9bb5210dc3e6a9a23f9b39e47bb8513f',
 ('retail-1.00', 'LTART000.DAT'): '8bd2dc0b059aaad5f3983277cf3d1dbd8ef0a457cb3a7a74d94dd3b92de468b9'}
MUSIC_OPERATION04_BACKEND_FIELDS=[{'delta': None,
  'sites': [42, 775, 1315, 1338, 1353, 1393, 2065],
  'symbol': 'STATE_1FEC',
  'target': 2,
  'width': 2},
 {'delta': None,
  'sites': [55, 710, 783, 1431, 1691, 1854, 1907, 2088, 2304],
  'symbol': 'STATE_EF1D0',
  'target': 2,
  'width': 4},
 {'delta': None,
  'sites': [147, 156, 698, 720, 735, 1913, 1923, 1938, 2310, 2328],
  'symbol': 'STATE_EF218',
  'target': 2,
  'width': 4},
 {'delta': None, 'sites': [203, 1658, 1993], 'symbol': 'STATE_EF21C', 'target': 2, 'width': 4},
 {'delta': 0, 'sites': [293], 'symbol': 'CODE_2B608', 'target': 1, 'width': 4},
 {'delta': None,
  'sites': [317,
            368,
            425,
            528,
            565,
            607,
            659,
            814,
            840,
            879,
            913,
            984,
            1019,
            1037,
            1055,
            1073,
            1094,
            1165,
            1201,
            1256,
            1361,
            1409,
            1482,
            1885,
            1971,
            2225,
            2253],
  'symbol': 'STATE_2000',
  'target': 2,
  'width': 2},
 {'delta': None, 'sites': [765, 1297, 1488], 'symbol': 'STATE_1FF4', 'target': 2, 'width': 2},
 {'delta': None, 'sites': [874, 951, 1133, 1228], 'symbol': 'STATE_EF1D8', 'target': 2, 'width': 4},
 {'delta': None, 'sites': [892, 1209, 1288, 1899], 'symbol': 'STATE_1FFC', 'target': 2, 'width': 2},
 {'delta': None, 'sites': [1116, 1437, 1696, 1849], 'symbol': 'STATE_EF1D4', 'target': 2, 'width': 4},
 {'delta': None,
  'sites': [1306, 1327, 1372, 1399, 1468, 2059],
  'symbol': 'STATE_1FF0',
  'target': 2,
  'width': 2},
 {'delta': None, 'sites': [1380, 2048], 'symbol': 'STATE_1FF8', 'target': 2, 'width': 2},
 {'delta': None, 'sites': [1425, 1448, 1740, 1788, 1806], 'symbol': 'STATE_1FE8', 'target': 2, 'width': 2},
 {'delta': 28, 'sites': [2033], 'symbol': 'CODE_2B624', 'target': 1, 'width': 4},
 {'delta': -248, 'sites': [2193], 'symbol': 'MIDI_PAYLOAD_LENGTHS', 'target': 1, 'width': 4},
 {'delta': 297, 'sites': [0], 'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4},
 {'delta': 353, 'sites': [4], 'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4},
 {'delta': 410, 'sites': [8], 'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4},
 {'delta': 467, 'sites': [12], 'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4},
 {'delta': 559, 'sites': [16], 'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4},
 {'delta': 601, 'sites': [20], 'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4},
 {'delta': 643, 'sites': [24], 'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4}]
MUSIC_OPERATION04_FIELDS=[{'delta': None, 'sites': [36], 'symbol': 'MUSIC_DEVICE', 'target': 2, 'width': 2},
 {'delta': 0, 'sites': [49], 'symbol': 'MUSIC_OPERATION_04_TABLE', 'target': 1, 'width': 4},
 {'delta': None, 'sites': [81, 99], 'symbol': 'MUSIC_ERROR', 'target': 2, 'width': 2},
 {'delta': 53, 'sites': [0], 'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4},
 {'delta': 53, 'sites': [4], 'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4},
 {'delta': 53, 'sites': [8], 'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4},
 {'delta': 53, 'sites': [12], 'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4},
 {'delta': 53, 'sites': [16], 'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4},
 {'delta': 53, 'sites': [20], 'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4},
 {'delta': 87, 'sites': [24], 'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4},
 {'delta': 87, 'sites': [28], 'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4}]

SELECT_MUSIC_HELPER_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/configure_music_callbacks_0.asm': (149068,
                                                                                       180,
                                                                                       '4c34468996125241b44b6e79da7b61a8fb643784003b4c3e4f00a86801d41aee'),
                                          'src/game/configure_music_callbacks_1.asm': (149248,
                                                                                       160,
                                                                                       '8b3f69932e3dc08b3fdfca71bcd230d4d396904f0b39f04a6abf5a12883b8a64'),
                                          'src/game/configure_music_callbacks_2.asm': (149408,
                                                                                       128,
                                                                                       'c0101c7539caa732f4e4bb65aedd6a79b7a7038340bbb48303e8ea8c4161cdfa')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/configure_music_callbacks_0.asm': (117356,
                                                                                       180,
                                                                                       'c3b7d8ff6a5881fb2c6742eff3a60a493b8f870738cc54b3e8a19fa4aadab6cc'),
                                          'src/game/configure_music_callbacks_1.asm': (117536,
                                                                                       160,
                                                                                       'd0996fdd0bfb9ac60009cf87bf75daad7b2d34bb53401383a6719c9f6599725e'),
                                          'src/game/configure_music_callbacks_2.asm': (117696,
                                                                                       128,
                                                                                       '6b3328e7b46f9923926ad84f28e5cf4c973f34d9a50903b10da913ac916fd2a5')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/configure_music_callbacks_0.asm': (149436,
                                                                                180,
                                                                                'eb62880a4d1a57be1f258ace4cfdc9791b446c2b30efebb38acd4c959efe7996'),
                                   'src/game/configure_music_callbacks_1.asm': (149616,
                                                                                160,
                                                                                'e8fbfef5fa21844974c6570938ffb6d63d39fcdadaa59e57007436321f549f9a'),
                                   'src/game/configure_music_callbacks_2.asm': (149776,
                                                                                128,
                                                                                '4bd2fe87685df753a8908c68e3032f6b5ac0138b082298a63688b849649eb776')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/configure_music_callbacks_0.asm': (117436,
                                                                                180,
                                                                                '8541707ef8c6bb2928a2a322859fdaf487b105e8603dd1390fa1e1e07239397e'),
                                   'src/game/configure_music_callbacks_1.asm': (117616,
                                                                                160,
                                                                                'aae7812ad12911a452a594de2bc15ec413aad547d017450db54823a502edd42c'),
                                   'src/game/configure_music_callbacks_2.asm': (117776,
                                                                                128,
                                                                                'a5f6d13e4820b846b34c5e22c1d274dbaec3a50cb166dc7330c2a70687d30a3c')}}
SELECT_MUSIC_HELPER_ROLES={'src/game/configure_music_callbacks_0.asm': ((27, 2, 2),
                                              (43, 1, 4),
                                              (50, 1, 4),
                                              (57, 1, 4),
                                              (64, 1, 4),
                                              (71, 1, 4),
                                              (126, 1, 4),
                                              (133, 1, 4),
                                              (168, 2, 2)),
 'src/game/configure_music_callbacks_1.asm': ((28, 2, 2),
                                              (36, 1, 4),
                                              (43, 1, 4),
                                              (50, 1, 4),
                                              (57, 1, 4),
                                              (64, 1, 4),
                                              (71, 1, 4),
                                              (78, 1, 4),
                                              (116, 1, 4),
                                              (123, 1, 4),
                                              (150, 2, 2)),
 'src/game/configure_music_callbacks_2.asm': ((27, 2, 2),
                                              (36, 1, 4),
                                              (43, 1, 4),
                                              (50, 1, 4),
                                              (57, 1, 4),
                                              (64, 1, 4),
                                              (71, 1, 4),
                                              (78, 1, 4),
                                              (117, 2, 2))}
SELECT_MUSIC_FIELDS=[{'delta': None, 'sites': [36], 'symbol': 'MUSIC_DEVICE', 'target': 2, 'width': 2},
 {'delta': 0, 'sites': [49], 'symbol': 'SELECT_MUSIC_DEVICE_TABLE', 'target': 1, 'width': 4},
 {'delta': 4600, 'sites': [54, 66, 78], 'symbol': 'MUSIC_CONFIGURATION', 'target': 2, 'width': 4},
 {'delta': None, 'sites': [101], 'symbol': 'MUSIC_ERROR', 'target': 2, 'width': 2},
 {'delta': 53, 'sites': [0], 'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4},
 {'delta': 53, 'sites': [4], 'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4},
 {'delta': 53, 'sites': [8], 'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4},
 {'delta': 65, 'sites': [12], 'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4},
 {'delta': 65, 'sites': [16], 'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4},
 {'delta': 77, 'sites': [20], 'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4},
 {'delta': 89, 'sites': [24], 'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4},
 {'delta': 89, 'sites': [28], 'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4}]

DISPATCH_ERROR_FIELDS=[{'delta': 0, 'sites': [44, 65], 'symbol': 'MUSIC_ERROR_MESSAGE_TABLE', 'target': 1, 'width': 4},
 {'delta': None, 'sites': [49], 'symbol': 'MUSIC_ERROR', 'target': 2, 'width': 2},
 {'delta': None, 'sites': [70], 'symbol': 'MUSIC_OK_MESSAGE', 'target': 2, 'width': 2},
 {'delta': None, 'sites': [76], 'symbol': 'MUSIC_DRIVER_ERROR_MESSAGE', 'target': 2, 'width': 2},
 {'delta': None, 'sites': [82], 'symbol': 'INVALID_MUSIC_DEVICE_MESSAGE', 'target': 2, 'width': 2},
 {'delta': None, 'sites': [88], 'symbol': 'INVALID_MUSIC_FILE_MESSAGE', 'target': 2, 'width': 2},
 {'delta': None, 'sites': [94], 'symbol': 'MUSIC_ERROR_MESSAGE_4', 'target': 2, 'width': 2},
 {'delta': None, 'sites': [100], 'symbol': 'MUSIC_ERROR_MESSAGE_5', 'target': 2, 'width': 2},
 {'delta': None, 'sites': [106], 'symbol': 'UNKNOWN_MUSIC_ERROR_MESSAGE', 'target': 2, 'width': 2},
 {'delta': 48, 'sites': [0], 'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4},
 {'delta': 48, 'sites': [4], 'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4},
 {'delta': 69, 'sites': [8], 'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4},
 {'delta': 75, 'sites': [12], 'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4},
 {'delta': 81, 'sites': [16], 'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4},
 {'delta': 87, 'sites': [20], 'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4},
 {'delta': 93, 'sites': [24], 'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4},
 {'delta': 99, 'sites': [28], 'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4}]
DISPATCH_ERROR_MESSAGES=[('MUSIC_OK_MESSAGE', 544, b'Music ok.\x00'),
 ('MUSIC_DRIVER_ERROR_MESSAGE', 556, b'Music sound card error.\x00'),
 ('INVALID_MUSIC_DEVICE_MESSAGE', 580, b'Invalid Music device.\x00'),
 ('INVALID_MUSIC_FILE_MESSAGE', 604, b'Error playing MIDI file.\x00'),
 ('MUSIC_ERROR_MESSAGE_4', 632, b'TaskMan error.\x00'),
 ('MUSIC_ERROR_MESSAGE_5', 648, b'Could not detect FM chip.\x00'),
 ('UNKNOWN_MUSIC_ERROR_MESSAGE', 676, b'Unknown Music error code.\x00')]








FX11_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (169573,
                                                                                        1344,
                                                                                        '62716a2b7240c3055c7d531d038c13b4741eabb1742bdb8f8026775fb5fcd8c9'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (171405,
                                                                                        3683,
                                                                                        'ec61539e825a4c24b84aca4d86df1f8d19486d9fc3c9561b5ae4abdcae7bbbbe'),
                                          'src/game/audio_backend_query_28820.asm': (165616,
                                                                                     1297,
                                                                                     'a61ca742720570d253b85e6bf09bb4aa874f9ba752ae5e6652c70717a8f0fb6f'),
                                          'src/game/audio_backend_query_2b1d0.asm': (176288,
                                                                                     832,
                                                                                     'd74070f4a474d870d260e31a70b37d7b57dc65010157acc0714f444b2350c066'),
                                          'src/game/fx_operation_11.asm': (148168,
                                                                           208,
                                                                           '5d47c50bdc92df3e6a520540862855ee54a7b8f6a55004e0e3051f78c03d5b11')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (137813,
                                                                                        1344,
                                                                                        'f4bde3ea4ae4cdad26615ba9d5fbfd8b32e9ed915ac30f90fce6f155033ce2a9'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (139645,
                                                                                        3683,
                                                                                        '0c7d4febbc7f675eee6a5280e812460d2dc8631ed2a6d708280fb9cf28c325a6'),
                                          'src/game/audio_backend_query_28820.asm': (133856,
                                                                                     1297,
                                                                                     'c67f57eff4fa2073cd916a4636440396e143f3de0dff4998ce55a2b0fd40e53d'),
                                          'src/game/audio_backend_query_2b1d0.asm': (144528,
                                                                                     832,
                                                                                     'b1239c0719c2d48f25a84cd9a4ee71e66e21bef3881507c26fe80d75da45873e'),
                                          'src/game/fx_operation_11.asm': (116456,
                                                                           208,
                                                                           '8a171e9874c69fda651229a908a5f043ddb576408337da9db7ead2126e987884')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (169877,
                                                                                 1344,
                                                                                 '786db2aedca1c8a1682a7ad5a1d36210fb866a020ed2dcd0acf9e5aea9acfdef'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (171709,
                                                                                 3683,
                                                                                 '5be43fb97a2cf5ea37a064ffb912f08566dd4090a54a0d192864435ea5ffb2a2'),
                                   'src/game/audio_backend_query_28820.asm': (165920,
                                                                              1297,
                                                                              'da92b1d216ec7c6ad78fbcbddbeb5a0b0a15cd053e8a8ead05a399ddd0bb3c7c'),
                                   'src/game/audio_backend_query_2b1d0.asm': (176592,
                                                                              832,
                                                                              'f5ffab3d9686fa04f4608591dbcc76406d8a9cf32c8b459fa9354291f2ad3070'),
                                   'src/game/fx_operation_11.asm': (148536,
                                                                    208,
                                                                    'fdba5a47be27464f4ded06d37e089cb16ad126b5c18c6ccddb491ba695e28512')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (137845,
                                                                                 1344,
                                                                                 '4ff7c8858a039e46432d07512238ba027043dda50dfc04e92b43a1172fde733c'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (139677,
                                                                                 3683,
                                                                                 '864652091b742a761963a01095ad3ff53b8a965dc59da75c2765a6b1c9f2069b'),
                                   'src/game/audio_backend_query_28820.asm': (133888,
                                                                              1297,
                                                                              'b247deb01a58409a0b6a140ad07db5c6b1ef2db3cd6c9966d01c8dcda430baa9'),
                                   'src/game/audio_backend_query_2b1d0.asm': (144560,
                                                                              832,
                                                                              'ae1c1aa695f1daae1e86fb848ea765c497e6f48fc6194d5d8ef49b1bfbdf0c7a'),
                                   'src/game/fx_operation_11.asm': (116536,
                                                                    208,
                                                                    '7d7219ece32573cfcea7ab1315597c557a84f6b802a79b07456afceb2482cbf5')}}
FX11_CONTEXT_FIELDS={
'src/game/audio_backend_dispatch_29795.asm': [
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [25]},
    {'symbol': 'STATE_1F8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [32]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [44]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [57, 168, 195, 348, 459, 566, 686, 733]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [72]},
    {'symbol': 'CODE_29795', 'target': 1, 'width': 4, 'delta': 0, 'sites': [85]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [200, 571]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [216, 591, 801]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [221, 596, 722, 772, 796]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [239, 254, 618, 629]},
    {'symbol': 'STATE_1FA8', 'target': 2, 'width': 2, 'delta': None, 'sites': [279, 303]},
    {'symbol': 'STATE_1FA4', 'target': 2, 'width': 2, 'delta': None, 'sites': [289, 309, 321, 326]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [295]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [373, 405, 450, 511, 554, 639, 672, 869, 933, 965, 1005, 1033, 1071, 1219]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [389, 431, 492, 653, 854, 914, 1024]},
    {'symbol': 'STATE_1FAC', 'target': 2, 'width': 2, 'delta': None, 'sites': [830, 837, 848, 859, 896]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [995]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1306]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [1314]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 89, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 100, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 111, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 122, 'sites': [12]},
],
'src/game/audio_backend_dispatch_29ebd.asm': [
    {'symbol': 'CODE_29EBD', 'target': 1, 'width': 4, 'delta': 0, 'sites': [234]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [407, 2966]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [483, 866, 1631, 2096, 2235, 2268, 2319]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [502, 539, 843, 885, 1667, 1692, 1779, 1927, 1965, 1986, 2007, 2019, 2029, 2254, 2280]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [786, 1805, 2451]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [800, 1797, 2292, 2446]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [958, 1445, 1454]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [965, 1475]},
    {'symbol': 'STATE_1F68', 'target': 2, 'width': 2, 'delta': None, 'sites': [1024, 1074, 1226, 1341, 1349]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [1057]},
    {'symbol': 'STATE_EEBEC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1149, 1191, 1743, 2954]},
    {'symbol': 'STATE_1F64', 'target': 2, 'width': 2, 'delta': None, 'sites': [1244]},
    {'symbol': 'STATE_EEBF0', 'target': 2, 'width': 4, 'delta': None, 'sites': [1288, 1316, 1709, 1721, 1737, 2948]},
    {'symbol': 'STATE_EC9CC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1460]},
    {'symbol': 'STATE_EC9EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1466]},
    {'symbol': 'STATE_EC80D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1484]},
    {'symbol': 'STATE_EC9AD', 'target': 2, 'width': 4, 'delta': None, 'sites': [1491]},
    {'symbol': 'STATE_ECA0D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1499]},
    {'symbol': 'STATE_1F74', 'target': 2, 'width': 2, 'delta': None, 'sites': [1574, 1602, 2199]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1608, 2081]},
    {'symbol': 'STATE_1F90', 'target': 2, 'width': 2, 'delta': None, 'sites': [1654, 1758, 1846, 2412, 2441]},
    {'symbol': 'STATE_EEC00', 'target': 2, 'width': 4, 'delta': None, 'sites': [1749, 2972]},
    {'symbol': 'STATE_1F78', 'target': 2, 'width': 2, 'delta': None, 'sites': [1790, 2436]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [1812, 1841, 2456]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1820, 1836, 2461]},
    {'symbol': 'STATE_EEBFC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1875, 2039, 2428, 2978]},
    {'symbol': 'STATE_1F70', 'target': 2, 'width': 2, 'delta': None, 'sites': [2075, 2313, 2361]},
    {'symbol': 'STATE_EEBF8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2086, 2960]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [2143]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [2162, 2477]},
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [2168]},
    {'symbol': 'STATE_EEC0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2522, 2594, 2913]},
    {'symbol': 'STATE_EEC10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2585, 2602, 2907]},
    {'symbol': 'STATE_EED14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2626, 2700, 3021, 3467]},
    {'symbol': 'STATE_EED18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2631, 3026]},
    {'symbol': 'STATE_EED10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2647, 3016, 3043, 3574]},
    {'symbol': 'STATE_EED0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2652, 3011, 3048, 3556, 3569]},
    {'symbol': 'STATE_1FC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [2670, 2682]},
    {'symbol': 'STATE_1FCC', 'target': 2, 'width': 2, 'delta': None, 'sites': [2727, 2822, 2849, 3111, 3167, 3198, 3334, 3519, 3547]},
    {'symbol': 'STATE_EED2C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2772, 2869, 3038]},
    {'symbol': 'STATE_EED30', 'target': 2, 'width': 4, 'delta': None, 'sites': [2878]},
    {'symbol': 'STATE_EEC18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2919]},
    {'symbol': 'STATE_EEC14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2925]},
    {'symbol': 'STATE_EEBE8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2936]},
    {'symbol': 'STATE_EEBE4', 'target': 2, 'width': 4, 'delta': None, 'sites': [2942]},
    {'symbol': 'STATE_EEC08', 'target': 2, 'width': 4, 'delta': None, 'sites': [2984]},
    {'symbol': 'STATE_EEC04', 'target': 2, 'width': 4, 'delta': None, 'sites': [2990]},
    {'symbol': 'STATE_EED1C', 'target': 2, 'width': 4, 'delta': None, 'sites': [3002]},
    {'symbol': 'STATE_D8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3231]},
    {'symbol': 'STATE_D94', 'target': 2, 'width': 2, 'delta': None, 'sites': [3237]},
    {'symbol': 'STATE_D9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3245, 3251]},
    {'symbol': 'STATE_1FB8', 'target': 2, 'width': 2, 'delta': None, 'sites': [3303, 3389, 3404]},
    {'symbol': 'STATE_1FBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3443, 3494, 3602, 3620, 3631, 3655, 3661, 3669]},
    {'symbol': 'STATE_1FC0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3456]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 126, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 136, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 183, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 193, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 193, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 193, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 238, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 255, 'sites': [28]},
    {'symbol': 'TABLE_TARGET_8', 'target': 1, 'width': 4, 'delta': 193, 'sites': [32]},
    {'symbol': 'TABLE_TARGET_9', 'target': 1, 'width': 4, 'delta': 296, 'sites': [36]},
],
'src/game/audio_backend_query_28820.asm': [
    {'symbol': 'CODE_28820', 'target': 1, 'width': 4, 'delta': 0, 'sites': [32, 53]},
    {'symbol': 'STATE_1F3C', 'target': 2, 'width': 2, 'delta': None, 'sites': [37, 216, 429, 663, 1150, 1222, 1290]},
    {'symbol': 'STATE_BB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [58]},
    {'symbol': 'STATE_BC4', 'target': 2, 'width': 2, 'delta': None, 'sites': [64]},
    {'symbol': 'STATE_BEC', 'target': 2, 'width': 2, 'delta': None, 'sites': [70]},
    {'symbol': 'STATE_C14', 'target': 2, 'width': 2, 'delta': None, 'sites': [76]},
    {'symbol': 'STATE_1F34', 'target': 2, 'width': 2, 'delta': None, 'sites': [189, 378, 404, 615, 672, 683, 690, 701, 1036, 1050, 1106, 1172, 1244]},
    {'symbol': 'STATE_1F20', 'target': 2, 'width': 2, 'delta': None, 'sites': [197, 245, 416, 495, 732]},
    {'symbol': 'STATE_1F24', 'target': 2, 'width': 2, 'delta': None, 'sites': [251, 304, 321, 737]},
    {'symbol': 'STATE_EC780', 'target': 2, 'width': 4, 'delta': None, 'sites': [257, 364, 371, 723, 1062]},
    {'symbol': 'STATE_EC78C', 'target': 2, 'width': 4, 'delta': None, 'sites': [265, 645, 718]},
    {'symbol': 'STATE_1F28', 'target': 2, 'width': 2, 'delta': None, 'sites': [273, 287, 1081, 1217]},
    {'symbol': 'STATE_EC77C', 'target': 2, 'width': 4, 'delta': None, 'sites': [281, 746]},
    {'symbol': 'STATE_EC784', 'target': 2, 'width': 4, 'delta': None, 'sites': [346, 763]},
    {'symbol': 'STATE_1F2C', 'target': 2, 'width': 2, 'delta': None, 'sites': [468, 610, 629, 788]},
    {'symbol': 'STATE_EC788', 'target': 2, 'width': 4, 'delta': None, 'sites': [474, 605, 794]},
    {'symbol': 'STATE_1F38', 'target': 2, 'width': 2, 'delta': None, 'sites': [1095, 1142, 1212, 1236, 1280]},
    {'symbol': 'STATE_1F30', 'target': 2, 'width': 2, 'delta': None, 'sites': [1116, 1131, 1199, 1254, 1269]},
    {'symbol': 'CODE_2894C', 'target': 1, 'width': 4, 'delta': 300, 'sites': [1184]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 36, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 36, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 57, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 63, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 69, 'sites': [16]},
],
'src/game/audio_backend_query_2b1d0.asm': [
    {'symbol': 'CODE_2B1D0', 'target': 1, 'width': 4, 'delta': 0, 'sites': [32, 53]},
    {'symbol': 'STATE_1FE4', 'target': 2, 'width': 2, 'delta': None, 'sites': [37, 116, 482, 682, 764, 825]},
    {'symbol': 'STATE_DBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [58]},
    {'symbol': 'STATE_DC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [64]},
    {'symbol': 'STATE_DEC', 'target': 2, 'width': 2, 'delta': None, 'sites': [70]},
    {'symbol': 'STATE_E14', 'target': 2, 'width': 2, 'delta': None, 'sites': [76]},
    {'symbol': 'STATE_1FDC', 'target': 2, 'width': 2, 'delta': None, 'sites': [89, 207, 443, 492, 503, 510, 521, 579, 594, 651, 714, 792]},
    {'symbol': 'STATE_1FD0', 'target': 2, 'width': 2, 'delta': None, 'sites': [97, 147, 305, 341, 357, 572]},
    {'symbol': 'STATE_EF1C0', 'target': 2, 'width': 4, 'delta': None, 'sites': [153, 429, 436, 536, 551, 606]},
    {'symbol': 'STATE_EF1C8', 'target': 2, 'width': 4, 'delta': None, 'sites': [159, 464, 557]},
    {'symbol': 'STATE_EF1C4', 'target': 2, 'width': 4, 'delta': None, 'sites': [167, 363, 371]},
    {'symbol': 'STATE_1FD4', 'target': 2, 'width': 2, 'delta': None, 'sites': [175, 189, 625, 752]},
    {'symbol': 'STATE_EF1BC', 'target': 2, 'width': 4, 'delta': None, 'sites': [183, 566]},
    {'symbol': 'STATE_EF1CC', 'target': 2, 'width': 4, 'delta': None, 'sites': [218, 319, 542]},
    {'symbol': 'STATE_EEFBC', 'target': 2, 'width': 4, 'delta': None, 'sites': [230]},
    {'symbol': 'STATE_EEFB2', 'target': 2, 'width': 4, 'delta': None, 'sites': [247]},
    {'symbol': 'STATE_EEFB4', 'target': 2, 'width': 4, 'delta': None, 'sites': [256]},
    {'symbol': 'STATE_EEFB6', 'target': 2, 'width': 4, 'delta': None, 'sites': [265]},
    {'symbol': 'STATE_EEFB8', 'target': 2, 'width': 4, 'delta': None, 'sites': [274]},
    {'symbol': 'STATE_EEFBA', 'target': 2, 'width': 4, 'delta': None, 'sites': [283, 336]},
    {'symbol': 'STATE_1FE0', 'target': 2, 'width': 2, 'delta': None, 'sites': [640, 674, 758, 784, 815]},
    {'symbol': 'STATE_1FD8', 'target': 2, 'width': 2, 'delta': None, 'sites': [661, 741, 802]},
    {'symbol': 'CODE_2B2FC', 'target': 1, 'width': 4, 'delta': 300, 'sites': [729]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 36, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 36, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 57, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 63, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 69, 'sites': [16]},
],
'src/game/fx_operation_11.asm': [
    {'symbol': 'FX_DEVICE', 'target': 2, 'width': 2, 'delta': None, 'sites': [39]},
    {'symbol': 'FX_OPERATION_11_TABLE', 'target': 1, 'width': 4, 'delta': 0, 'sites': [56]},
    {'symbol': 'FX_ERROR', 'target': 2, 'width': 2, 'delta': None, 'sites': [85, 116, 147, 178, 190]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 60, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 60, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 126, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 188, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 188, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 95, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 60, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 157, 'sites': [28]},
],
}
FX11_INTERIORS={'FUNCTION_29977': 482, 'FUNCTION_2A9AC': 2799, 'FUNCTION_288D8': 184, 'FUNCTION_2B224': 84}
FX11_TARGET_SOURCES={'FUNCTION_29977': 'src/game/audio_backend_dispatch_29795.asm', 'FUNCTION_2A9AC': 'src/game/audio_backend_dispatch_29ebd.asm', 'FUNCTION_288D8': 'src/game/audio_backend_query_28820.asm', 'FUNCTION_2B224': 'src/game/audio_backend_query_2b1d0.asm'}

def require_fx11_editions(row):
    editions=row.get('editions',[])
    keys=[(e.get('version'),e.get('name')) for e in editions]
    if (type(row.get('size')) is not int or row['size']!=208 or len(keys)!=4 or
            len(set(keys))!=4 or set(keys)!=set(FX11_ANCHORS) or
            any(type(e.get('size',row['size'])) is not int or e.get('size',row['size'])!=208 for e in editions)):
        raise ValueError('FX11 requires four unique complete 208-byte editions')


def fx11_context(blob,manifest,version,name,start):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('FX11 requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('FX11 manifest identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at);starts={}
    for source,(at,size,digest) in FX11_ANCHORS[key].items():
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('FX11 requires unique full contexts')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced FX11 context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete FX11 context bytes differ')
        expected={}
        for field in FX11_CONTEXT_FIELDS[source]:
            for site in field['sites']:
                target=int.from_bytes(code[site:site+4],'little');obj=field['target'];width=field['width']
                limit=layout.code_size if obj==1 else layout.data_size
                if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('FX11 context target outside object')
                expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    if starts['src/game/fx_operation_11.asm']!=start:raise ValueError('Displaced FX11 public')
    heap=heap_tail_targets(blob,manifest,version,name)
    device=heap['HEAP_LAST_REGION']+20
    data_start=data_at+layout.code_pages*4096;stored=(layout.data_pages-1)*4096+layout.final_page_size
    if device%4 or not 0<=device<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+device:data_start+device+4]!=bytes.fromhex('ffffffff'):
        raise ValueError('FX device is not the aligned initialized DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+device,4)
    error=device+4
    if not 0<=error<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+error:data_start+error+4]!=bytes(4):
        raise ValueError('FX error is not the initialized adjacent DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+error,4)
    targets={'FX_DEVICE':device,'FX_ERROR':error}
    for define,delta in FX11_INTERIORS.items():
        parent=FX11_TARGET_SOURCES[define]
        targets[define]=starts[parent]+delta
    return targets


def fx11_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import Fx11Fragment,FX11_PUBLIC,FX11_TEMPLATE,FX11_BINDINGS
    entry=REPLACEMENTS['src/game/fx_operation_11.asm']
    if (type(fragment) is not Fx11Fragment or fragment.data!=FX11_TEMPLATE or fragment.bindings!=FX11_BINDINGS or
            fragment.internal_targets!=Fx11Fragment.internal_targets or entry.get('symbol')!=FX11_PUBLIC or entry.get('size')!=208 or
            entry.get('entry_offset')!=32 or entry.get('data_ranges')!=[[0,32]] or entry.get('kind','code')!='code' or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete FX11 fragment or attribution')
    if row['source']!='fx_operation_11' or row['size']!=208 or edition.get('size',208)!=208 or edition.get('fields',row['fields'])!=FX11_CONTEXT_FIELDS['src/game/fx_operation_11.asm']:
        raise ValueError('Wrong complete FX11 relocation layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=fx11_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Wrong FX11 native call')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=FX11_INTERIORS[b.define]))
        else:
            if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong FX11 device target')
            defines[b.define]=target;expected[b.offset]=(2,target,2)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=2))
    for site,delta in fragment.internal_targets:
        expected[site]=(1,start+delta,4)
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/fx_operation_11.asm',target_object=1,target_offset=start+delta,record_width=4,internal=True))
    if 'FX_OPERATION_11_TABLE' in defines and defines['FX_OPERATION_11_TABLE']!=start:raise ValueError('Wrong FX11 table base')
    defines['FX_OPERATION_11_TABLE']=start
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,208,expected)
    return expected,absolute,relative



FX05_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (169573,
                                                                                        1344,
                                                                                        '62716a2b7240c3055c7d531d038c13b4741eabb1742bdb8f8026775fb5fcd8c9'),
                                          'src/game/audio_backend_query_28820.asm': (165616,
                                                                                     1297,
                                                                                     'a61ca742720570d253b85e6bf09bb4aa874f9ba752ae5e6652c70717a8f0fb6f'),
                                          'src/game/fx_operation_05.asm': (147128,
                                                                           140,
                                                                           'a4de24147c83288ec7511ad544040f3e2308bd7d3ea12a7dcf218179da651cdf')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (137813,
                                                                                        1344,
                                                                                        'f4bde3ea4ae4cdad26615ba9d5fbfd8b32e9ed915ac30f90fce6f155033ce2a9'),
                                          'src/game/audio_backend_query_28820.asm': (133856,
                                                                                     1297,
                                                                                     'c67f57eff4fa2073cd916a4636440396e143f3de0dff4998ce55a2b0fd40e53d'),
                                          'src/game/fx_operation_05.asm': (115416,
                                                                           140,
                                                                           '4a503b99f0fa6e511f0d87ca633c7228f18a6b2ba023b8077daead371cb6e85c')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (169877,
                                                                                 1344,
                                                                                 '786db2aedca1c8a1682a7ad5a1d36210fb866a020ed2dcd0acf9e5aea9acfdef'),
                                   'src/game/audio_backend_query_28820.asm': (165920,
                                                                              1297,
                                                                              'da92b1d216ec7c6ad78fbcbddbeb5a0b0a15cd053e8a8ead05a399ddd0bb3c7c'),
                                   'src/game/fx_operation_05.asm': (147496,
                                                                    140,
                                                                    'ef4ef21ac88def9a172195e41a80f67f2658a4463d78b88a675e4648f943fe27')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (137845,
                                                                                 1344,
                                                                                 '4ff7c8858a039e46432d07512238ba027043dda50dfc04e92b43a1172fde733c'),
                                   'src/game/audio_backend_query_28820.asm': (133888,
                                                                              1297,
                                                                              'b247deb01a58409a0b6a140ad07db5c6b1ef2db3cd6c9966d01c8dcda430baa9'),
                                   'src/game/fx_operation_05.asm': (115496,
                                                                    140,
                                                                    '89a02f7a5f02f215841daae382fe8538e56be1ce570b8febe3e28d8b857044a9')}}
FX05_CONTEXT_FIELDS={
'src/game/audio_backend_dispatch_29795.asm': [
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [25]},
    {'symbol': 'STATE_1F8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [32]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [44]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [57, 168, 195, 348, 459, 566, 686, 733]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [72]},
    {'symbol': 'CODE_29795', 'target': 1, 'width': 4, 'delta': 0, 'sites': [85]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [200, 571]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [216, 591, 801]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [221, 596, 722, 772, 796]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [239, 254, 618, 629]},
    {'symbol': 'STATE_1FA8', 'target': 2, 'width': 2, 'delta': None, 'sites': [279, 303]},
    {'symbol': 'STATE_1FA4', 'target': 2, 'width': 2, 'delta': None, 'sites': [289, 309, 321, 326]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [295]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [373, 405, 450, 511, 554, 639, 672, 869, 933, 965, 1005, 1033, 1071, 1219]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [389, 431, 492, 653, 854, 914, 1024]},
    {'symbol': 'STATE_1FAC', 'target': 2, 'width': 2, 'delta': None, 'sites': [830, 837, 848, 859, 896]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [995]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1306]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [1314]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 89, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 100, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 111, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 122, 'sites': [12]},
],
'src/game/audio_backend_query_28820.asm': [
    {'symbol': 'CODE_28820', 'target': 1, 'width': 4, 'delta': 0, 'sites': [32, 53]},
    {'symbol': 'STATE_1F3C', 'target': 2, 'width': 2, 'delta': None, 'sites': [37, 216, 429, 663, 1150, 1222, 1290]},
    {'symbol': 'STATE_BB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [58]},
    {'symbol': 'STATE_BC4', 'target': 2, 'width': 2, 'delta': None, 'sites': [64]},
    {'symbol': 'STATE_BEC', 'target': 2, 'width': 2, 'delta': None, 'sites': [70]},
    {'symbol': 'STATE_C14', 'target': 2, 'width': 2, 'delta': None, 'sites': [76]},
    {'symbol': 'STATE_1F34', 'target': 2, 'width': 2, 'delta': None, 'sites': [189, 378, 404, 615, 672, 683, 690, 701, 1036, 1050, 1106, 1172, 1244]},
    {'symbol': 'STATE_1F20', 'target': 2, 'width': 2, 'delta': None, 'sites': [197, 245, 416, 495, 732]},
    {'symbol': 'STATE_1F24', 'target': 2, 'width': 2, 'delta': None, 'sites': [251, 304, 321, 737]},
    {'symbol': 'STATE_EC780', 'target': 2, 'width': 4, 'delta': None, 'sites': [257, 364, 371, 723, 1062]},
    {'symbol': 'STATE_EC78C', 'target': 2, 'width': 4, 'delta': None, 'sites': [265, 645, 718]},
    {'symbol': 'STATE_1F28', 'target': 2, 'width': 2, 'delta': None, 'sites': [273, 287, 1081, 1217]},
    {'symbol': 'STATE_EC77C', 'target': 2, 'width': 4, 'delta': None, 'sites': [281, 746]},
    {'symbol': 'STATE_EC784', 'target': 2, 'width': 4, 'delta': None, 'sites': [346, 763]},
    {'symbol': 'STATE_1F2C', 'target': 2, 'width': 2, 'delta': None, 'sites': [468, 610, 629, 788]},
    {'symbol': 'STATE_EC788', 'target': 2, 'width': 4, 'delta': None, 'sites': [474, 605, 794]},
    {'symbol': 'STATE_1F38', 'target': 2, 'width': 2, 'delta': None, 'sites': [1095, 1142, 1212, 1236, 1280]},
    {'symbol': 'STATE_1F30', 'target': 2, 'width': 2, 'delta': None, 'sites': [1116, 1131, 1199, 1254, 1269]},
    {'symbol': 'CODE_2894C', 'target': 1, 'width': 4, 'delta': 300, 'sites': [1184]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 36, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 36, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 57, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 63, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 69, 'sites': [16]},
],
'src/game/fx_operation_05.asm': [
    {'symbol': 'FX_DEVICE', 'target': 2, 'width': 2, 'delta': None, 'sites': [38]},
    {'symbol': 'FX_OPERATION_05_TABLE', 'target': 1, 'width': 4, 'delta': 0, 'sites': [53]},
    {'symbol': 'FX_ERROR', 'target': 2, 'width': 2, 'delta': None, 'sites': [81, 112, 131]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 57, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 57, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 88, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 119, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 119, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 135, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 57, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 135, 'sites': [28]},
],
}
FX05_INTERIORS={'FUNCTION_29B90': 1019, 'FUNCTION_289A8': 392}
FX05_TARGET_SOURCES={'FUNCTION_29B90': 'src/game/audio_backend_dispatch_29795.asm', 'FUNCTION_289A8': 'src/game/audio_backend_query_28820.asm'}

def require_fx05_editions(row):
    editions=row.get('editions',[])
    keys=[(e.get('version'),e.get('name')) for e in editions]
    if (type(row.get('size')) is not int or row['size']!=140 or len(keys)!=4 or
            len(set(keys))!=4 or set(keys)!=set(FX05_ANCHORS) or
            any(type(e.get('size',row['size'])) is not int or e.get('size',row['size'])!=140 for e in editions)):
        raise ValueError('FX05 requires four unique complete 140-byte editions')


def fx05_context(blob,manifest,version,name,start):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('FX05 requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('FX05 manifest identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at);starts={}
    for source,(at,size,digest) in FX05_ANCHORS[key].items():
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('FX05 requires unique full contexts')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced FX05 context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete FX05 context bytes differ')
        expected={}
        for field in FX05_CONTEXT_FIELDS[source]:
            for site in field['sites']:
                target=int.from_bytes(code[site:site+4],'little');obj=field['target'];width=field['width']
                limit=layout.code_size if obj==1 else layout.data_size
                if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('FX05 context target outside object')
                expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    if starts['src/game/fx_operation_05.asm']!=start:raise ValueError('Displaced FX05 public')
    heap=heap_tail_targets(blob,manifest,version,name)
    device=heap['HEAP_LAST_REGION']+20
    data_start=data_at+layout.code_pages*4096;stored=(layout.data_pages-1)*4096+layout.final_page_size
    if device%4 or not 0<=device<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+device:data_start+device+4]!=bytes.fromhex('ffffffff'):
        raise ValueError('FX device is not the aligned initialized DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+device,4)
    error=device+4
    if not 0<=error<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+error:data_start+error+4]!=bytes(4):
        raise ValueError('FX error is not the initialized adjacent DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+error,4)
    targets={'FX_DEVICE':device,'FX_ERROR':error}
    for define,delta in FX05_INTERIORS.items():
        parent=FX05_TARGET_SOURCES[define]
        targets[define]=starts[parent]+delta
    return targets


def fx05_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import Fx05Fragment,FX05_PUBLIC,FX05_TEMPLATE,FX05_BINDINGS
    entry=REPLACEMENTS['src/game/fx_operation_05.asm']
    if (type(fragment) is not Fx05Fragment or fragment.data!=FX05_TEMPLATE or fragment.bindings!=FX05_BINDINGS or
            fragment.internal_targets!=Fx05Fragment.internal_targets or entry.get('symbol')!=FX05_PUBLIC or entry.get('size')!=140 or
            entry.get('entry_offset')!=32 or entry.get('data_ranges')!=[[0,32]] or entry.get('kind','code')!='code' or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete FX05 fragment or attribution')
    if row['source']!='fx_operation_05' or row['size']!=140 or edition.get('size',140)!=140 or edition.get('fields',row['fields'])!=FX05_CONTEXT_FIELDS['src/game/fx_operation_05.asm']:
        raise ValueError('Wrong complete FX05 relocation layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=fx05_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Wrong FX05 native call')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=FX05_INTERIORS[b.define]))
        else:
            if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong FX05 device target')
            defines[b.define]=target;expected[b.offset]=(2,target,2)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=2))
    for site,delta in fragment.internal_targets:
        expected[site]=(1,start+delta,4)
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/fx_operation_05.asm',target_object=1,target_offset=start+delta,record_width=4,internal=True))
    if 'FX_OPERATION_05_TABLE' in defines and defines['FX_OPERATION_05_TABLE']!=start:raise ValueError('Wrong FX05 table base')
    defines['FX_OPERATION_05_TABLE']=start
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,140,expected)
    return expected,absolute,relative



FX04_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/audio_backend_26954.asm': (157732,
                                                                               4608,
                                                                               '2ead5cc23d4d3ea3555efb39e1482171d5c7c4cb1a11cb2b44396fddd4a06038'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (171405,
                                                                                        3683,
                                                                                        'ec61539e825a4c24b84aca4d86df1f8d19486d9fc3c9561b5ae4abdcae7bbbbe'),
                                          'src/game/audio_backend_query_28820.asm': (165616,
                                                                                     1297,
                                                                                     'a61ca742720570d253b85e6bf09bb4aa874f9ba752ae5e6652c70717a8f0fb6f'),
                                          'src/game/fx_operation_04.asm': (147048,
                                                                           80,
                                                                           'ebc333153392795631624fc1569ca4da546b599389d83bbc24fee9bc161958cb')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/audio_backend_26954.asm': (125972,
                                                                               4608,
                                                                               'd56abd08f6bc97e579b2d9bb760ee3dfd6b4d347b99fb43d038e3f2f96b0093a'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (139645,
                                                                                        3683,
                                                                                        '0c7d4febbc7f675eee6a5280e812460d2dc8631ed2a6d708280fb9cf28c325a6'),
                                          'src/game/audio_backend_query_28820.asm': (133856,
                                                                                     1297,
                                                                                     'c67f57eff4fa2073cd916a4636440396e143f3de0dff4998ce55a2b0fd40e53d'),
                                          'src/game/fx_operation_04.asm': (115336,
                                                                           80,
                                                                           '1b43f95361c3ad6e4356257594c0e8c32db32dd57259c881b12009727a88ee00')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/audio_backend_26954.asm': (158036,
                                                                        4608,
                                                                        '087d464081b7c97785edba33a5c2e9171190cd11493850bd229016ff8f4ac99e'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (171709,
                                                                                 3683,
                                                                                 '5be43fb97a2cf5ea37a064ffb912f08566dd4090a54a0d192864435ea5ffb2a2'),
                                   'src/game/audio_backend_query_28820.asm': (165920,
                                                                              1297,
                                                                              'da92b1d216ec7c6ad78fbcbddbeb5a0b0a15cd053e8a8ead05a399ddd0bb3c7c'),
                                   'src/game/fx_operation_04.asm': (147416,
                                                                    80,
                                                                    '039aa446df380ce38c786c1a2e5dae4c84ae00475749faee3f63180f71f1bdd9')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/audio_backend_26954.asm': (126004,
                                                                        4608,
                                                                        'd7c0be604ee9f8f13406840826e0bdf41ea80960e5852f9321dda7b157ed7e7c'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (139677,
                                                                                 3683,
                                                                                 '864652091b742a761963a01095ad3ff53b8a965dc59da75c2765a6b1c9f2069b'),
                                   'src/game/audio_backend_query_28820.asm': (133888,
                                                                              1297,
                                                                              'b247deb01a58409a0b6a140ad07db5c6b1ef2db3cd6c9966d01c8dcda430baa9'),
                                   'src/game/fx_operation_04.asm': (115416,
                                                                    80,
                                                                    '51d2c9d470f8c6aaaa8d1f1abeb248b0a60dbfe91c059e9c23d3d98457bd0e03')}}
FX04_CONTEXT_FIELDS={
'src/game/audio_backend_26954.asm': [
    {'symbol': 'STATE_1EA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3, 43, 1011, 1758, 3735, 3814, 3998, 4311, 4548]},
    {'symbol': 'AUDIO_IRQ_MASKS', 'target': 1, 'width': 4, 'delta': -356, 'sites': [24, 50, 1018, 1775]},
    {'symbol': 'STATE_EC738', 'target': 2, 'width': 4, 'delta': None, 'sites': [89, 214, 597, 1419, 1806, 4212]},
    {'symbol': 'STATE_1E98', 'target': 2, 'width': 2, 'delta': None, 'sites': [101, 113, 129, 163, 303, 326, 372, 517, 945, 957, 3796]},
    {'symbol': 'STATE_EC74E', 'target': 2, 'width': 4, 'delta': None, 'sites': [145, 3742, 4005, 4372, 4555]},
    {'symbol': 'STATE_EC74A', 'target': 2, 'width': 4, 'delta': None, 'sites': [150, 3748, 4011, 4358, 4561]},
    {'symbol': 'STATE_1EB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [174, 225, 1811]},
    {'symbol': 'STATE_EC73C', 'target': 2, 'width': 4, 'delta': None, 'sites': [180, 194, 208, 1175, 1279]},
    {'symbol': 'STATE_EC744', 'target': 2, 'width': 4, 'delta': None, 'sites': [188, 1191]},
    {'symbol': 'STATE_EC740', 'target': 2, 'width': 4, 'delta': None, 'sites': [203, 1083, 1169, 1714, 3776, 4039, 4168, 4460, 4587]},
    {'symbol': 'STATE_EC72C', 'target': 2, 'width': 4, 'delta': None, 'sites': [236, 245, 1768, 3961, 4162, 4593]},
    {'symbol': 'STATE_1EE0', 'target': 2, 'width': 2, 'delta': None, 'sites': [276, 352, 424, 550, 1127, 1155, 1224, 1260, 2077, 2244, 2413, 2580, 3284, 3394, 3619, 3692, 3881, 4258, 4296, 4338, 4395]},
    {'symbol': 'STATE_1E9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [572, 862, 3805, 3860]},
    {'symbol': 'AUDIO_BACKEND_CAPABILITIES', 'target': 1, 'width': 4, 'delta': -308, 'sites': [586]},
    {'symbol': 'STATE_1EBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [613, 629, 651, 664, 716, 929, 1437]},
    {'symbol': 'STATE_1EC0', 'target': 2, 'width': 2, 'delta': None, 'sites': [723, 730, 762, 772, 777, 790, 811, 845, 990, 1430]},
    {'symbol': 'STATE_1EC1', 'target': 2, 'width': 2, 'delta': None, 'sites': [805]},
    {'symbol': 'AUDIO_FORMAT_CAPABILITIES', 'target': 1, 'width': 4, 'delta': -300, 'sites': [878, 905, 3900, 3928]},
    {'symbol': 'BYTES_PER_AUDIO_FRAME', 'target': 1, 'width': 4, 'delta': -324, 'sites': [918]},
    {'symbol': 'STATE_1EB8', 'target': 2, 'width': 2, 'delta': None, 'sites': [924, 1101, 1234, 1285, 1300, 1521, 1579]},
    {'symbol': 'STATE_1EC4', 'target': 2, 'width': 2, 'delta': None, 'sites': [1037, 1363, 1465, 1488, 1549, 1573, 1675, 4419]},
    {'symbol': 'STATE_EC734', 'target': 2, 'width': 4, 'delta': None, 'sites': [1077, 1205, 1369, 1494, 1639, 1661, 1709, 3768, 4031, 4151, 4454, 4581]},
    {'symbol': 'STATE_1EA8', 'target': 2, 'width': 2, 'delta': None, 'sites': [1109, 1242, 3832, 4235]},
    {'symbol': 'STATE_1EA4', 'target': 2, 'width': 2, 'delta': None, 'sites': [1116, 1249, 3823, 4273]},
    {'symbol': 'STATE_EC730', 'target': 2, 'width': 4, 'delta': None, 'sites': [1181]},
    {'symbol': 'STATE_1EC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [1869, 1879, 1895, 1905, 1951, 1963, 2002, 2014, 2026, 2040, 2152, 2164, 2178, 2196, 2208, 2220, 2287, 2299, 2338, 2350, 2362, 2376, 2488, 2500, 2514, 2532, 2544, 2556, 2600, 2628, 2659, 2740, 2752, 2771, 2783, 2795, 2812, 2870, 2889, 2907, 2919, 2937, 2992, 3004, 3023, 3035, 3047, 3064, 3122, 3141, 3159, 3171, 3189]},
    {'symbol': 'STATE_1ECC', 'target': 2, 'width': 2, 'delta': None, 'sites': [1923, 2110, 2259, 2446, 2634, 2653, 2668, 2715, 2844, 2967, 3096, 4077, 4474]},
    {'symbol': 'CODE_26824', 'target': 1, 'width': 4, 'delta': -304, 'sites': [2684]},
    {'symbol': 'STATE_1ED8', 'target': 2, 'width': 2, 'delta': None, 'sites': [2763, 2800, 2881, 2900, 4111, 4128, 4504, 4517]},
    {'symbol': 'STATE_1EDC', 'target': 2, 'width': 2, 'delta': None, 'sites': [2823, 2930, 4143, 4533]},
    {'symbol': 'STATE_1ED0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3015, 3052, 3133, 3152]},
    {'symbol': 'STATE_1ED4', 'target': 2, 'width': 2, 'delta': None, 'sites': [3075, 3182]},
    {'symbol': 'STATE_AD0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3257]},
    {'symbol': 'STATE_14A0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3371, 3551]},
    {'symbol': 'STATE_AD8', 'target': 2, 'width': 2, 'delta': None, 'sites': [3467, 3592]},
    {'symbol': 'STATE_ADC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3490, 3507, 3528, 3571]},
    {'symbol': 'STATE_1EB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3712, 3787, 3975, 4050, 4390, 4599]},
    {'symbol': 'AUDIO_IRQ_VECTORS', 'target': 1, 'width': 4, 'delta': -388, 'sites': [3755, 4018, 4318, 4568]},
    {'symbol': 'STATE_1EAC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3841]},
    {'symbol': 'CODE_2699C', 'target': 1, 'width': 4, 'delta': 72, 'sites': [4365]},
],
'src/game/audio_backend_dispatch_29ebd.asm': [
    {'symbol': 'CODE_29EBD', 'target': 1, 'width': 4, 'delta': 0, 'sites': [234]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [407, 2966]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [483, 866, 1631, 2096, 2235, 2268, 2319]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [502, 539, 843, 885, 1667, 1692, 1779, 1927, 1965, 1986, 2007, 2019, 2029, 2254, 2280]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [786, 1805, 2451]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [800, 1797, 2292, 2446]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [958, 1445, 1454]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [965, 1475]},
    {'symbol': 'STATE_1F68', 'target': 2, 'width': 2, 'delta': None, 'sites': [1024, 1074, 1226, 1341, 1349]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [1057]},
    {'symbol': 'STATE_EEBEC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1149, 1191, 1743, 2954]},
    {'symbol': 'STATE_1F64', 'target': 2, 'width': 2, 'delta': None, 'sites': [1244]},
    {'symbol': 'STATE_EEBF0', 'target': 2, 'width': 4, 'delta': None, 'sites': [1288, 1316, 1709, 1721, 1737, 2948]},
    {'symbol': 'STATE_EC9CC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1460]},
    {'symbol': 'STATE_EC9EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1466]},
    {'symbol': 'STATE_EC80D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1484]},
    {'symbol': 'STATE_EC9AD', 'target': 2, 'width': 4, 'delta': None, 'sites': [1491]},
    {'symbol': 'STATE_ECA0D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1499]},
    {'symbol': 'STATE_1F74', 'target': 2, 'width': 2, 'delta': None, 'sites': [1574, 1602, 2199]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1608, 2081]},
    {'symbol': 'STATE_1F90', 'target': 2, 'width': 2, 'delta': None, 'sites': [1654, 1758, 1846, 2412, 2441]},
    {'symbol': 'STATE_EEC00', 'target': 2, 'width': 4, 'delta': None, 'sites': [1749, 2972]},
    {'symbol': 'STATE_1F78', 'target': 2, 'width': 2, 'delta': None, 'sites': [1790, 2436]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [1812, 1841, 2456]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1820, 1836, 2461]},
    {'symbol': 'STATE_EEBFC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1875, 2039, 2428, 2978]},
    {'symbol': 'STATE_1F70', 'target': 2, 'width': 2, 'delta': None, 'sites': [2075, 2313, 2361]},
    {'symbol': 'STATE_EEBF8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2086, 2960]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [2143]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [2162, 2477]},
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [2168]},
    {'symbol': 'STATE_EEC0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2522, 2594, 2913]},
    {'symbol': 'STATE_EEC10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2585, 2602, 2907]},
    {'symbol': 'STATE_EED14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2626, 2700, 3021, 3467]},
    {'symbol': 'STATE_EED18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2631, 3026]},
    {'symbol': 'STATE_EED10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2647, 3016, 3043, 3574]},
    {'symbol': 'STATE_EED0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2652, 3011, 3048, 3556, 3569]},
    {'symbol': 'STATE_1FC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [2670, 2682]},
    {'symbol': 'STATE_1FCC', 'target': 2, 'width': 2, 'delta': None, 'sites': [2727, 2822, 2849, 3111, 3167, 3198, 3334, 3519, 3547]},
    {'symbol': 'STATE_EED2C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2772, 2869, 3038]},
    {'symbol': 'STATE_EED30', 'target': 2, 'width': 4, 'delta': None, 'sites': [2878]},
    {'symbol': 'STATE_EEC18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2919]},
    {'symbol': 'STATE_EEC14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2925]},
    {'symbol': 'STATE_EEBE8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2936]},
    {'symbol': 'STATE_EEBE4', 'target': 2, 'width': 4, 'delta': None, 'sites': [2942]},
    {'symbol': 'STATE_EEC08', 'target': 2, 'width': 4, 'delta': None, 'sites': [2984]},
    {'symbol': 'STATE_EEC04', 'target': 2, 'width': 4, 'delta': None, 'sites': [2990]},
    {'symbol': 'STATE_EED1C', 'target': 2, 'width': 4, 'delta': None, 'sites': [3002]},
    {'symbol': 'STATE_D8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3231]},
    {'symbol': 'STATE_D94', 'target': 2, 'width': 2, 'delta': None, 'sites': [3237]},
    {'symbol': 'STATE_D9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3245, 3251]},
    {'symbol': 'STATE_1FB8', 'target': 2, 'width': 2, 'delta': None, 'sites': [3303, 3389, 3404]},
    {'symbol': 'STATE_1FBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3443, 3494, 3602, 3620, 3631, 3655, 3661, 3669]},
    {'symbol': 'STATE_1FC0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3456]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 126, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 136, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 183, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 193, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 193, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 193, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 238, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 255, 'sites': [28]},
    {'symbol': 'TABLE_TARGET_8', 'target': 1, 'width': 4, 'delta': 193, 'sites': [32]},
    {'symbol': 'TABLE_TARGET_9', 'target': 1, 'width': 4, 'delta': 296, 'sites': [36]},
],
'src/game/audio_backend_query_28820.asm': [
    {'symbol': 'CODE_28820', 'target': 1, 'width': 4, 'delta': 0, 'sites': [32, 53]},
    {'symbol': 'STATE_1F3C', 'target': 2, 'width': 2, 'delta': None, 'sites': [37, 216, 429, 663, 1150, 1222, 1290]},
    {'symbol': 'STATE_BB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [58]},
    {'symbol': 'STATE_BC4', 'target': 2, 'width': 2, 'delta': None, 'sites': [64]},
    {'symbol': 'STATE_BEC', 'target': 2, 'width': 2, 'delta': None, 'sites': [70]},
    {'symbol': 'STATE_C14', 'target': 2, 'width': 2, 'delta': None, 'sites': [76]},
    {'symbol': 'STATE_1F34', 'target': 2, 'width': 2, 'delta': None, 'sites': [189, 378, 404, 615, 672, 683, 690, 701, 1036, 1050, 1106, 1172, 1244]},
    {'symbol': 'STATE_1F20', 'target': 2, 'width': 2, 'delta': None, 'sites': [197, 245, 416, 495, 732]},
    {'symbol': 'STATE_1F24', 'target': 2, 'width': 2, 'delta': None, 'sites': [251, 304, 321, 737]},
    {'symbol': 'STATE_EC780', 'target': 2, 'width': 4, 'delta': None, 'sites': [257, 364, 371, 723, 1062]},
    {'symbol': 'STATE_EC78C', 'target': 2, 'width': 4, 'delta': None, 'sites': [265, 645, 718]},
    {'symbol': 'STATE_1F28', 'target': 2, 'width': 2, 'delta': None, 'sites': [273, 287, 1081, 1217]},
    {'symbol': 'STATE_EC77C', 'target': 2, 'width': 4, 'delta': None, 'sites': [281, 746]},
    {'symbol': 'STATE_EC784', 'target': 2, 'width': 4, 'delta': None, 'sites': [346, 763]},
    {'symbol': 'STATE_1F2C', 'target': 2, 'width': 2, 'delta': None, 'sites': [468, 610, 629, 788]},
    {'symbol': 'STATE_EC788', 'target': 2, 'width': 4, 'delta': None, 'sites': [474, 605, 794]},
    {'symbol': 'STATE_1F38', 'target': 2, 'width': 2, 'delta': None, 'sites': [1095, 1142, 1212, 1236, 1280]},
    {'symbol': 'STATE_1F30', 'target': 2, 'width': 2, 'delta': None, 'sites': [1116, 1131, 1199, 1254, 1269]},
    {'symbol': 'CODE_2894C', 'target': 1, 'width': 4, 'delta': 300, 'sites': [1184]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 36, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 36, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 57, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 63, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 69, 'sites': [16]},
],
'src/game/fx_operation_04.asm': [
    {'symbol': 'FX_DEVICE', 'target': 2, 'width': 2, 'delta': None, 'sites': [33]},
    {'symbol': 'FX_OPERATION_04_TABLE', 'target': 1, 'width': 4, 'delta': 0, 'sites': [46]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 50, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': None, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': None, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 68, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 68, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': None, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': None, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 68, 'sites': [28]},
],
}
FX04_INTERIORS={'FUNCTION_27374': 2592, 'FUNCTION_2A4FE': 1601, 'FUNCTION_270D4': 1920, 'TABLE_TARGET_1': 1601, 'TABLE_TARGET_2': 628, 'TABLE_TARGET_5': 3395, 'TABLE_TARGET_6': 1601}
FX04_TARGET_SOURCES={'FUNCTION_27374': 'src/game/audio_backend_26954.asm', 'FUNCTION_2A4FE': 'src/game/audio_backend_dispatch_29ebd.asm', 'FUNCTION_270D4': 'src/game/audio_backend_26954.asm', 'TABLE_TARGET_1': 'src/game/audio_backend_dispatch_29ebd.asm', 'TABLE_TARGET_2': 'src/game/audio_backend_query_28820.asm', 'TABLE_TARGET_5': 'src/game/audio_backend_dispatch_29ebd.asm', 'TABLE_TARGET_6': 'src/game/audio_backend_dispatch_29ebd.asm'}

def require_fx04_editions(row):
    editions=row.get('editions',[])
    keys=[(e.get('version'),e.get('name')) for e in editions]
    if (type(row.get('size')) is not int or row['size']!=80 or len(keys)!=4 or
            len(set(keys))!=4 or set(keys)!=set(FX04_ANCHORS) or
            any(type(e.get('size',row['size'])) is not int or e.get('size',row['size'])!=80 for e in editions)):
        raise ValueError('FX04 requires four unique complete 80-byte editions')


def fx04_context(blob,manifest,version,name,start):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('FX04 requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('FX04 manifest identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at);starts={}
    for source,(at,size,digest) in FX04_ANCHORS[key].items():
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('FX04 requires unique full contexts')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced FX04 context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete FX04 context bytes differ')
        expected={}
        for field in FX04_CONTEXT_FIELDS[source]:
            for site in field['sites']:
                target=int.from_bytes(code[site:site+4],'little');obj=field['target'];width=field['width']
                limit=layout.code_size if obj==1 else layout.data_size
                if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('FX04 context target outside object')
                expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    if starts['src/game/fx_operation_04.asm']!=start:raise ValueError('Displaced FX04 public')
    heap=heap_tail_targets(blob,manifest,version,name)
    device=heap['HEAP_LAST_REGION']+20
    data_start=data_at+layout.code_pages*4096;stored=(layout.data_pages-1)*4096+layout.final_page_size
    if device%4 or not 0<=device<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+device:data_start+device+4]!=bytes.fromhex('ffffffff'):
        raise ValueError('FX device is not the aligned initialized DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+device,4)
    targets={'FX_DEVICE':device}
    for define,delta in FX04_INTERIORS.items():
        parent=FX04_TARGET_SOURCES[define]
        targets[define]=starts[parent]+delta
    return targets


def fx04_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import Fx04Fragment,FX04_PUBLIC,FX04_TEMPLATE,FX04_BINDINGS
    entry=REPLACEMENTS['src/game/fx_operation_04.asm']
    if (type(fragment) is not Fx04Fragment or fragment.data!=FX04_TEMPLATE or fragment.bindings!=FX04_BINDINGS or
            fragment.internal_targets!=Fx04Fragment.internal_targets or entry.get('symbol')!=FX04_PUBLIC or entry.get('size')!=80 or
            entry.get('entry_offset')!=32 or entry.get('data_ranges')!=[[0,32]] or entry.get('kind','code')!='code' or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete FX04 fragment or attribution')
    if row['source']!='fx_operation_04' or row['size']!=80 or edition.get('size',80)!=80 or edition.get('fields',row['fields'])!=FX04_CONTEXT_FIELDS['src/game/fx_operation_04.asm']:
        raise ValueError('Wrong complete FX04 relocation layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=fx04_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Wrong FX04 native call')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=FX04_INTERIORS[b.define]))
        else:
            if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong FX04 device target')
            obj,width=(1,4) if b.define in FX04_INTERIORS else (2,2)
            defines[b.define]=target;expected[b.offset]=(obj,target,width)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=obj,target_offset=target,record_width=width))
    for site,delta in fragment.internal_targets:
        expected[site]=(1,start+delta,4)
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/fx_operation_04.asm',target_object=1,target_offset=start+delta,record_width=4,internal=True))
    if 'FX_OPERATION_04_TABLE' in defines and defines['FX_OPERATION_04_TABLE']!=start:raise ValueError('Wrong FX04 table base')
    defines['FX_OPERATION_04_TABLE']=start
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,80,expected)
    return expected,absolute,relative






VOICE_CONFIG_CODE_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/runtime_platform_36b20.asm': (223728,
                                                                                  140,
                                                                                  '90fd823e788c429b2ac0ce414d601a51fad3a3662e1198e580323cfea57c38b4'),
                                          'src/game/voice_support_35c70.asm': (219968,
                                                                               36,
                                                                               '1b933ae673e1038a737c791ecf2ce6bd0bbce3801f823310e21999bf65119670'),
                                          'src/game/voice_support_35c94.asm': (220004,
                                                                               40,
                                                                               '93b138013d3b49745f91c212a0ceb419ff0f25a932a135d78bf880eb692af9b7'),
                                          'src/game/voice_support_35cbc.asm': (220044,
                                                                               92,
                                                                               '70e8920200d20c31e8b42db9a0c244825da9f09240b041a3f28007287bc2e282')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/runtime_platform_36b20.asm': (191968,
                                                                                  140,
                                                                                  '6d10da187d9d7fdcd1cf422ba01496444179b617eeb719bd206e061200645a81'),
                                          'src/game/voice_support_35c70.asm': (188208,
                                                                               36,
                                                                               '06cc9a17d9c62fe476a6f4800f763d462b05b862106637a82713afab8fcfab95'),
                                          'src/game/voice_support_35c94.asm': (188244,
                                                                               40,
                                                                               'ff9835843adf10c6275f7a86e595ba6b17734e0f5855d928c1783f5a7cb0d37e'),
                                          'src/game/voice_support_35cbc.asm': (188284,
                                                                               92,
                                                                               'e250b370bd2aec1e29e5a2f13d6220b796f5ee42cf6675850712d9a4f711dae2')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/runtime_platform_36b20.asm': (224032,
                                                                           140,
                                                                           '7d95b567f637491eaea0bf571e6a1df7daab9236ecd849f370ce69104a6e73e8'),
                                   'src/game/voice_support_35c70.asm': (220272,
                                                                        36,
                                                                        '0c29ac24102bdc7294ca5d07faa741950726c91a198c92414978dbcbe163ea56'),
                                   'src/game/voice_support_35c94.asm': (220308,
                                                                        40,
                                                                        '6b1c274c7aad6347b49e2b88668fc2274286487766610d517af5a1c7654d6bb2'),
                                   'src/game/voice_support_35cbc.asm': (220348,
                                                                        92,
                                                                        '53927117fbf8a457805f7621857a61b6594b6449cddccd933ae720b16e40df72')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/runtime_platform_36b20.asm': (192000,
                                                                           140,
                                                                           'e6ff7135b14dfadf451b3b4c65a53f564bf7b4a4cd28879eab4efd330bf7e7ca'),
                                   'src/game/voice_support_35c70.asm': (188240,
                                                                        36,
                                                                        '5da55c32e57aff76d3c66f961389181ae751d8ce9378cf487feecb18799096a0'),
                                   'src/game/voice_support_35c94.asm': (188276,
                                                                        40,
                                                                        '96708e67a8a1ac5c4215f819049f2ad668da7786a79a8fff8157a416a6559a3a'),
                                   'src/game/voice_support_35cbc.asm': (188316,
                                                                        92,
                                                                        '7c873122647e7ceebf9763ac7260c0372defcee6cbf0d34521c982db2a45b087')}}
VOICE_CONFIG_FIELDS={'src/game/runtime_platform_36b20.asm': [{'delta': None,
                                          'sites': [14],
                                          'symbol': 'STATE_F5F7C',
                                          'target': 2,
                                          'width': 4},
                                         {'delta': None,
                                          'sites': [122],
                                          'symbol': 'STATE_33D0',
                                          'target': 2,
                                          'width': 2}],
 'src/game/voice_support_35c70.asm': [{'delta': None,
                                       'sites': [6],
                                       'symbol': 'STATE_32EE',
                                       'target': 2,
                                       'width': 2}],
 'src/game/voice_support_35c94.asm': [{'delta': None,
                                       'sites': [6],
                                       'symbol': 'STATE_32EE',
                                       'target': 2,
                                       'width': 2}],
 'src/game/voice_support_35cbc.asm': [{'delta': None,
                                       'sites': [5],
                                       'symbol': 'STATE_36EC',
                                       'target': 2,
                                       'width': 2},
                                      {'delta': None,
                                       'sites': [13],
                                       'symbol': 'STATE_F5DA9',
                                       'target': 2,
                                       'width': 4},
                                      {'delta': None,
                                       'sites': [38],
                                       'symbol': 'STATE_F5DAA',
                                       'target': 2,
                                       'width': 4},
                                      {'delta': 552,
                                       'sites': [61],
                                       'symbol': 'CODE_35EE4',
                                       'target': 1,
                                       'width': 4},
                                      {'delta': None,
                                       'sites': [84],
                                       'symbol': 'STATE_336C',
                                       'target': 2,
                                       'width': 2}]}

def require_voice_config_editions(row):
    size={'voice_support_35c70':36,'voice_support_35c94':40}[row['source']]
    editions=row.get('editions',[]);keys=[(e.get('version'),e.get('name')) for e in editions]
    if (type(row.get('size')) is not int or row['size']!=size or len(keys)!=4 or len(set(keys))!=4 or set(keys)!=set(VOICE_CONFIG_CODE_ANCHORS) or
            any(type(e.get('size',size)) is not int or e.get('size',size)!=size for e in editions)):
        raise ValueError('Voice configuration requires four unique complete editions')

def voice_config_context(blob,manifest,version,name):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or blob is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:raise ValueError('Voice configuration requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):raise ValueError('Voice configuration manifest identity differs')
    layout,pages,data_at=parse(blob);stored=(layout.data_pages-1)*4096+layout.final_page_size
    parent,parent_size,_=VOICE_INIT_DATA_ANCHORS[key]
    index=voice_initializer_targets(blob,manifest,version,name)['STATE_32F8']-10
    if index!=parent+74 or not 0<=index<=min(stored,layout.data_size,0x10000)-256 or index+256>parent+parent_size:
        raise ValueError('Voice byte-index window is outside initialized parent')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+index,256)
    # Existing startup pins independently prove selector byte fields and public entries.
    startup=voice_startup_targets(blob,manifest,version,name)
    starts={};codes={}
    for source,(at,size,digest) in VOICE_CONFIG_CODE_ANCHORS[key].items():
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(rows)!=1:raise ValueError('Missing unique full voice configuration anchor')
        p,a=rows[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=min(layout.code_size,len(blob)-data_at)-size:raise ValueError('Sliced or displaced voice configuration anchor')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete voice configuration code differs')
        expected={}
        for f in VOICE_CONFIG_FIELDS[source]:
            for site in f['sites']:
                target=int.from_bytes(code[site:site+4],'little');limit=layout.code_size if f['target']==1 else layout.data_size
                if not 0<=target<limit or (f['width']==2 and target>0xffff):raise ValueError('Voice configuration context target outside object')
                expected[site]=(f['target'],target,f['width'])
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at;codes[source]=code
    helper=starts['src/game/runtime_platform_36b20.asm']
    for source,site,alias in [('src/game/voice_support_35c70.asm',22,'FUNCTION_35C70'),('src/game/voice_support_35c94.asm',25,'FUNCTION_35C94')]:
        code=codes[source]
        if int.from_bytes(code[6:10],'little')!=index or starts[source]!=startup[alias]:raise ValueError('Voice configuration lookup/public differs')
        if int.from_bytes(code[site:site+4],'little',signed=True)+starts[source]+site+4!=helper:raise ValueError('Voice configuration calls wrong helper')
    caller=codes['src/game/voice_support_35cbc.asm'];at=starts['src/game/voice_support_35cbc.asm']
    for site,source,zero,load in [(18,'src/game/voice_support_35c70.asm',10,12),(43,'src/game/voice_support_35c94.asm',35,37)]:
        if (caller[zero:zero+2]!=bytes.fromhex('31c0') or caller[load]!=0xa0 or
                int.from_bytes(caller[site:site+4],'little',signed=True)+at+site+4!=starts[source]):raise ValueError('Voice caller no longer zero-extends selector byte')
    return {'STATE_32EE':index,'FUNCTION_36B20':helper},starts

def voice_config_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import (VoiceConfigFirstFragment,VoiceConfigSecondFragment,VOICE_CONFIG_FIRST_TEMPLATE,VOICE_CONFIG_SECOND_TEMPLATE,VOICE_CONFIG_FIRST_BINDINGS,VOICE_CONFIG_SECOND_BINDINGS)
    first=row['source']=='voice_support_35c70';source='src/game/'+row['source']+'.asm'
    cls,data,bindings=(VoiceConfigFirstFragment,VOICE_CONFIG_FIRST_TEMPLATE,VOICE_CONFIG_FIRST_BINDINGS) if first else (VoiceConfigSecondFragment,VOICE_CONFIG_SECOND_TEMPLATE,VOICE_CONFIG_SECOND_BINDINGS)
    symbol='lot7p_voice_configure_first_' if first else 'lot7p_voice_configure_second_';entry=REPLACEMENTS[source];size=len(data)
    if (type(fragment) is not cls or fragment.data!=data or fragment.bindings!=bindings or entry.get('symbol')!=symbol or entry.get('size')!=size or
            entry.get('kind','code')!='code' or entry.get('entry_offset',0)!=0 or entry.get('data_ranges',[])!=[] or defines.get('CODE_BASE')!=start):raise ValueError('Wrong complete voice configuration fragment or attribution')
    if row['size']!=size or edition.get('size',size)!=size or edition.get('fields',row['fields'])!=VOICE_CONFIG_FIELDS[source]:raise ValueError('Wrong voice configuration relocation layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text());targets,starts=voice_config_context(blob,manifest,version,name)
    if starts[source]!=start:raise ValueError('Displaced voice configuration public')
    b,call=bindings;target=targets[b.define];helper=targets[call.define]
    if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong voice index DATA target')
    if edition.get('calls',{}).get(call.define)!=helper-start or defines.get(call.define)!=helper-start:raise ValueError('Wrong voice channel call target')
    defines[b.define]=target
    return {6:(2,target,2)},[dict(offset=6,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=2)],[dict(offset=call.offset,symbol=call.symbol,target_source=call.target_source,code_offset=helper,interior_offset=0)]

RUNTIME_SMALL_CODE_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/available_stack_bytes.asm': (190738,
                                                                                 9,
                                                                                 '836d427e2e7997826fbe5731649300711150364bff9288377e28066795c999db'),
                                          'src/game/check_stack_limit.asm': (155218,
                                                                             29,
                                                                             'aed5e70efbe4fb4daa3fb0acff810c85807b0b8c2f1e0f8740a7deb5cd3debd1'),
                                          'src/game/initialize_voice_runtime.asm': (193872,
                                                                                    216,
                                                                                    'e5f95ccc0d4e3e0d3cfa1007619148ea6f86c491dbfe73a5c4f78b24f47beb27'),
                                          'src/game/voice_operation_30140.asm': (196624,
                                                                                 16,
                                                                                 'ed6f06b069a680ffe8406ff5ddcb0d39ff739084c345cb6a7460f7e65ccf4eb3')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/available_stack_bytes.asm': (158978,
                                                                                 9,
                                                                                 'c8d640432823b9d8fbe61d7ea579cd75196c654a61b355e97d3f3618176bd289'),
                                          'src/game/check_stack_limit.asm': (123466,
                                                                             29,
                                                                             'a2fc6e0951bfb3f18b5d09150e893e734c7b6189735a31670dfe9a8eef5c7e1d'),
                                          'src/game/initialize_voice_runtime.asm': (162112,
                                                                                    216,
                                                                                    'db9188a0de31c90541ac8e3fc2671b976f432142734823468b7b2a7c4670db9a'),
                                          'src/game/voice_operation_30140.asm': (164864,
                                                                                 16,
                                                                                 'ef2e3e0fc4a19e35cebe2988a541536579c069eeb2cb19150f51a2fff7e28421')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/available_stack_bytes.asm': (191042,
                                                                          9,
                                                                          '56f5360abf1cc585a5da38074f9ff725464bd320ee551b31ae704f7435f8c143'),
                                   'src/game/check_stack_limit.asm': (155558,
                                                                      29,
                                                                      '71ce17a4247644c3c59bf8b780581f2c6e48cc6cb9f1a05e745e2c48cc259c3f'),
                                   'src/game/initialize_voice_runtime.asm': (194176,
                                                                             216,
                                                                             'd909a230675be4c62edccbc35594b11e88fffe1641e1e36fd35247465172fa95'),
                                   'src/game/voice_operation_30140.asm': (196928,
                                                                          16,
                                                                          'fba4f665e0b204e5805ae32396299425523972bb86a78040e1078ca72a062017')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/available_stack_bytes.asm': (159010,
                                                                          9,
                                                                          '613f3ac95faf8c30e71df68ef737ee59cdb54934f1976ea2b6f86344b9651931'),
                                   'src/game/check_stack_limit.asm': (123518,
                                                                      29,
                                                                      '2bd5039f4328f97f3b3038caa15fcc5144687a5c8c272831bdefbc6206a197e5'),
                                   'src/game/initialize_voice_runtime.asm': (162144,
                                                                             216,
                                                                             '568b5034f12a6314ef3e824d9d9070ec437aa9b2c68037426fb1d361bec9c61d'),
                                   'src/game/voice_operation_30140.asm': (164896,
                                                                          16,
                                                                          'df42e51d846c6175c4e2fc1cfd46adc0e660dde31c7e8cf266fb133fc707fa0a')}}
RUNTIME_SMALL_DATA_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): (16416,
                                          2044,
                                          'ddf9657bd43482f26565c5d105adfcc2a1bc883d053117bb330ab1a6011d3258'),
 ('patched-1994-11-04', 'LTART000.DAT'): (16648,
                                          2044,
                                          'ddf9657bd43482f26565c5d105adfcc2a1bc883d053117bb330ab1a6011d3258'),
 ('retail-1.00', 'LAART000.DAT'): (8048,
                                   2044,
                                   'ddf9657bd43482f26565c5d105adfcc2a1bc883d053117bb330ab1a6011d3258'),
 ('retail-1.00', 'LTART000.DAT'): (7948,
                                   2044,
                                   'ddf9657bd43482f26565c5d105adfcc2a1bc883d053117bb330ab1a6011d3258')}
RUNTIME_SMALL_FIELDS={'src/game/available_stack_bytes.asm': [{'delta': None,
                                         'sites': [4],
                                         'symbol': 'STACK_BOTTOM',
                                         'target': 2,
                                         'width': 2}],
 'src/game/check_stack_limit.asm': [{'delta': None,
                                     'sites': [10],
                                     'symbol': 'STACK_BOTTOM',
                                     'target': 2,
                                     'width': 2},
                                    {'delta': None,
                                     'sites': [22],
                                     'symbol': 'STACK_SELECTOR',
                                     'target': 2,
                                     'width': 2}],
 'src/game/initialize_voice_runtime.asm': [{'delta': None,
                                            'sites': [14],
                                            'symbol': 'VOICE_RUNTIME_ACTIVE',
                                            'target': 2,
                                            'width': 2},
                                           {'delta': None,
                                            'sites': [20],
                                            'symbol': 'VOICE_RUNTIME_FLAG_1',
                                            'target': 2,
                                            'width': 4},
                                           {'delta': None,
                                            'sites': [26],
                                            'symbol': 'VOICE_RUNTIME_FLAG_0',
                                            'target': 2,
                                            'width': 4},
                                           {'delta': None,
                                            'sites': [31],
                                            'symbol': 'VOICE_RECORDS',
                                            'target': 2,
                                            'width': 4},
                                           {'delta': None,
                                            'sites': [157],
                                            'symbol': 'VOICE_COUNT',
                                            'target': 2,
                                            'width': 4},
                                           {'delta': 3764,
                                            'sites': [166],
                                            'symbol': 'VOICE_TIMER_CALLBACK',
                                            'target': 1,
                                            'width': 4},
                                           {'delta': None,
                                            'sites': [173],
                                            'symbol': 'ACTIVE_VOICE_COUNT',
                                            'target': 2,
                                            'width': 4},
                                           {'delta': 4004,
                                            'sites': [187],
                                            'symbol': 'VOICE_INTERRUPT_CALLBACK',
                                            'target': 1,
                                            'width': 4}],
 'src/game/voice_operation_30140.asm': [{'delta': None,
                                         'sites': [6],
                                         'symbol': 'VOICE_RUNTIME_FLAG_1',
                                         'target': 2,
                                         'width': 4}]}

def require_runtime_small_editions(row):
    size={'available_stack_bytes':9,'voice_operation_30140':16}[row['source']]
    editions=row.get('editions',[]);keys=[(e.get('version'),e.get('name')) for e in editions]
    if (type(row.get('size')) is not int or row['size']!=size or len(keys)!=4 or len(set(keys))!=4 or set(keys)!=set(RUNTIME_SMALL_CODE_ANCHORS) or
            any(type(e.get('size',size)) is not int or e.get('size',size)!=size for e in editions)):
        raise ValueError('Runtime small leaves require four unique complete editions')

def runtime_small_context(blob,manifest,version,name):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or blob is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:raise ValueError('Runtime small leaves require a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):raise ValueError('Runtime small manifest identity differs')
    layout,pages,data_at=parse(blob);stored=(layout.data_pages-1)*4096+layout.final_page_size;data_start=data_at+layout.code_pages*4096
    def piece(source,start,size,base,bound,digest):
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(rows)!=1:raise ValueError('Missing unique full runtime small anchor')
        p,a=rows[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=base+start or not 0<=start<=bound-size:raise ValueError('Sliced or displaced runtime small anchor')
        code=blob[base+start:base+start+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete runtime small anchor differs')
        return code
    begin,size,digest=RUNTIME_SMALL_DATA_ANCHORS[key]
    data=piece('src/game/sound_driver_data.asm',begin,size,data_start,min(stored,layout.data_size,len(blob)-data_start),digest)
    require_no_intersecting_fixups(pages,layout.code_pages*4096+begin,size)
    stack=begin+2004
    if stack%4 or stack+4>min(stored,layout.data_size,0x10000) or data[2004:2008]!=bytes(4):raise ValueError('Stack bottom is not an aligned initialized word')
    starts={};codes={}
    for source,(at,size,digest) in RUNTIME_SMALL_CODE_ANCHORS[key].items():
        code=piece(source,at,size,data_at,min(layout.code_size,len(blob)-data_at),digest);codes[source]=code;starts[source]=at;expected={}
        for f in RUNTIME_SMALL_FIELDS[source]:
            for site in f['sites']:
                target=int.from_bytes(code[site:site+4],'little');limit=layout.code_size if f['target']==1 else layout.data_size
                if not 0<=target<limit or (f['width']==2 and target>0xffff):raise ValueError('Runtime small context target outside object')
                expected[site]=(f['target'],target,f['width'])
        require_canonical_page_fixups(pages,at,size,expected)
    if any(int.from_bytes(codes[s][o:o+4],'little')!=stack for s,o in [('src/game/available_stack_bytes.asm',4),('src/game/check_stack_limit.asm',10)]):
        raise ValueError('Stack bottom readers disagree with DATA anchor')
    init=codes['src/game/initialize_voice_runtime.asm'];records=int.from_bytes(init[31:35],'little')
    # Independent record-base operand and fixed BSS layout, corroborated by
    # both byte-store operands; no stored file bytes are invented for BSS.
    flag=records+7075
    if records%4 or records<stored or flag>=layout.data_size:raise ValueError('Voice flag is outside bounded BSS layout')
    if (int.from_bytes(init[20:24],'little')!=flag or int.from_bytes(init[26:30],'little')!=flag-1 or
            int.from_bytes(codes['src/game/voice_operation_30140.asm'][6:10],'little')!=flag):raise ValueError('Voice byte flag targets disagree')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+flag,1)
    return {'STACK_BOTTOM':stack,'VOICE_RUNTIME_FLAG_1':flag},starts

def runtime_small_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import StackDistanceFragment,VoiceFlagFragment,STACK_DISTANCE_TEMPLATE,VOICE_FLAG_TEMPLATE,STACK_DISTANCE_BINDINGS,VOICE_FLAG_BINDINGS
    stack=row['source']=='available_stack_bytes';source='src/game/'+row['source']+'.asm'
    cls,data,bindings=(StackDistanceFragment,STACK_DISTANCE_TEMPLATE,STACK_DISTANCE_BINDINGS) if stack else (VoiceFlagFragment,VOICE_FLAG_TEMPLATE,VOICE_FLAG_BINDINGS)
    symbol='lot7p_available_stack_bytes_' if stack else 'lot7p_set_voice_runtime_flag_1_';entry=REPLACEMENTS[source];size=len(data)
    if (type(fragment) is not cls or fragment.data!=data or fragment.bindings!=bindings or entry.get('symbol')!=symbol or entry.get('size')!=size or
            entry.get('kind','code')!='code' or entry.get('entry_offset',0)!=0 or entry.get('data_ranges',[])!=[] or defines.get('CODE_BASE')!=start):raise ValueError('Wrong runtime small fragment or attribution')
    if row['size']!=size or edition.get('size',size)!=size or edition.get('fields',row['fields'])!=RUNTIME_SMALL_FIELDS[source]:raise ValueError('Wrong runtime small relocation layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text());targets,starts=runtime_small_context(blob,manifest,version,name)
    if starts[source]!=start:raise ValueError('Displaced runtime small public')
    b=bindings[0];target=targets[b.define];width=2 if stack else 4
    if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong runtime small DATA binding')
    defines[b.define]=target
    return {b.offset:(2,target,width)},[dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=width)]

VOICE_CRITICAL_CODE_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/voice_support_35be8.asm': (219832,
                                                                               19,
                                                                               '450891f085684abed3abdc376fcc6b4e695f2f1bea366eead4acfb5698684316'),
                                          'src/game/voice_support_35bfb.asm': (219851,
                                                                               8,
                                                                               'a3c254a53467dd504f554fa34a9f16b5f375c43c53695e2fc3b7476c8e3b7d6e'),
                                          'src/game/voice_support_35c03.asm': (219859,
                                                                               30,
                                                                               'fbfd0628caed54ab2f43363e92eec03805410387c341f4670e2250b0dc2fc712'),
                                          'src/game/voice_support_35c22.asm': (219890,
                                                                               54,
                                                                               '676dcb94e06f9839fbe376cca9c576a5db68a452a559844ed2d981c2b234ae09')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/voice_support_35be8.asm': (188072,
                                                                               19,
                                                                               '1707c3a867671a7affb5781412d1a135581905c91e91f46d6aafca4dd0a619a7'),
                                          'src/game/voice_support_35bfb.asm': (188091,
                                                                               8,
                                                                               'b3a321c34343cef32c608cedf6864481e663157d2bcfdbfc62ec747a5815f95f'),
                                          'src/game/voice_support_35c03.asm': (188099,
                                                                               30,
                                                                               '70c95fce8b402da39a686177d03f8d94e0d511ffccb4c79a0decdc8e1bed3ab5'),
                                          'src/game/voice_support_35c22.asm': (188130,
                                                                               54,
                                                                               'cf822f4ccd4eb5d9fc1adbe59356a7e865e5bc405facb80d13d23bd1702f0286')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/voice_support_35be8.asm': (220136,
                                                                        19,
                                                                        '921233a53f5c1289d00f3174287495852b995c50ff771b06e50709f51bf574c8'),
                                   'src/game/voice_support_35bfb.asm': (220155,
                                                                        8,
                                                                        'aab731beabd123ae4c352275737ee092f450883aa51b35cf25146909b1b3cbe1'),
                                   'src/game/voice_support_35c03.asm': (220163,
                                                                        30,
                                                                        'f323c00a0321699c61565e6c0335e9d051da250cb77bd920bec55ec5754d2ba4'),
                                   'src/game/voice_support_35c22.asm': (220194,
                                                                        54,
                                                                        '3ab1e9c6068157bd69e6e79ebb6ea764d54a6c994df549baec67384bfe02482b')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/voice_support_35be8.asm': (188104,
                                                                        19,
                                                                        'a049b2c0c547eac64f279430592bed9caa428ca4e90198f790bb222c043ca8b3'),
                                   'src/game/voice_support_35bfb.asm': (188123,
                                                                        8,
                                                                        '99b07f924bbe360e37f147722286445d43a31e8f9636ff6466ff70a998745ff0'),
                                   'src/game/voice_support_35c03.asm': (188131,
                                                                        30,
                                                                        'ccba8e43116eec3ca8431699715ecc9142c414083159a15063e74b07956f44cd'),
                                   'src/game/voice_support_35c22.asm': (188162,
                                                                        54,
                                                                        '98586211b76b854926f53f6ebe98aa4a39ee49f498767c5ade03b674e38f30a1')}}
VOICE_CRITICAL_FIELDS={
 'src/game/voice_support_35be8.asm':[(3,'STATE_332C',2),(12,'VOICE_CRITICAL_DEPTH',4)],
 'src/game/voice_support_35bfb.asm':[(3,'VOICE_CRITICAL_DEPTH',4)],
 'src/game/voice_support_35c03.asm':[(6,'VOICE_CRITICAL_DEPTH',4)],
 'src/game/voice_support_35c22.asm':[(6,'VOICE_CRITICAL_DEPTH',4),(13,'VOICE_CRITICAL_DEPTH',4),(26,'VOICE_PENDING_FLAGS',4),(39,'VOICE_PENDING_FLAGS',4)],
}

def require_voice_critical_editions(row):
    size={'voice_support_35be8':19,'voice_support_35bfb':8}[row['source']]
    editions=row.get('editions',[]);keys=[(e.get('version'),e.get('name')) for e in editions]
    if (type(row.get('size')) is not int or row['size']!=size or len(keys)!=4 or len(set(keys))!=4 or set(keys)!=set(VOICE_CRITICAL_CODE_ANCHORS) or
            any(type(e.get('size',size)) is not int or e.get('size',size)!=size for e in editions)):
        raise ValueError('Voice critical state requires four unique complete editions')

def voice_critical_context(blob,manifest,version,name):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or blob is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('Voice critical state requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):raise ValueError('Voice critical manifest identity differs')
    layout,pages,data_at=parse(blob);stored=(layout.data_pages-1)*4096+layout.final_page_size
    # Reuse the complete initialized-data and independent note-record BSS pins.
    init=voice_initializer_targets(blob,manifest,version,name)
    state=init['STATE_32F8']+52;depth=init['STATE_F5DBC']-24
    if (state%2 or not 0<=state<=min(stored,layout.data_size,0x10000)-2 or
            blob[data_at+layout.code_pages*4096+state:data_at+layout.code_pages*4096+state+2]!=bytes(2)):
        raise ValueError('Voice reset state is not an initialized word')
    if depth%2 or not stored+2<=depth<=layout.data_size-2:raise ValueError('Voice critical depth is not a bounded BSS word')
    for target in (state,depth):require_no_intersecting_fixups(pages,layout.code_pages*4096+target,2)
    require_no_intersecting_fixups(pages,layout.code_pages*4096+depth-2,1)
    targets={'STATE_332C':state,'VOICE_CRITICAL_DEPTH':depth,'VOICE_PENDING_FLAGS':depth-2};starts={}
    for source,(at,size,digest) in VOICE_CRITICAL_CODE_ANCHORS[key].items():
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(rows)!=1:raise ValueError('Missing unique complete voice critical context')
        p,a=rows[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=min(layout.code_size,len(blob)-data_at)-size:
            raise ValueError('Sliced or displaced voice critical context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete voice critical code differs')
        expected={o:(2,targets[d],width) for o,d,width in VOICE_CRITICAL_FIELDS[source]}
        for site,(_,target,_) in expected.items():
            if int.from_bytes(code[site:site+4],'little')!=target:raise ValueError('Voice critical reader target differs')
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    enter=starts['src/game/voice_support_35c03.asm'];increment=starts['src/game/voice_support_35bfb.asm']
    if int.from_bytes(blob[data_at+enter+14:data_at+enter+18],'little',signed=True)+enter+18!=increment:
        raise ValueError('Voice critical enter calls the wrong increment entry')
    return targets,starts

def voice_critical_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import (VoiceResetFragment,VoiceIncrementFragment,VOICE_RESET_TEMPLATE,VOICE_INCREMENT_TEMPLATE,VOICE_RESET_BINDINGS,VOICE_INCREMENT_BINDINGS)
    source='src/game/'+row['source']+'.asm';reset=row['source']=='voice_support_35be8'
    cls,data,bindings=(VoiceResetFragment,VOICE_RESET_TEMPLATE,VOICE_RESET_BINDINGS) if reset else (VoiceIncrementFragment,VOICE_INCREMENT_TEMPLATE,VOICE_INCREMENT_BINDINGS)
    entry=REPLACEMENTS[source];size=len(data)
    symbol='lot7p_reset_voice_critical_state_' if reset else 'lot7p_increment_voice_critical_depth_'
    if (type(fragment) is not cls or fragment.data!=data or fragment.bindings!=bindings or entry.get('size')!=size or entry.get('symbol')!=symbol or
            entry.get('kind','code')!='code' or entry.get('entry_offset',0)!=0 or entry.get('data_ranges',[])!=[] or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete voice critical fragment or attribution')
    fields=[dict(symbol=d,target=2,width=width,delta=None,sites=[o]) for o,d,width in VOICE_CRITICAL_FIELDS[source]]
    if row.get('size')!=size or edition.get('size',size)!=size or edition.get('fields',row['fields'])!=fields:raise ValueError('Wrong voice critical relocation layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text());targets,starts=voice_critical_context(blob,manifest,version,name)
    if starts[source]!=start:raise ValueError('Displaced voice critical public')
    expected={};absolute=[]
    for b in bindings:
        target=targets[b.define];width=2 if b.define=='STATE_332C' else 4
        if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong voice critical DATA binding')
        defines[b.define]=target;expected[b.offset]=(2,target,width)
        absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=width))
    return expected,absolute

FX09_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (169573,
                                                                                        1344,
                                                                                        '62716a2b7240c3055c7d531d038c13b4741eabb1742bdb8f8026775fb5fcd8c9'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (171405,
                                                                                        3683,
                                                                                        'ec61539e825a4c24b84aca4d86df1f8d19486d9fc3c9561b5ae4abdcae7bbbbe'),
                                          'src/game/audio_backend_query_28820.asm': (165616,
                                                                                     1297,
                                                                                     'a61ca742720570d253b85e6bf09bb4aa874f9ba752ae5e6652c70717a8f0fb6f'),
                                          'src/game/fx_operation_09.asm': (147928,
                                                                           156,
                                                                           'b1ec63e02463507030df45334084f7eaec82ca78852e62d66dcd415e0df1a22c')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (137813,
                                                                                        1344,
                                                                                        'f4bde3ea4ae4cdad26615ba9d5fbfd8b32e9ed915ac30f90fce6f155033ce2a9'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (139645,
                                                                                        3683,
                                                                                        '0c7d4febbc7f675eee6a5280e812460d2dc8631ed2a6d708280fb9cf28c325a6'),
                                          'src/game/audio_backend_query_28820.asm': (133856,
                                                                                     1297,
                                                                                     'c67f57eff4fa2073cd916a4636440396e143f3de0dff4998ce55a2b0fd40e53d'),
                                          'src/game/fx_operation_09.asm': (116216,
                                                                           156,
                                                                           '778dfadea81fc2b948dc343ecff37787e4d933d4b122b022aee1d3adaa6ed312')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (169877,
                                                                                 1344,
                                                                                 '786db2aedca1c8a1682a7ad5a1d36210fb866a020ed2dcd0acf9e5aea9acfdef'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (171709,
                                                                                 3683,
                                                                                 '5be43fb97a2cf5ea37a064ffb912f08566dd4090a54a0d192864435ea5ffb2a2'),
                                   'src/game/audio_backend_query_28820.asm': (165920,
                                                                              1297,
                                                                              'da92b1d216ec7c6ad78fbcbddbeb5a0b0a15cd053e8a8ead05a399ddd0bb3c7c'),
                                   'src/game/fx_operation_09.asm': (148296,
                                                                    156,
                                                                    '782332851ebb88a50e044acb157470129e6976f7dd36aee123109b4845f1eaac')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (137845,
                                                                                 1344,
                                                                                 '4ff7c8858a039e46432d07512238ba027043dda50dfc04e92b43a1172fde733c'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (139677,
                                                                                 3683,
                                                                                 '864652091b742a761963a01095ad3ff53b8a965dc59da75c2765a6b1c9f2069b'),
                                   'src/game/audio_backend_query_28820.asm': (133888,
                                                                              1297,
                                                                              'b247deb01a58409a0b6a140ad07db5c6b1ef2db3cd6c9966d01c8dcda430baa9'),
                                   'src/game/fx_operation_09.asm': (116296,
                                                                    156,
                                                                    '28b8de6d31bbbb4c2f97e68553622a92069e2b2b7fc9643cf68597db8468de86')}}
FX09_CONTEXT_FIELDS={
'src/game/audio_backend_dispatch_29795.asm': [
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [25]},
    {'symbol': 'STATE_1F8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [32]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [44]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [57, 168, 195, 348, 459, 566, 686, 733]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [72]},
    {'symbol': 'CODE_29795', 'target': 1, 'width': 4, 'delta': 0, 'sites': [85]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [200, 571]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [216, 591, 801]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [221, 596, 722, 772, 796]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [239, 254, 618, 629]},
    {'symbol': 'STATE_1FA8', 'target': 2, 'width': 2, 'delta': None, 'sites': [279, 303]},
    {'symbol': 'STATE_1FA4', 'target': 2, 'width': 2, 'delta': None, 'sites': [289, 309, 321, 326]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [295]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [373, 405, 450, 511, 554, 639, 672, 869, 933, 965, 1005, 1033, 1071, 1219]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [389, 431, 492, 653, 854, 914, 1024]},
    {'symbol': 'STATE_1FAC', 'target': 2, 'width': 2, 'delta': None, 'sites': [830, 837, 848, 859, 896]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [995]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1306]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [1314]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 89, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 100, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 111, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 122, 'sites': [12]},
],
'src/game/audio_backend_dispatch_29ebd.asm': [
    {'symbol': 'CODE_29EBD', 'target': 1, 'width': 4, 'delta': 0, 'sites': [234]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [407, 2966]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [483, 866, 1631, 2096, 2235, 2268, 2319]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [502, 539, 843, 885, 1667, 1692, 1779, 1927, 1965, 1986, 2007, 2019, 2029, 2254, 2280]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [786, 1805, 2451]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [800, 1797, 2292, 2446]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [958, 1445, 1454]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [965, 1475]},
    {'symbol': 'STATE_1F68', 'target': 2, 'width': 2, 'delta': None, 'sites': [1024, 1074, 1226, 1341, 1349]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [1057]},
    {'symbol': 'STATE_EEBEC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1149, 1191, 1743, 2954]},
    {'symbol': 'STATE_1F64', 'target': 2, 'width': 2, 'delta': None, 'sites': [1244]},
    {'symbol': 'STATE_EEBF0', 'target': 2, 'width': 4, 'delta': None, 'sites': [1288, 1316, 1709, 1721, 1737, 2948]},
    {'symbol': 'STATE_EC9CC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1460]},
    {'symbol': 'STATE_EC9EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1466]},
    {'symbol': 'STATE_EC80D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1484]},
    {'symbol': 'STATE_EC9AD', 'target': 2, 'width': 4, 'delta': None, 'sites': [1491]},
    {'symbol': 'STATE_ECA0D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1499]},
    {'symbol': 'STATE_1F74', 'target': 2, 'width': 2, 'delta': None, 'sites': [1574, 1602, 2199]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1608, 2081]},
    {'symbol': 'STATE_1F90', 'target': 2, 'width': 2, 'delta': None, 'sites': [1654, 1758, 1846, 2412, 2441]},
    {'symbol': 'STATE_EEC00', 'target': 2, 'width': 4, 'delta': None, 'sites': [1749, 2972]},
    {'symbol': 'STATE_1F78', 'target': 2, 'width': 2, 'delta': None, 'sites': [1790, 2436]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [1812, 1841, 2456]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1820, 1836, 2461]},
    {'symbol': 'STATE_EEBFC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1875, 2039, 2428, 2978]},
    {'symbol': 'STATE_1F70', 'target': 2, 'width': 2, 'delta': None, 'sites': [2075, 2313, 2361]},
    {'symbol': 'STATE_EEBF8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2086, 2960]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [2143]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [2162, 2477]},
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [2168]},
    {'symbol': 'STATE_EEC0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2522, 2594, 2913]},
    {'symbol': 'STATE_EEC10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2585, 2602, 2907]},
    {'symbol': 'STATE_EED14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2626, 2700, 3021, 3467]},
    {'symbol': 'STATE_EED18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2631, 3026]},
    {'symbol': 'STATE_EED10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2647, 3016, 3043, 3574]},
    {'symbol': 'STATE_EED0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2652, 3011, 3048, 3556, 3569]},
    {'symbol': 'STATE_1FC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [2670, 2682]},
    {'symbol': 'STATE_1FCC', 'target': 2, 'width': 2, 'delta': None, 'sites': [2727, 2822, 2849, 3111, 3167, 3198, 3334, 3519, 3547]},
    {'symbol': 'STATE_EED2C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2772, 2869, 3038]},
    {'symbol': 'STATE_EED30', 'target': 2, 'width': 4, 'delta': None, 'sites': [2878]},
    {'symbol': 'STATE_EEC18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2919]},
    {'symbol': 'STATE_EEC14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2925]},
    {'symbol': 'STATE_EEBE8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2936]},
    {'symbol': 'STATE_EEBE4', 'target': 2, 'width': 4, 'delta': None, 'sites': [2942]},
    {'symbol': 'STATE_EEC08', 'target': 2, 'width': 4, 'delta': None, 'sites': [2984]},
    {'symbol': 'STATE_EEC04', 'target': 2, 'width': 4, 'delta': None, 'sites': [2990]},
    {'symbol': 'STATE_EED1C', 'target': 2, 'width': 4, 'delta': None, 'sites': [3002]},
    {'symbol': 'STATE_D8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3231]},
    {'symbol': 'STATE_D94', 'target': 2, 'width': 2, 'delta': None, 'sites': [3237]},
    {'symbol': 'STATE_D9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3245, 3251]},
    {'symbol': 'STATE_1FB8', 'target': 2, 'width': 2, 'delta': None, 'sites': [3303, 3389, 3404]},
    {'symbol': 'STATE_1FBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3443, 3494, 3602, 3620, 3631, 3655, 3661, 3669]},
    {'symbol': 'STATE_1FC0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3456]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 126, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 136, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 183, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 193, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 193, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 193, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 238, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 255, 'sites': [28]},
    {'symbol': 'TABLE_TARGET_8', 'target': 1, 'width': 4, 'delta': 193, 'sites': [32]},
    {'symbol': 'TABLE_TARGET_9', 'target': 1, 'width': 4, 'delta': 296, 'sites': [36]},
],
'src/game/audio_backend_query_28820.asm': [
    {'symbol': 'CODE_28820', 'target': 1, 'width': 4, 'delta': 0, 'sites': [32, 53]},
    {'symbol': 'STATE_1F3C', 'target': 2, 'width': 2, 'delta': None, 'sites': [37, 216, 429, 663, 1150, 1222, 1290]},
    {'symbol': 'STATE_BB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [58]},
    {'symbol': 'STATE_BC4', 'target': 2, 'width': 2, 'delta': None, 'sites': [64]},
    {'symbol': 'STATE_BEC', 'target': 2, 'width': 2, 'delta': None, 'sites': [70]},
    {'symbol': 'STATE_C14', 'target': 2, 'width': 2, 'delta': None, 'sites': [76]},
    {'symbol': 'STATE_1F34', 'target': 2, 'width': 2, 'delta': None, 'sites': [189, 378, 404, 615, 672, 683, 690, 701, 1036, 1050, 1106, 1172, 1244]},
    {'symbol': 'STATE_1F20', 'target': 2, 'width': 2, 'delta': None, 'sites': [197, 245, 416, 495, 732]},
    {'symbol': 'STATE_1F24', 'target': 2, 'width': 2, 'delta': None, 'sites': [251, 304, 321, 737]},
    {'symbol': 'STATE_EC780', 'target': 2, 'width': 4, 'delta': None, 'sites': [257, 364, 371, 723, 1062]},
    {'symbol': 'STATE_EC78C', 'target': 2, 'width': 4, 'delta': None, 'sites': [265, 645, 718]},
    {'symbol': 'STATE_1F28', 'target': 2, 'width': 2, 'delta': None, 'sites': [273, 287, 1081, 1217]},
    {'symbol': 'STATE_EC77C', 'target': 2, 'width': 4, 'delta': None, 'sites': [281, 746]},
    {'symbol': 'STATE_EC784', 'target': 2, 'width': 4, 'delta': None, 'sites': [346, 763]},
    {'symbol': 'STATE_1F2C', 'target': 2, 'width': 2, 'delta': None, 'sites': [468, 610, 629, 788]},
    {'symbol': 'STATE_EC788', 'target': 2, 'width': 4, 'delta': None, 'sites': [474, 605, 794]},
    {'symbol': 'STATE_1F38', 'target': 2, 'width': 2, 'delta': None, 'sites': [1095, 1142, 1212, 1236, 1280]},
    {'symbol': 'STATE_1F30', 'target': 2, 'width': 2, 'delta': None, 'sites': [1116, 1131, 1199, 1254, 1269]},
    {'symbol': 'CODE_2894C', 'target': 1, 'width': 4, 'delta': 300, 'sites': [1184]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 36, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 36, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 57, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 63, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 69, 'sites': [16]},
],
'src/game/fx_operation_09.asm': [
    {'symbol': 'FX_DEVICE', 'target': 2, 'width': 2, 'delta': None, 'sites': [38]},
    {'symbol': 'FX_OPERATION_09_TABLE', 'target': 1, 'width': 4, 'delta': 0, 'sites': [53]},
    {'symbol': 'FX_ERROR', 'target': 2, 'width': 2, 'delta': None, 'sites': [80, 127, 146]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 57, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 57, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 97, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 134, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 134, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 87, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 57, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 150, 'sites': [28]},
],
}
FX09_INTERIORS={'FUNCTION_29C68': 1235, 'FUNCTION_2AB24': 3175, 'FUNCTION_289A8': 392}
FX09_TARGET_SOURCES={'FUNCTION_29C68': 'src/game/audio_backend_dispatch_29795.asm', 'FUNCTION_2AB24': 'src/game/audio_backend_dispatch_29ebd.asm', 'FUNCTION_289A8': 'src/game/audio_backend_query_28820.asm'}

def require_fx09_editions(row):
    editions=row.get('editions',[])
    keys=[(e.get('version'),e.get('name')) for e in editions]
    if (type(row.get('size')) is not int or row['size']!=156 or len(keys)!=4 or
            len(set(keys))!=4 or set(keys)!=set(FX09_ANCHORS) or
            any(type(e.get('size',row['size'])) is not int or e.get('size',row['size'])!=156 for e in editions)):
        raise ValueError('FX09 requires four unique complete 156-byte editions')


def fx09_context(blob,manifest,version,name,start):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('FX09 requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('FX09 manifest identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at);starts={}
    for source,(at,size,digest) in FX09_ANCHORS[key].items():
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('FX09 requires unique full contexts')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced FX09 context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete FX09 context bytes differ')
        expected={}
        for field in FX09_CONTEXT_FIELDS[source]:
            for site in field['sites']:
                target=int.from_bytes(code[site:site+4],'little');obj=field['target'];width=field['width']
                limit=layout.code_size if obj==1 else layout.data_size
                if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('FX09 context target outside object')
                expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    if starts['src/game/fx_operation_09.asm']!=start:raise ValueError('Displaced FX09 public')
    heap=heap_tail_targets(blob,manifest,version,name)
    device=heap['HEAP_LAST_REGION']+20
    data_start=data_at+layout.code_pages*4096;stored=(layout.data_pages-1)*4096+layout.final_page_size
    if device%4 or not 0<=device<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+device:data_start+device+4]!=bytes.fromhex('ffffffff'):
        raise ValueError('FX device is not the aligned initialized DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+device,4)
    error=device+4
    if not 0<=error<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+error:data_start+error+4]!=bytes(4):
        raise ValueError('FX error is not the initialized adjacent DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+error,4)
    targets={'FX_DEVICE':device,'FX_ERROR':error}
    for define,delta in FX09_INTERIORS.items():
        parent=FX09_TARGET_SOURCES[define]
        targets[define]=starts[parent]+delta
    return targets


def fx09_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import Fx09Fragment,FX09_PUBLIC,FX09_TEMPLATE,FX09_BINDINGS
    entry=REPLACEMENTS['src/game/fx_operation_09.asm']
    if (type(fragment) is not Fx09Fragment or fragment.data!=FX09_TEMPLATE or fragment.bindings!=FX09_BINDINGS or
            fragment.internal_targets!=Fx09Fragment.internal_targets or entry.get('symbol')!=FX09_PUBLIC or entry.get('size')!=156 or
            entry.get('entry_offset')!=32 or entry.get('data_ranges')!=[[0,32]] or entry.get('kind','code')!='code' or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete FX09 fragment or attribution')
    if row['source']!='fx_operation_09' or row['size']!=156 or edition.get('size',156)!=156 or edition.get('fields',row['fields'])!=FX09_CONTEXT_FIELDS['src/game/fx_operation_09.asm']:
        raise ValueError('Wrong complete FX09 relocation layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=fx09_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Wrong FX09 native call')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=FX09_INTERIORS[b.define]))
        else:
            if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong FX09 device target')
            defines[b.define]=target;expected[b.offset]=(2,target,2)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=2))
    for site,delta in fragment.internal_targets:
        expected[site]=(1,start+delta,4)
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/fx_operation_09.asm',target_object=1,target_offset=start+delta,record_width=4,internal=True))
    if 'FX_OPERATION_09_TABLE' in defines and defines['FX_OPERATION_09_TABLE']!=start:raise ValueError('Wrong FX09 table base')
    defines['FX_OPERATION_09_TABLE']=start
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,156,expected)
    return expected,absolute,relative



FX01_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29ebd.asm': (171405,
                                                                                        3683,
                                                                                        'ec61539e825a4c24b84aca4d86df1f8d19486d9fc3c9561b5ae4abdcae7bbbbe'),
                                          'src/game/audio_backend_dispatch_2ad20.asm': (175088,
                                                                                        1198,
                                                                                        'e2af7c1ade704959bb9ceae79f17ade51a295f015e190680d65045bca0a218d6'),
                                          'src/game/audio_backend_query_28820.asm': (165616,
                                                                                     1297,
                                                                                     'a61ca742720570d253b85e6bf09bb4aa874f9ba752ae5e6652c70717a8f0fb6f'),
                                          'src/game/audio_backend_query_2b1d0.asm': (176288,
                                                                                     832,
                                                                                     'd74070f4a474d870d260e31a70b37d7b57dc65010157acc0714f444b2350c066'),
                                          'src/game/fx_operation_01.asm': (146696,
                                                                           136,
                                                                           'c880d71ffdd08057e8b7322552dfff7b248e5592fc23d184761f1ed7d134d93e')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29ebd.asm': (139645,
                                                                                        3683,
                                                                                        '0c7d4febbc7f675eee6a5280e812460d2dc8631ed2a6d708280fb9cf28c325a6'),
                                          'src/game/audio_backend_dispatch_2ad20.asm': (143328,
                                                                                        1198,
                                                                                        '9b1981b4f89e44278808dcfd7d1a6d735d32e1c436dbb201878a3a359809248a'),
                                          'src/game/audio_backend_query_28820.asm': (133856,
                                                                                     1297,
                                                                                     'c67f57eff4fa2073cd916a4636440396e143f3de0dff4998ce55a2b0fd40e53d'),
                                          'src/game/audio_backend_query_2b1d0.asm': (144528,
                                                                                     832,
                                                                                     'b1239c0719c2d48f25a84cd9a4ee71e66e21bef3881507c26fe80d75da45873e'),
                                          'src/game/fx_operation_01.asm': (114984,
                                                                           136,
                                                                           'b5eea47ce6098fc9cd7b0b4ef2e988310e0c334ac3d4d35441543674c8947acc')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29ebd.asm': (171709,
                                                                                 3683,
                                                                                 '5be43fb97a2cf5ea37a064ffb912f08566dd4090a54a0d192864435ea5ffb2a2'),
                                   'src/game/audio_backend_dispatch_2ad20.asm': (175392,
                                                                                 1198,
                                                                                 'bd2f6f89865ecbd3f731f921220405019c5129b46aa4aa1e5e4ecdad69bbfaba'),
                                   'src/game/audio_backend_query_28820.asm': (165920,
                                                                              1297,
                                                                              'da92b1d216ec7c6ad78fbcbddbeb5a0b0a15cd053e8a8ead05a399ddd0bb3c7c'),
                                   'src/game/audio_backend_query_2b1d0.asm': (176592,
                                                                              832,
                                                                              'f5ffab3d9686fa04f4608591dbcc76406d8a9cf32c8b459fa9354291f2ad3070'),
                                   'src/game/fx_operation_01.asm': (147064,
                                                                    136,
                                                                    '5e359c631f7d1976d5861d44f60a699ffe8230a6a8c3d40402aaecab74812cab')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29ebd.asm': (139677,
                                                                                 3683,
                                                                                 '864652091b742a761963a01095ad3ff53b8a965dc59da75c2765a6b1c9f2069b'),
                                   'src/game/audio_backend_dispatch_2ad20.asm': (143360,
                                                                                 1198,
                                                                                 '27139d3c3c025f2360cca5c0f82cad3d4791fc8a36bb3233b738cee80f25b5cb'),
                                   'src/game/audio_backend_query_28820.asm': (133888,
                                                                              1297,
                                                                              'b247deb01a58409a0b6a140ad07db5c6b1ef2db3cd6c9966d01c8dcda430baa9'),
                                   'src/game/audio_backend_query_2b1d0.asm': (144560,
                                                                              832,
                                                                              'ae1c1aa695f1daae1e86fb848ea765c497e6f48fc6194d5d8ef49b1bfbdf0c7a'),
                                   'src/game/fx_operation_01.asm': (115064,
                                                                    136,
                                                                    'e74529544428b0b972e25ff8f50b07f78b0aa534690c68f451458ab27772b3f4')}}
FX01_CONTEXT_FIELDS={
'src/game/audio_backend_dispatch_29ebd.asm': [
    {'symbol': 'CODE_29EBD', 'target': 1, 'width': 4, 'delta': 0, 'sites': [234]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [407, 2966]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [483, 866, 1631, 2096, 2235, 2268, 2319]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [502, 539, 843, 885, 1667, 1692, 1779, 1927, 1965, 1986, 2007, 2019, 2029, 2254, 2280]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [786, 1805, 2451]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [800, 1797, 2292, 2446]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [958, 1445, 1454]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [965, 1475]},
    {'symbol': 'STATE_1F68', 'target': 2, 'width': 2, 'delta': None, 'sites': [1024, 1074, 1226, 1341, 1349]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [1057]},
    {'symbol': 'STATE_EEBEC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1149, 1191, 1743, 2954]},
    {'symbol': 'STATE_1F64', 'target': 2, 'width': 2, 'delta': None, 'sites': [1244]},
    {'symbol': 'STATE_EEBF0', 'target': 2, 'width': 4, 'delta': None, 'sites': [1288, 1316, 1709, 1721, 1737, 2948]},
    {'symbol': 'STATE_EC9CC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1460]},
    {'symbol': 'STATE_EC9EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1466]},
    {'symbol': 'STATE_EC80D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1484]},
    {'symbol': 'STATE_EC9AD', 'target': 2, 'width': 4, 'delta': None, 'sites': [1491]},
    {'symbol': 'STATE_ECA0D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1499]},
    {'symbol': 'STATE_1F74', 'target': 2, 'width': 2, 'delta': None, 'sites': [1574, 1602, 2199]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1608, 2081]},
    {'symbol': 'STATE_1F90', 'target': 2, 'width': 2, 'delta': None, 'sites': [1654, 1758, 1846, 2412, 2441]},
    {'symbol': 'STATE_EEC00', 'target': 2, 'width': 4, 'delta': None, 'sites': [1749, 2972]},
    {'symbol': 'STATE_1F78', 'target': 2, 'width': 2, 'delta': None, 'sites': [1790, 2436]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [1812, 1841, 2456]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1820, 1836, 2461]},
    {'symbol': 'STATE_EEBFC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1875, 2039, 2428, 2978]},
    {'symbol': 'STATE_1F70', 'target': 2, 'width': 2, 'delta': None, 'sites': [2075, 2313, 2361]},
    {'symbol': 'STATE_EEBF8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2086, 2960]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [2143]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [2162, 2477]},
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [2168]},
    {'symbol': 'STATE_EEC0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2522, 2594, 2913]},
    {'symbol': 'STATE_EEC10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2585, 2602, 2907]},
    {'symbol': 'STATE_EED14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2626, 2700, 3021, 3467]},
    {'symbol': 'STATE_EED18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2631, 3026]},
    {'symbol': 'STATE_EED10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2647, 3016, 3043, 3574]},
    {'symbol': 'STATE_EED0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2652, 3011, 3048, 3556, 3569]},
    {'symbol': 'STATE_1FC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [2670, 2682]},
    {'symbol': 'STATE_1FCC', 'target': 2, 'width': 2, 'delta': None, 'sites': [2727, 2822, 2849, 3111, 3167, 3198, 3334, 3519, 3547]},
    {'symbol': 'STATE_EED2C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2772, 2869, 3038]},
    {'symbol': 'STATE_EED30', 'target': 2, 'width': 4, 'delta': None, 'sites': [2878]},
    {'symbol': 'STATE_EEC18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2919]},
    {'symbol': 'STATE_EEC14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2925]},
    {'symbol': 'STATE_EEBE8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2936]},
    {'symbol': 'STATE_EEBE4', 'target': 2, 'width': 4, 'delta': None, 'sites': [2942]},
    {'symbol': 'STATE_EEC08', 'target': 2, 'width': 4, 'delta': None, 'sites': [2984]},
    {'symbol': 'STATE_EEC04', 'target': 2, 'width': 4, 'delta': None, 'sites': [2990]},
    {'symbol': 'STATE_EED1C', 'target': 2, 'width': 4, 'delta': None, 'sites': [3002]},
    {'symbol': 'STATE_D8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3231]},
    {'symbol': 'STATE_D94', 'target': 2, 'width': 2, 'delta': None, 'sites': [3237]},
    {'symbol': 'STATE_D9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3245, 3251]},
    {'symbol': 'STATE_1FB8', 'target': 2, 'width': 2, 'delta': None, 'sites': [3303, 3389, 3404]},
    {'symbol': 'STATE_1FBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3443, 3494, 3602, 3620, 3631, 3655, 3661, 3669]},
    {'symbol': 'STATE_1FC0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3456]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 126, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 136, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 183, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 193, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 193, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 193, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 238, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 255, 'sites': [28]},
    {'symbol': 'TABLE_TARGET_8', 'target': 1, 'width': 4, 'delta': 193, 'sites': [32]},
    {'symbol': 'TABLE_TARGET_9', 'target': 1, 'width': 4, 'delta': 296, 'sites': [36]},
],
'src/game/audio_backend_dispatch_2ad20.asm': [
    {'symbol': 'CODE_2AD20', 'target': 1, 'width': 4, 'delta': 0, 'sites': [150]},
    {'symbol': 'STATE_1FCC', 'target': 2, 'width': 2, 'delta': None, 'sites': [479, 1007]},
    {'symbol': 'STATE_DA4', 'target': 2, 'width': 2, 'delta': None, 'sites': [562]},
    {'symbol': 'STATE_DAC', 'target': 2, 'width': 2, 'delta': None, 'sites': [568]},
    {'symbol': 'STATE_DB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [576, 582]},
    {'symbol': 'CODE_2A880', 'target': 1, 'width': 4, 'delta': -1184, 'sites': [626]},
    {'symbol': 'STATE_F348C', 'target': 2, 'width': 4, 'delta': None, 'sites': [635]},
    {'symbol': 'STATE_1FB8', 'target': 2, 'width': 2, 'delta': None, 'sites': [662]},
    {'symbol': 'STATE_EED10', 'target': 2, 'width': 4, 'delta': None, 'sites': [710, 940, 1019]},
    {'symbol': 'STATE_EED0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [715, 934, 1030]},
    {'symbol': 'STATE_EED18', 'target': 2, 'width': 4, 'delta': None, 'sites': [762, 952]},
    {'symbol': 'STATE_EED14', 'target': 2, 'width': 4, 'delta': None, 'sites': [767, 946]},
    {'symbol': 'STATE_EEC10', 'target': 2, 'width': 4, 'delta': None, 'sites': [786, 836]},
    {'symbol': 'STATE_EEC0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [797, 842]},
    {'symbol': 'STATE_EEC18', 'target': 2, 'width': 4, 'delta': None, 'sites': [848]},
    {'symbol': 'STATE_EEC14', 'target': 2, 'width': 4, 'delta': None, 'sites': [854]},
    {'symbol': 'STATE_EEBE8', 'target': 2, 'width': 4, 'delta': None, 'sites': [863]},
    {'symbol': 'STATE_EEBE4', 'target': 2, 'width': 4, 'delta': None, 'sites': [869]},
    {'symbol': 'STATE_EEBF0', 'target': 2, 'width': 4, 'delta': None, 'sites': [875]},
    {'symbol': 'STATE_EEBEC', 'target': 2, 'width': 4, 'delta': None, 'sites': [881]},
    {'symbol': 'STATE_EEBF8', 'target': 2, 'width': 4, 'delta': None, 'sites': [887]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [893]},
    {'symbol': 'STATE_EEC00', 'target': 2, 'width': 4, 'delta': None, 'sites': [899]},
    {'symbol': 'STATE_EEBFC', 'target': 2, 'width': 4, 'delta': None, 'sites': [905]},
    {'symbol': 'STATE_EEC08', 'target': 2, 'width': 4, 'delta': None, 'sites': [911]},
    {'symbol': 'STATE_EEC04', 'target': 2, 'width': 4, 'delta': None, 'sites': [917]},
    {'symbol': 'STATE_EED24', 'target': 2, 'width': 4, 'delta': None, 'sites': [958]},
    {'symbol': 'STATE_EED28', 'target': 2, 'width': 4, 'delta': None, 'sites': [974, 988]},
    {'symbol': 'STATE_EED2C', 'target': 2, 'width': 4, 'delta': None, 'sites': [982]},
    {'symbol': 'STATE_EED1C', 'target': 2, 'width': 4, 'delta': None, 'sites': [1014]},
    {'symbol': 'STATE_1FC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [1061, 1151]},
    {'symbol': 'STATE_1FC4', 'target': 2, 'width': 2, 'delta': None, 'sites': [1074, 1098, 1157, 1171, 1192]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 154, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 166, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 220, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 228, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 228, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 228, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 235, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 257, 'sites': [28]},
    {'symbol': 'TABLE_TARGET_8', 'target': 1, 'width': 4, 'delta': 228, 'sites': [32]},
    {'symbol': 'TABLE_TARGET_9', 'target': 1, 'width': 4, 'delta': 301, 'sites': [36]},
],
'src/game/audio_backend_query_28820.asm': [
    {'symbol': 'CODE_28820', 'target': 1, 'width': 4, 'delta': 0, 'sites': [32, 53]},
    {'symbol': 'STATE_1F3C', 'target': 2, 'width': 2, 'delta': None, 'sites': [37, 216, 429, 663, 1150, 1222, 1290]},
    {'symbol': 'STATE_BB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [58]},
    {'symbol': 'STATE_BC4', 'target': 2, 'width': 2, 'delta': None, 'sites': [64]},
    {'symbol': 'STATE_BEC', 'target': 2, 'width': 2, 'delta': None, 'sites': [70]},
    {'symbol': 'STATE_C14', 'target': 2, 'width': 2, 'delta': None, 'sites': [76]},
    {'symbol': 'STATE_1F34', 'target': 2, 'width': 2, 'delta': None, 'sites': [189, 378, 404, 615, 672, 683, 690, 701, 1036, 1050, 1106, 1172, 1244]},
    {'symbol': 'STATE_1F20', 'target': 2, 'width': 2, 'delta': None, 'sites': [197, 245, 416, 495, 732]},
    {'symbol': 'STATE_1F24', 'target': 2, 'width': 2, 'delta': None, 'sites': [251, 304, 321, 737]},
    {'symbol': 'STATE_EC780', 'target': 2, 'width': 4, 'delta': None, 'sites': [257, 364, 371, 723, 1062]},
    {'symbol': 'STATE_EC78C', 'target': 2, 'width': 4, 'delta': None, 'sites': [265, 645, 718]},
    {'symbol': 'STATE_1F28', 'target': 2, 'width': 2, 'delta': None, 'sites': [273, 287, 1081, 1217]},
    {'symbol': 'STATE_EC77C', 'target': 2, 'width': 4, 'delta': None, 'sites': [281, 746]},
    {'symbol': 'STATE_EC784', 'target': 2, 'width': 4, 'delta': None, 'sites': [346, 763]},
    {'symbol': 'STATE_1F2C', 'target': 2, 'width': 2, 'delta': None, 'sites': [468, 610, 629, 788]},
    {'symbol': 'STATE_EC788', 'target': 2, 'width': 4, 'delta': None, 'sites': [474, 605, 794]},
    {'symbol': 'STATE_1F38', 'target': 2, 'width': 2, 'delta': None, 'sites': [1095, 1142, 1212, 1236, 1280]},
    {'symbol': 'STATE_1F30', 'target': 2, 'width': 2, 'delta': None, 'sites': [1116, 1131, 1199, 1254, 1269]},
    {'symbol': 'CODE_2894C', 'target': 1, 'width': 4, 'delta': 300, 'sites': [1184]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 36, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 36, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 57, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 63, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 69, 'sites': [16]},
],
'src/game/audio_backend_query_2b1d0.asm': [
    {'symbol': 'CODE_2B1D0', 'target': 1, 'width': 4, 'delta': 0, 'sites': [32, 53]},
    {'symbol': 'STATE_1FE4', 'target': 2, 'width': 2, 'delta': None, 'sites': [37, 116, 482, 682, 764, 825]},
    {'symbol': 'STATE_DBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [58]},
    {'symbol': 'STATE_DC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [64]},
    {'symbol': 'STATE_DEC', 'target': 2, 'width': 2, 'delta': None, 'sites': [70]},
    {'symbol': 'STATE_E14', 'target': 2, 'width': 2, 'delta': None, 'sites': [76]},
    {'symbol': 'STATE_1FDC', 'target': 2, 'width': 2, 'delta': None, 'sites': [89, 207, 443, 492, 503, 510, 521, 579, 594, 651, 714, 792]},
    {'symbol': 'STATE_1FD0', 'target': 2, 'width': 2, 'delta': None, 'sites': [97, 147, 305, 341, 357, 572]},
    {'symbol': 'STATE_EF1C0', 'target': 2, 'width': 4, 'delta': None, 'sites': [153, 429, 436, 536, 551, 606]},
    {'symbol': 'STATE_EF1C8', 'target': 2, 'width': 4, 'delta': None, 'sites': [159, 464, 557]},
    {'symbol': 'STATE_EF1C4', 'target': 2, 'width': 4, 'delta': None, 'sites': [167, 363, 371]},
    {'symbol': 'STATE_1FD4', 'target': 2, 'width': 2, 'delta': None, 'sites': [175, 189, 625, 752]},
    {'symbol': 'STATE_EF1BC', 'target': 2, 'width': 4, 'delta': None, 'sites': [183, 566]},
    {'symbol': 'STATE_EF1CC', 'target': 2, 'width': 4, 'delta': None, 'sites': [218, 319, 542]},
    {'symbol': 'STATE_EEFBC', 'target': 2, 'width': 4, 'delta': None, 'sites': [230]},
    {'symbol': 'STATE_EEFB2', 'target': 2, 'width': 4, 'delta': None, 'sites': [247]},
    {'symbol': 'STATE_EEFB4', 'target': 2, 'width': 4, 'delta': None, 'sites': [256]},
    {'symbol': 'STATE_EEFB6', 'target': 2, 'width': 4, 'delta': None, 'sites': [265]},
    {'symbol': 'STATE_EEFB8', 'target': 2, 'width': 4, 'delta': None, 'sites': [274]},
    {'symbol': 'STATE_EEFBA', 'target': 2, 'width': 4, 'delta': None, 'sites': [283, 336]},
    {'symbol': 'STATE_1FE0', 'target': 2, 'width': 2, 'delta': None, 'sites': [640, 674, 758, 784, 815]},
    {'symbol': 'STATE_1FD8', 'target': 2, 'width': 2, 'delta': None, 'sites': [661, 741, 802]},
    {'symbol': 'CODE_2B2FC', 'target': 1, 'width': 4, 'delta': 300, 'sites': [729]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 36, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 36, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 57, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 63, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 69, 'sites': [16]},
],
'src/game/fx_operation_01.asm': [
    {'symbol': 'FX_DEVICE', 'target': 2, 'width': 2, 'delta': None, 'sites': [35]},
    {'symbol': 'FX_OPERATION_01_TABLE', 'target': 1, 'width': 4, 'delta': 0, 'sites': [50]},
    {'symbol': 'FX_ERROR', 'target': 2, 'width': 2, 'delta': None, 'sites': [77, 118]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 54, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 54, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 96, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 116, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 116, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 86, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 54, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 106, 'sites': [28]},
],
}
FX01_INTERIORS={'FUNCTION_2A770': 2227, 'FUNCTION_2B1B0': 1168, 'FUNCTION_28CF0': 1232, 'FUNCTION_2B4DC': 780}
FX01_TARGET_SOURCES={'FUNCTION_2A770': 'src/game/audio_backend_dispatch_29ebd.asm', 'FUNCTION_2B1B0': 'src/game/audio_backend_dispatch_2ad20.asm', 'FUNCTION_28CF0': 'src/game/audio_backend_query_28820.asm', 'FUNCTION_2B4DC': 'src/game/audio_backend_query_2b1d0.asm'}

def require_fx01_editions(row):
    editions=row.get('editions',[])
    keys=[(e.get('version'),e.get('name')) for e in editions]
    if (type(row.get('size')) is not int or row['size']!=136 or len(keys)!=4 or
            len(set(keys))!=4 or set(keys)!=set(FX01_ANCHORS) or
            any(type(e.get('size',row['size'])) is not int or e.get('size',row['size'])!=136 for e in editions)):
        raise ValueError('FX01 requires four unique complete 136-byte editions')


def fx01_context(blob,manifest,version,name,start):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('FX01 requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('FX01 manifest identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at);starts={}
    for source,(at,size,digest) in FX01_ANCHORS[key].items():
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('FX01 requires unique full contexts')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced FX01 context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete FX01 context bytes differ')
        expected={}
        for field in FX01_CONTEXT_FIELDS[source]:
            for site in field['sites']:
                target=int.from_bytes(code[site:site+4],'little');obj=field['target'];width=field['width']
                limit=layout.code_size if obj==1 else layout.data_size
                if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('FX01 context target outside object')
                expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    if starts['src/game/fx_operation_01.asm']!=start:raise ValueError('Displaced FX01 public')
    heap=heap_tail_targets(blob,manifest,version,name)
    device=heap['HEAP_LAST_REGION']+20
    data_start=data_at+layout.code_pages*4096;stored=(layout.data_pages-1)*4096+layout.final_page_size
    if device%4 or not 0<=device<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+device:data_start+device+4]!=bytes.fromhex('ffffffff'):
        raise ValueError('FX device is not the aligned initialized DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+device,4)
    error=device+4
    if not 0<=error<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+error:data_start+error+4]!=bytes(4):
        raise ValueError('FX error is not the initialized adjacent DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+error,4)
    targets={'FX_DEVICE':device,'FX_ERROR':error}
    for define,delta in FX01_INTERIORS.items():
        parent=FX01_TARGET_SOURCES[define]
        targets[define]=starts[parent]+delta
    return targets


def fx01_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import Fx01Fragment,FX01_PUBLIC,FX01_TEMPLATE,FX01_BINDINGS
    entry=REPLACEMENTS['src/game/fx_operation_01.asm']
    if (type(fragment) is not Fx01Fragment or fragment.data!=FX01_TEMPLATE or fragment.bindings!=FX01_BINDINGS or
            fragment.internal_targets!=Fx01Fragment.internal_targets or entry.get('symbol')!=FX01_PUBLIC or entry.get('size')!=136 or
            entry.get('entry_offset')!=32 or entry.get('data_ranges')!=[[0,32]] or entry.get('kind','code')!='code' or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete FX01 fragment or attribution')
    if row['source']!='fx_operation_01' or row['size']!=136 or edition.get('size',136)!=136 or edition.get('fields',row['fields'])!=FX01_CONTEXT_FIELDS['src/game/fx_operation_01.asm']:
        raise ValueError('Wrong complete FX01 relocation layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=fx01_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Wrong FX01 native call')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=FX01_INTERIORS[b.define]))
        else:
            if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong FX01 device target')
            defines[b.define]=target;expected[b.offset]=(2,target,2)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=2))
    for site,delta in fragment.internal_targets:
        expected[site]=(1,start+delta,4)
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/fx_operation_01.asm',target_object=1,target_offset=start+delta,record_width=4,internal=True))
    if 'FX_OPERATION_01_TABLE' in defines and defines['FX_OPERATION_01_TABLE']!=start:raise ValueError('Wrong FX01 table base')
    defines['FX_OPERATION_01_TABLE']=start
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,136,expected)
    return expected,absolute,relative


FX12_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (169573,
                                                                                        1344,
                                                                                        '62716a2b7240c3055c7d531d038c13b4741eabb1742bdb8f8026775fb5fcd8c9'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (171405,
                                                                                        3683,
                                                                                        'ec61539e825a4c24b84aca4d86df1f8d19486d9fc3c9561b5ae4abdcae7bbbbe'),
                                          'src/game/fx_operation_12.asm': (148376,
                                                                           123,
                                                                           'fb733bd3e5d8a0235749ac79ad66dc7aa62e6d58c35689817baea9784dfd94c8')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (137813,
                                                                                        1344,
                                                                                        'f4bde3ea4ae4cdad26615ba9d5fbfd8b32e9ed915ac30f90fce6f155033ce2a9'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (139645,
                                                                                        3683,
                                                                                        '0c7d4febbc7f675eee6a5280e812460d2dc8631ed2a6d708280fb9cf28c325a6'),
                                          'src/game/fx_operation_12.asm': (116664,
                                                                           123,
                                                                           'efd3975b29187c73a613ac2c6c8d6f567d13ef700834af185897c05780754dad')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (169877,
                                                                                 1344,
                                                                                 '786db2aedca1c8a1682a7ad5a1d36210fb866a020ed2dcd0acf9e5aea9acfdef'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (171709,
                                                                                 3683,
                                                                                 '5be43fb97a2cf5ea37a064ffb912f08566dd4090a54a0d192864435ea5ffb2a2'),
                                   'src/game/fx_operation_12.asm': (148744,
                                                                    123,
                                                                    '73aa7ccb8da0acbe394df63205dc80c6f422f2a7a66b6f4c3248ce78c3c61158')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (137845,
                                                                                 1344,
                                                                                 '4ff7c8858a039e46432d07512238ba027043dda50dfc04e92b43a1172fde733c'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (139677,
                                                                                 3683,
                                                                                 '864652091b742a761963a01095ad3ff53b8a965dc59da75c2765a6b1c9f2069b'),
                                   'src/game/fx_operation_12.asm': (116744,
                                                                    123,
                                                                    '0d640ef8abb7dfaf3a3ba83ca092e50cccffacd2c7dbdc84c2aa815933d664ee')}}
FX12_CONTEXT_FIELDS={
'src/game/audio_backend_dispatch_29795.asm': [
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [25]},
    {'symbol': 'STATE_1F8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [32]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [44]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [57, 168, 195, 348, 459, 566, 686, 733]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [72]},
    {'symbol': 'CODE_29795', 'target': 1, 'width': 4, 'delta': 0, 'sites': [85]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [200, 571]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [216, 591, 801]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [221, 596, 722, 772, 796]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [239, 254, 618, 629]},
    {'symbol': 'STATE_1FA8', 'target': 2, 'width': 2, 'delta': None, 'sites': [279, 303]},
    {'symbol': 'STATE_1FA4', 'target': 2, 'width': 2, 'delta': None, 'sites': [289, 309, 321, 326]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [295]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [373, 405, 450, 511, 554, 639, 672, 869, 933, 965, 1005, 1033, 1071, 1219]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [389, 431, 492, 653, 854, 914, 1024]},
    {'symbol': 'STATE_1FAC', 'target': 2, 'width': 2, 'delta': None, 'sites': [830, 837, 848, 859, 896]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [995]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1306]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [1314]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 89, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 100, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 111, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 122, 'sites': [12]},
],
'src/game/audio_backend_dispatch_29ebd.asm': [
    {'symbol': 'CODE_29EBD', 'target': 1, 'width': 4, 'delta': 0, 'sites': [234]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [407, 2966]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [483, 866, 1631, 2096, 2235, 2268, 2319]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [502, 539, 843, 885, 1667, 1692, 1779, 1927, 1965, 1986, 2007, 2019, 2029, 2254, 2280]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [786, 1805, 2451]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [800, 1797, 2292, 2446]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [958, 1445, 1454]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [965, 1475]},
    {'symbol': 'STATE_1F68', 'target': 2, 'width': 2, 'delta': None, 'sites': [1024, 1074, 1226, 1341, 1349]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [1057]},
    {'symbol': 'STATE_EEBEC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1149, 1191, 1743, 2954]},
    {'symbol': 'STATE_1F64', 'target': 2, 'width': 2, 'delta': None, 'sites': [1244]},
    {'symbol': 'STATE_EEBF0', 'target': 2, 'width': 4, 'delta': None, 'sites': [1288, 1316, 1709, 1721, 1737, 2948]},
    {'symbol': 'STATE_EC9CC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1460]},
    {'symbol': 'STATE_EC9EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1466]},
    {'symbol': 'STATE_EC80D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1484]},
    {'symbol': 'STATE_EC9AD', 'target': 2, 'width': 4, 'delta': None, 'sites': [1491]},
    {'symbol': 'STATE_ECA0D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1499]},
    {'symbol': 'STATE_1F74', 'target': 2, 'width': 2, 'delta': None, 'sites': [1574, 1602, 2199]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1608, 2081]},
    {'symbol': 'STATE_1F90', 'target': 2, 'width': 2, 'delta': None, 'sites': [1654, 1758, 1846, 2412, 2441]},
    {'symbol': 'STATE_EEC00', 'target': 2, 'width': 4, 'delta': None, 'sites': [1749, 2972]},
    {'symbol': 'STATE_1F78', 'target': 2, 'width': 2, 'delta': None, 'sites': [1790, 2436]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [1812, 1841, 2456]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1820, 1836, 2461]},
    {'symbol': 'STATE_EEBFC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1875, 2039, 2428, 2978]},
    {'symbol': 'STATE_1F70', 'target': 2, 'width': 2, 'delta': None, 'sites': [2075, 2313, 2361]},
    {'symbol': 'STATE_EEBF8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2086, 2960]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [2143]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [2162, 2477]},
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [2168]},
    {'symbol': 'STATE_EEC0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2522, 2594, 2913]},
    {'symbol': 'STATE_EEC10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2585, 2602, 2907]},
    {'symbol': 'STATE_EED14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2626, 2700, 3021, 3467]},
    {'symbol': 'STATE_EED18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2631, 3026]},
    {'symbol': 'STATE_EED10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2647, 3016, 3043, 3574]},
    {'symbol': 'STATE_EED0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2652, 3011, 3048, 3556, 3569]},
    {'symbol': 'STATE_1FC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [2670, 2682]},
    {'symbol': 'STATE_1FCC', 'target': 2, 'width': 2, 'delta': None, 'sites': [2727, 2822, 2849, 3111, 3167, 3198, 3334, 3519, 3547]},
    {'symbol': 'STATE_EED2C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2772, 2869, 3038]},
    {'symbol': 'STATE_EED30', 'target': 2, 'width': 4, 'delta': None, 'sites': [2878]},
    {'symbol': 'STATE_EEC18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2919]},
    {'symbol': 'STATE_EEC14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2925]},
    {'symbol': 'STATE_EEBE8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2936]},
    {'symbol': 'STATE_EEBE4', 'target': 2, 'width': 4, 'delta': None, 'sites': [2942]},
    {'symbol': 'STATE_EEC08', 'target': 2, 'width': 4, 'delta': None, 'sites': [2984]},
    {'symbol': 'STATE_EEC04', 'target': 2, 'width': 4, 'delta': None, 'sites': [2990]},
    {'symbol': 'STATE_EED1C', 'target': 2, 'width': 4, 'delta': None, 'sites': [3002]},
    {'symbol': 'STATE_D8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3231]},
    {'symbol': 'STATE_D94', 'target': 2, 'width': 2, 'delta': None, 'sites': [3237]},
    {'symbol': 'STATE_D9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3245, 3251]},
    {'symbol': 'STATE_1FB8', 'target': 2, 'width': 2, 'delta': None, 'sites': [3303, 3389, 3404]},
    {'symbol': 'STATE_1FBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3443, 3494, 3602, 3620, 3631, 3655, 3661, 3669]},
    {'symbol': 'STATE_1FC0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3456]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 126, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 136, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 183, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 193, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 193, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 193, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 238, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 255, 'sites': [28]},
    {'symbol': 'TABLE_TARGET_8', 'target': 1, 'width': 4, 'delta': 193, 'sites': [32]},
    {'symbol': 'TABLE_TARGET_9', 'target': 1, 'width': 4, 'delta': 296, 'sites': [36]},
],
'src/game/fx_operation_12.asm': [
    {'symbol': 'FX_DEVICE', 'target': 2, 'width': 2, 'delta': None, 'sites': [35]},
    {'symbol': 'FX_OPERATION_12_TABLE', 'target': 1, 'width': 4, 'delta': 0, 'sites': [48]},
    {'symbol': 'FX_ERROR', 'target': 2, 'width': 2, 'delta': None, 'sites': [73, 101, 110]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 52, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 52, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 118, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 108, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 108, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 80, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 52, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 118, 'sites': [28]},
],
}
FX12_INTERIORS={'FUNCTION_29940': 427, 'FUNCTION_2A9E8': 2859}
FX12_TARGET_SOURCES={'FUNCTION_29940': 'src/game/audio_backend_dispatch_29795.asm', 'FUNCTION_2A9E8': 'src/game/audio_backend_dispatch_29ebd.asm'}

def require_fx12_editions(row):
    editions=row.get('editions',[])
    keys=[(e.get('version'),e.get('name')) for e in editions]
    if (type(row.get('size')) is not int or row['size']!=123 or len(keys)!=4 or
            len(set(keys))!=4 or set(keys)!=set(FX12_ANCHORS) or
            any(type(e.get('size',row['size'])) is not int or e.get('size',row['size'])!=123 for e in editions)):
        raise ValueError('FX12 requires four unique complete 123-byte editions')


def fx12_context(blob,manifest,version,name,start):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('FX12 requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('FX12 manifest identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at);starts={}
    for source,(at,size,digest) in FX12_ANCHORS[key].items():
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('FX12 requires unique full contexts')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced FX12 context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete FX12 context bytes differ')
        expected={}
        for field in FX12_CONTEXT_FIELDS[source]:
            for site in field['sites']:
                target=int.from_bytes(code[site:site+4],'little');obj=field['target'];width=field['width']
                limit=layout.code_size if obj==1 else layout.data_size
                if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('FX12 context target outside object')
                expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    if starts['src/game/fx_operation_12.asm']!=start:raise ValueError('Displaced FX12 public')
    heap=heap_tail_targets(blob,manifest,version,name)
    device=heap['HEAP_LAST_REGION']+20
    data_start=data_at+layout.code_pages*4096;stored=(layout.data_pages-1)*4096+layout.final_page_size
    if device%4 or not 0<=device<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+device:data_start+device+4]!=bytes.fromhex('ffffffff'):
        raise ValueError('FX device is not the aligned initialized DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+device,4)
    error=device+4
    if not 0<=error<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+error:data_start+error+4]!=bytes(4):
        raise ValueError('FX error is not the initialized adjacent DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+error,4)
    targets={'FX_DEVICE':device,'FX_ERROR':error}
    for define,delta in FX12_INTERIORS.items():
        parent=FX12_TARGET_SOURCES[define]
        targets[define]=starts[parent]+delta
    return targets


def fx12_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import Fx12Fragment,FX12_PUBLIC,FX12_TEMPLATE,FX12_BINDINGS
    entry=REPLACEMENTS['src/game/fx_operation_12.asm']
    if (type(fragment) is not Fx12Fragment or fragment.data!=FX12_TEMPLATE or fragment.bindings!=FX12_BINDINGS or
            fragment.internal_targets!=Fx12Fragment.internal_targets or entry.get('symbol')!=FX12_PUBLIC or entry.get('size')!=123 or
            entry.get('entry_offset')!=32 or entry.get('data_ranges')!=[[0,32]] or entry.get('kind','code')!='code' or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete FX12 fragment or attribution')
    if row['source']!='fx_operation_12' or row['size']!=123 or edition.get('size',123)!=123 or edition.get('fields',row['fields'])!=FX12_CONTEXT_FIELDS['src/game/fx_operation_12.asm']:
        raise ValueError('Wrong complete FX12 relocation layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=fx12_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Wrong FX12 native call')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=FX12_INTERIORS[b.define]))
        else:
            if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong FX12 device target')
            defines[b.define]=target;expected[b.offset]=(2,target,2)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=2))
    for site,delta in fragment.internal_targets:
        expected[site]=(1,start+delta,4)
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/fx_operation_12.asm',target_object=1,target_offset=start+delta,record_width=4,internal=True))
    if 'FX_OPERATION_12_TABLE' in defines and defines['FX_OPERATION_12_TABLE']!=start:raise ValueError('Wrong FX12 table base')
    defines['FX_OPERATION_12_TABLE']=start
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,123,expected)
    return expected,absolute,relative


FX10_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (169573,
                                                                                        1344,
                                                                                        '62716a2b7240c3055c7d531d038c13b4741eabb1742bdb8f8026775fb5fcd8c9'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (171405,
                                                                                        3683,
                                                                                        'ec61539e825a4c24b84aca4d86df1f8d19486d9fc3c9561b5ae4abdcae7bbbbe'),
                                          'src/game/audio_backend_query_28820.asm': (165616,
                                                                                     1297,
                                                                                     'a61ca742720570d253b85e6bf09bb4aa874f9ba752ae5e6652c70717a8f0fb6f'),
                                          'src/game/audio_backend_query_2b1d0.asm': (176288,
                                                                                     832,
                                                                                     'd74070f4a474d870d260e31a70b37d7b57dc65010157acc0714f444b2350c066'),
                                          'src/game/fx_operation_10.asm': (148084,
                                                                           84,
                                                                           '90755d5190b814cb2acff4ac709fc4e46589ee0cc054ddfe642a6ea3385cd52c')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (137813,
                                                                                        1344,
                                                                                        'f4bde3ea4ae4cdad26615ba9d5fbfd8b32e9ed915ac30f90fce6f155033ce2a9'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (139645,
                                                                                        3683,
                                                                                        '0c7d4febbc7f675eee6a5280e812460d2dc8631ed2a6d708280fb9cf28c325a6'),
                                          'src/game/audio_backend_query_28820.asm': (133856,
                                                                                     1297,
                                                                                     'c67f57eff4fa2073cd916a4636440396e143f3de0dff4998ce55a2b0fd40e53d'),
                                          'src/game/audio_backend_query_2b1d0.asm': (144528,
                                                                                     832,
                                                                                     'b1239c0719c2d48f25a84cd9a4ee71e66e21bef3881507c26fe80d75da45873e'),
                                          'src/game/fx_operation_10.asm': (116372,
                                                                           84,
                                                                           '4aefd8e8b119e939d33aa25a320bf4008cfac16b9dbb6232704bfee7f1b507d7')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (169877,
                                                                                 1344,
                                                                                 '786db2aedca1c8a1682a7ad5a1d36210fb866a020ed2dcd0acf9e5aea9acfdef'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (171709,
                                                                                 3683,
                                                                                 '5be43fb97a2cf5ea37a064ffb912f08566dd4090a54a0d192864435ea5ffb2a2'),
                                   'src/game/audio_backend_query_28820.asm': (165920,
                                                                              1297,
                                                                              'da92b1d216ec7c6ad78fbcbddbeb5a0b0a15cd053e8a8ead05a399ddd0bb3c7c'),
                                   'src/game/audio_backend_query_2b1d0.asm': (176592,
                                                                              832,
                                                                              'f5ffab3d9686fa04f4608591dbcc76406d8a9cf32c8b459fa9354291f2ad3070'),
                                   'src/game/fx_operation_10.asm': (148452,
                                                                    84,
                                                                    'bd794e76b3a406667d52ff51e2e71ebfe3bfa41e905605a95ffc391f2b9f29ed')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_29795.asm': (137845,
                                                                                 1344,
                                                                                 '4ff7c8858a039e46432d07512238ba027043dda50dfc04e92b43a1172fde733c'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (139677,
                                                                                 3683,
                                                                                 '864652091b742a761963a01095ad3ff53b8a965dc59da75c2765a6b1c9f2069b'),
                                   'src/game/audio_backend_query_28820.asm': (133888,
                                                                              1297,
                                                                              'b247deb01a58409a0b6a140ad07db5c6b1ef2db3cd6c9966d01c8dcda430baa9'),
                                   'src/game/audio_backend_query_2b1d0.asm': (144560,
                                                                              832,
                                                                              'ae1c1aa695f1daae1e86fb848ea765c497e6f48fc6194d5d8ef49b1bfbdf0c7a'),
                                   'src/game/fx_operation_10.asm': (116452,
                                                                    84,
                                                                    'c27c75cc64ebe7870fd5f585183133602456d539ea50fbc2af07728aaa61367f')}}
FX10_CONTEXT_FIELDS={
'src/game/audio_backend_dispatch_29795.asm': [
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [25]},
    {'symbol': 'STATE_1F8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [32]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [44]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [57, 168, 195, 348, 459, 566, 686, 733]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [72]},
    {'symbol': 'CODE_29795', 'target': 1, 'width': 4, 'delta': 0, 'sites': [85]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [200, 571]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [216, 591, 801]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [221, 596, 722, 772, 796]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [239, 254, 618, 629]},
    {'symbol': 'STATE_1FA8', 'target': 2, 'width': 2, 'delta': None, 'sites': [279, 303]},
    {'symbol': 'STATE_1FA4', 'target': 2, 'width': 2, 'delta': None, 'sites': [289, 309, 321, 326]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [295]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [373, 405, 450, 511, 554, 639, 672, 869, 933, 965, 1005, 1033, 1071, 1219]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [389, 431, 492, 653, 854, 914, 1024]},
    {'symbol': 'STATE_1FAC', 'target': 2, 'width': 2, 'delta': None, 'sites': [830, 837, 848, 859, 896]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [995]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1306]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [1314]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 89, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 100, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 111, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 122, 'sites': [12]},
],
'src/game/audio_backend_dispatch_29ebd.asm': [
    {'symbol': 'CODE_29EBD', 'target': 1, 'width': 4, 'delta': 0, 'sites': [234]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [407, 2966]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [483, 866, 1631, 2096, 2235, 2268, 2319]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [502, 539, 843, 885, 1667, 1692, 1779, 1927, 1965, 1986, 2007, 2019, 2029, 2254, 2280]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [786, 1805, 2451]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [800, 1797, 2292, 2446]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [958, 1445, 1454]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [965, 1475]},
    {'symbol': 'STATE_1F68', 'target': 2, 'width': 2, 'delta': None, 'sites': [1024, 1074, 1226, 1341, 1349]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [1057]},
    {'symbol': 'STATE_EEBEC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1149, 1191, 1743, 2954]},
    {'symbol': 'STATE_1F64', 'target': 2, 'width': 2, 'delta': None, 'sites': [1244]},
    {'symbol': 'STATE_EEBF0', 'target': 2, 'width': 4, 'delta': None, 'sites': [1288, 1316, 1709, 1721, 1737, 2948]},
    {'symbol': 'STATE_EC9CC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1460]},
    {'symbol': 'STATE_EC9EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1466]},
    {'symbol': 'STATE_EC80D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1484]},
    {'symbol': 'STATE_EC9AD', 'target': 2, 'width': 4, 'delta': None, 'sites': [1491]},
    {'symbol': 'STATE_ECA0D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1499]},
    {'symbol': 'STATE_1F74', 'target': 2, 'width': 2, 'delta': None, 'sites': [1574, 1602, 2199]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1608, 2081]},
    {'symbol': 'STATE_1F90', 'target': 2, 'width': 2, 'delta': None, 'sites': [1654, 1758, 1846, 2412, 2441]},
    {'symbol': 'STATE_EEC00', 'target': 2, 'width': 4, 'delta': None, 'sites': [1749, 2972]},
    {'symbol': 'STATE_1F78', 'target': 2, 'width': 2, 'delta': None, 'sites': [1790, 2436]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [1812, 1841, 2456]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1820, 1836, 2461]},
    {'symbol': 'STATE_EEBFC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1875, 2039, 2428, 2978]},
    {'symbol': 'STATE_1F70', 'target': 2, 'width': 2, 'delta': None, 'sites': [2075, 2313, 2361]},
    {'symbol': 'STATE_EEBF8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2086, 2960]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [2143]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [2162, 2477]},
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [2168]},
    {'symbol': 'STATE_EEC0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2522, 2594, 2913]},
    {'symbol': 'STATE_EEC10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2585, 2602, 2907]},
    {'symbol': 'STATE_EED14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2626, 2700, 3021, 3467]},
    {'symbol': 'STATE_EED18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2631, 3026]},
    {'symbol': 'STATE_EED10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2647, 3016, 3043, 3574]},
    {'symbol': 'STATE_EED0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2652, 3011, 3048, 3556, 3569]},
    {'symbol': 'STATE_1FC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [2670, 2682]},
    {'symbol': 'STATE_1FCC', 'target': 2, 'width': 2, 'delta': None, 'sites': [2727, 2822, 2849, 3111, 3167, 3198, 3334, 3519, 3547]},
    {'symbol': 'STATE_EED2C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2772, 2869, 3038]},
    {'symbol': 'STATE_EED30', 'target': 2, 'width': 4, 'delta': None, 'sites': [2878]},
    {'symbol': 'STATE_EEC18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2919]},
    {'symbol': 'STATE_EEC14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2925]},
    {'symbol': 'STATE_EEBE8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2936]},
    {'symbol': 'STATE_EEBE4', 'target': 2, 'width': 4, 'delta': None, 'sites': [2942]},
    {'symbol': 'STATE_EEC08', 'target': 2, 'width': 4, 'delta': None, 'sites': [2984]},
    {'symbol': 'STATE_EEC04', 'target': 2, 'width': 4, 'delta': None, 'sites': [2990]},
    {'symbol': 'STATE_EED1C', 'target': 2, 'width': 4, 'delta': None, 'sites': [3002]},
    {'symbol': 'STATE_D8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3231]},
    {'symbol': 'STATE_D94', 'target': 2, 'width': 2, 'delta': None, 'sites': [3237]},
    {'symbol': 'STATE_D9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3245, 3251]},
    {'symbol': 'STATE_1FB8', 'target': 2, 'width': 2, 'delta': None, 'sites': [3303, 3389, 3404]},
    {'symbol': 'STATE_1FBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3443, 3494, 3602, 3620, 3631, 3655, 3661, 3669]},
    {'symbol': 'STATE_1FC0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3456]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 126, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 136, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 183, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 193, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 193, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 193, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 238, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 255, 'sites': [28]},
    {'symbol': 'TABLE_TARGET_8', 'target': 1, 'width': 4, 'delta': 193, 'sites': [32]},
    {'symbol': 'TABLE_TARGET_9', 'target': 1, 'width': 4, 'delta': 296, 'sites': [36]},
],
'src/game/audio_backend_query_28820.asm': [
    {'symbol': 'CODE_28820', 'target': 1, 'width': 4, 'delta': 0, 'sites': [32, 53]},
    {'symbol': 'STATE_1F3C', 'target': 2, 'width': 2, 'delta': None, 'sites': [37, 216, 429, 663, 1150, 1222, 1290]},
    {'symbol': 'STATE_BB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [58]},
    {'symbol': 'STATE_BC4', 'target': 2, 'width': 2, 'delta': None, 'sites': [64]},
    {'symbol': 'STATE_BEC', 'target': 2, 'width': 2, 'delta': None, 'sites': [70]},
    {'symbol': 'STATE_C14', 'target': 2, 'width': 2, 'delta': None, 'sites': [76]},
    {'symbol': 'STATE_1F34', 'target': 2, 'width': 2, 'delta': None, 'sites': [189, 378, 404, 615, 672, 683, 690, 701, 1036, 1050, 1106, 1172, 1244]},
    {'symbol': 'STATE_1F20', 'target': 2, 'width': 2, 'delta': None, 'sites': [197, 245, 416, 495, 732]},
    {'symbol': 'STATE_1F24', 'target': 2, 'width': 2, 'delta': None, 'sites': [251, 304, 321, 737]},
    {'symbol': 'STATE_EC780', 'target': 2, 'width': 4, 'delta': None, 'sites': [257, 364, 371, 723, 1062]},
    {'symbol': 'STATE_EC78C', 'target': 2, 'width': 4, 'delta': None, 'sites': [265, 645, 718]},
    {'symbol': 'STATE_1F28', 'target': 2, 'width': 2, 'delta': None, 'sites': [273, 287, 1081, 1217]},
    {'symbol': 'STATE_EC77C', 'target': 2, 'width': 4, 'delta': None, 'sites': [281, 746]},
    {'symbol': 'STATE_EC784', 'target': 2, 'width': 4, 'delta': None, 'sites': [346, 763]},
    {'symbol': 'STATE_1F2C', 'target': 2, 'width': 2, 'delta': None, 'sites': [468, 610, 629, 788]},
    {'symbol': 'STATE_EC788', 'target': 2, 'width': 4, 'delta': None, 'sites': [474, 605, 794]},
    {'symbol': 'STATE_1F38', 'target': 2, 'width': 2, 'delta': None, 'sites': [1095, 1142, 1212, 1236, 1280]},
    {'symbol': 'STATE_1F30', 'target': 2, 'width': 2, 'delta': None, 'sites': [1116, 1131, 1199, 1254, 1269]},
    {'symbol': 'CODE_2894C', 'target': 1, 'width': 4, 'delta': 300, 'sites': [1184]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 36, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 36, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 57, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 63, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 69, 'sites': [16]},
],
'src/game/audio_backend_query_2b1d0.asm': [
    {'symbol': 'CODE_2B1D0', 'target': 1, 'width': 4, 'delta': 0, 'sites': [32, 53]},
    {'symbol': 'STATE_1FE4', 'target': 2, 'width': 2, 'delta': None, 'sites': [37, 116, 482, 682, 764, 825]},
    {'symbol': 'STATE_DBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [58]},
    {'symbol': 'STATE_DC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [64]},
    {'symbol': 'STATE_DEC', 'target': 2, 'width': 2, 'delta': None, 'sites': [70]},
    {'symbol': 'STATE_E14', 'target': 2, 'width': 2, 'delta': None, 'sites': [76]},
    {'symbol': 'STATE_1FDC', 'target': 2, 'width': 2, 'delta': None, 'sites': [89, 207, 443, 492, 503, 510, 521, 579, 594, 651, 714, 792]},
    {'symbol': 'STATE_1FD0', 'target': 2, 'width': 2, 'delta': None, 'sites': [97, 147, 305, 341, 357, 572]},
    {'symbol': 'STATE_EF1C0', 'target': 2, 'width': 4, 'delta': None, 'sites': [153, 429, 436, 536, 551, 606]},
    {'symbol': 'STATE_EF1C8', 'target': 2, 'width': 4, 'delta': None, 'sites': [159, 464, 557]},
    {'symbol': 'STATE_EF1C4', 'target': 2, 'width': 4, 'delta': None, 'sites': [167, 363, 371]},
    {'symbol': 'STATE_1FD4', 'target': 2, 'width': 2, 'delta': None, 'sites': [175, 189, 625, 752]},
    {'symbol': 'STATE_EF1BC', 'target': 2, 'width': 4, 'delta': None, 'sites': [183, 566]},
    {'symbol': 'STATE_EF1CC', 'target': 2, 'width': 4, 'delta': None, 'sites': [218, 319, 542]},
    {'symbol': 'STATE_EEFBC', 'target': 2, 'width': 4, 'delta': None, 'sites': [230]},
    {'symbol': 'STATE_EEFB2', 'target': 2, 'width': 4, 'delta': None, 'sites': [247]},
    {'symbol': 'STATE_EEFB4', 'target': 2, 'width': 4, 'delta': None, 'sites': [256]},
    {'symbol': 'STATE_EEFB6', 'target': 2, 'width': 4, 'delta': None, 'sites': [265]},
    {'symbol': 'STATE_EEFB8', 'target': 2, 'width': 4, 'delta': None, 'sites': [274]},
    {'symbol': 'STATE_EEFBA', 'target': 2, 'width': 4, 'delta': None, 'sites': [283, 336]},
    {'symbol': 'STATE_1FE0', 'target': 2, 'width': 2, 'delta': None, 'sites': [640, 674, 758, 784, 815]},
    {'symbol': 'STATE_1FD8', 'target': 2, 'width': 2, 'delta': None, 'sites': [661, 741, 802]},
    {'symbol': 'CODE_2B2FC', 'target': 1, 'width': 4, 'delta': 300, 'sites': [729]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 36, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 36, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 57, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 63, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 69, 'sites': [16]},
],
'src/game/fx_operation_10.asm': [
    {'symbol': 'FX_DEVICE', 'target': 2, 'width': 2, 'delta': None, 'sites': [35]},
    {'symbol': 'FX_OPERATION_10_TABLE', 'target': 1, 'width': 4, 'delta': 0, 'sites': [48]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 52, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 52, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 66, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 80, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 80, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 59, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 52, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 73, 'sites': [28]},
],
}
FX10_INTERIORS={'FUNCTION_29917': 386, 'FUNCTION_2A974': 2743, 'FUNCTION_28C34': 1044, 'FUNCTION_2B41C': 588}
FX10_TARGET_SOURCES={'FUNCTION_29917': 'src/game/audio_backend_dispatch_29795.asm', 'FUNCTION_2A974': 'src/game/audio_backend_dispatch_29ebd.asm', 'FUNCTION_28C34': 'src/game/audio_backend_query_28820.asm', 'FUNCTION_2B41C': 'src/game/audio_backend_query_2b1d0.asm'}

def require_fx10_editions(row):
    editions=row.get('editions',[])
    keys=[(e.get('version'),e.get('name')) for e in editions]
    if (type(row.get('size')) is not int or row['size']!=84 or len(keys)!=4 or
            len(set(keys))!=4 or set(keys)!=set(FX10_ANCHORS) or
            any(type(e.get('size',row['size'])) is not int or e.get('size',row['size'])!=84 for e in editions)):
        raise ValueError('FX10 requires four unique complete 84-byte editions')


def fx10_context(blob,manifest,version,name,start):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('FX10 requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('FX10 manifest identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at);starts={}
    for source,(at,size,digest) in FX10_ANCHORS[key].items():
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('FX10 requires unique full contexts')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced FX10 context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete FX10 context bytes differ')
        expected={}
        for field in FX10_CONTEXT_FIELDS[source]:
            for site in field['sites']:
                target=int.from_bytes(code[site:site+4],'little');obj=field['target'];width=field['width']
                limit=layout.code_size if obj==1 else layout.data_size
                if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('FX10 context target outside object')
                expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    if starts['src/game/fx_operation_10.asm']!=start:raise ValueError('Displaced FX10 public')
    heap=heap_tail_targets(blob,manifest,version,name)
    device=heap['HEAP_LAST_REGION']+20
    data_start=data_at+layout.code_pages*4096;stored=(layout.data_pages-1)*4096+layout.final_page_size
    if device%4 or not 0<=device<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+device:data_start+device+4]!=bytes.fromhex('ffffffff'):
        raise ValueError('FX device is not the aligned initialized DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+device,4)
    targets={'FX_DEVICE':device}
    for define,delta in FX10_INTERIORS.items():
        parent=FX10_TARGET_SOURCES[define]
        targets[define]=starts[parent]+delta
    return targets


def fx10_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import Fx10Fragment,FX10_PUBLIC,FX10_TEMPLATE,FX10_BINDINGS
    entry=REPLACEMENTS['src/game/fx_operation_10.asm']
    if (type(fragment) is not Fx10Fragment or fragment.data!=FX10_TEMPLATE or fragment.bindings!=FX10_BINDINGS or
            fragment.internal_targets!=Fx10Fragment.internal_targets or entry.get('symbol')!=FX10_PUBLIC or entry.get('size')!=84 or
            entry.get('entry_offset')!=32 or entry.get('data_ranges')!=[[0,32]] or entry.get('kind','code')!='code' or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete FX10 fragment or attribution')
    if row['source']!='fx_operation_10' or row['size']!=84 or edition.get('size',84)!=84 or edition.get('fields',row['fields'])!=FX10_CONTEXT_FIELDS['src/game/fx_operation_10.asm']:
        raise ValueError('Wrong complete FX10 relocation layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=fx10_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Wrong FX10 native call')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=FX10_INTERIORS[b.define]))
        else:
            if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong FX10 device target')
            defines[b.define]=target;expected[b.offset]=(2,target,2)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=2))
    for site,delta in fragment.internal_targets:
        expected[site]=(1,start+delta,4)
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/fx_operation_10.asm',target_object=1,target_offset=start+delta,record_width=4,internal=True))
    if 'FX_OPERATION_10_TABLE' in defines and defines['FX_OPERATION_10_TABLE']!=start:raise ValueError('Wrong FX10 table base')
    defines['FX_OPERATION_10_TABLE']=start
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,84,expected)
    return expected,absolute,relative


FX03_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/audio_backend_26954.asm': (157732,
                                                                               4608,
                                                                               '2ead5cc23d4d3ea3555efb39e1482171d5c7c4cb1a11cb2b44396fddd4a06038'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (171405,
                                                                                        3683,
                                                                                        'ec61539e825a4c24b84aca4d86df1f8d19486d9fc3c9561b5ae4abdcae7bbbbe'),
                                          'src/game/audio_backend_query_28820.asm': (165616,
                                                                                     1297,
                                                                                     'a61ca742720570d253b85e6bf09bb4aa874f9ba752ae5e6652c70717a8f0fb6f'),
                                          'src/game/fx_operation_03.asm': (146948,
                                                                           100,
                                                                           'e2427201c609e827c0318d9b85da371efe0361280c81d55dc277ed84c036bf6a')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/audio_backend_26954.asm': (125972,
                                                                               4608,
                                                                               'd56abd08f6bc97e579b2d9bb760ee3dfd6b4d347b99fb43d038e3f2f96b0093a'),
                                          'src/game/audio_backend_dispatch_29ebd.asm': (139645,
                                                                                        3683,
                                                                                        '0c7d4febbc7f675eee6a5280e812460d2dc8631ed2a6d708280fb9cf28c325a6'),
                                          'src/game/audio_backend_query_28820.asm': (133856,
                                                                                     1297,
                                                                                     'c67f57eff4fa2073cd916a4636440396e143f3de0dff4998ce55a2b0fd40e53d'),
                                          'src/game/fx_operation_03.asm': (115236,
                                                                           100,
                                                                           '1217e75b05e27a3c4be6a298e28533f44b76d9bd7e755d357648c8345bd2d777')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/audio_backend_26954.asm': (158036,
                                                                        4608,
                                                                        '087d464081b7c97785edba33a5c2e9171190cd11493850bd229016ff8f4ac99e'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (171709,
                                                                                 3683,
                                                                                 '5be43fb97a2cf5ea37a064ffb912f08566dd4090a54a0d192864435ea5ffb2a2'),
                                   'src/game/audio_backend_query_28820.asm': (165920,
                                                                              1297,
                                                                              'da92b1d216ec7c6ad78fbcbddbeb5a0b0a15cd053e8a8ead05a399ddd0bb3c7c'),
                                   'src/game/fx_operation_03.asm': (147316,
                                                                    100,
                                                                    'a911d941569481801e5ad99e5b397820fb67b7bce6a2f5511dc7253d6bd6663a')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/audio_backend_26954.asm': (126004,
                                                                        4608,
                                                                        'd7c0be604ee9f8f13406840826e0bdf41ea80960e5852f9321dda7b157ed7e7c'),
                                   'src/game/audio_backend_dispatch_29ebd.asm': (139677,
                                                                                 3683,
                                                                                 '864652091b742a761963a01095ad3ff53b8a965dc59da75c2765a6b1c9f2069b'),
                                   'src/game/audio_backend_query_28820.asm': (133888,
                                                                              1297,
                                                                              'b247deb01a58409a0b6a140ad07db5c6b1ef2db3cd6c9966d01c8dcda430baa9'),
                                   'src/game/fx_operation_03.asm': (115316,
                                                                    100,
                                                                    '0fcecbebaffa0300aa480e0ac4d5e4d07fd282e140c8a0027aad8b2d0ab9dbe2')}}
FX03_CONTEXT_FIELDS={
'src/game/audio_backend_26954.asm': [
    {'symbol': 'STATE_1EA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3, 43, 1011, 1758, 3735, 3814, 3998, 4311, 4548]},
    {'symbol': 'AUDIO_IRQ_MASKS', 'target': 1, 'width': 4, 'delta': -356, 'sites': [24, 50, 1018, 1775]},
    {'symbol': 'STATE_EC738', 'target': 2, 'width': 4, 'delta': None, 'sites': [89, 214, 597, 1419, 1806, 4212]},
    {'symbol': 'STATE_1E98', 'target': 2, 'width': 2, 'delta': None, 'sites': [101, 113, 129, 163, 303, 326, 372, 517, 945, 957, 3796]},
    {'symbol': 'STATE_EC74E', 'target': 2, 'width': 4, 'delta': None, 'sites': [145, 3742, 4005, 4372, 4555]},
    {'symbol': 'STATE_EC74A', 'target': 2, 'width': 4, 'delta': None, 'sites': [150, 3748, 4011, 4358, 4561]},
    {'symbol': 'STATE_1EB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [174, 225, 1811]},
    {'symbol': 'STATE_EC73C', 'target': 2, 'width': 4, 'delta': None, 'sites': [180, 194, 208, 1175, 1279]},
    {'symbol': 'STATE_EC744', 'target': 2, 'width': 4, 'delta': None, 'sites': [188, 1191]},
    {'symbol': 'STATE_EC740', 'target': 2, 'width': 4, 'delta': None, 'sites': [203, 1083, 1169, 1714, 3776, 4039, 4168, 4460, 4587]},
    {'symbol': 'STATE_EC72C', 'target': 2, 'width': 4, 'delta': None, 'sites': [236, 245, 1768, 3961, 4162, 4593]},
    {'symbol': 'STATE_1EE0', 'target': 2, 'width': 2, 'delta': None, 'sites': [276, 352, 424, 550, 1127, 1155, 1224, 1260, 2077, 2244, 2413, 2580, 3284, 3394, 3619, 3692, 3881, 4258, 4296, 4338, 4395]},
    {'symbol': 'STATE_1E9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [572, 862, 3805, 3860]},
    {'symbol': 'AUDIO_BACKEND_CAPABILITIES', 'target': 1, 'width': 4, 'delta': -308, 'sites': [586]},
    {'symbol': 'STATE_1EBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [613, 629, 651, 664, 716, 929, 1437]},
    {'symbol': 'STATE_1EC0', 'target': 2, 'width': 2, 'delta': None, 'sites': [723, 730, 762, 772, 777, 790, 811, 845, 990, 1430]},
    {'symbol': 'STATE_1EC1', 'target': 2, 'width': 2, 'delta': None, 'sites': [805]},
    {'symbol': 'AUDIO_FORMAT_CAPABILITIES', 'target': 1, 'width': 4, 'delta': -300, 'sites': [878, 905, 3900, 3928]},
    {'symbol': 'BYTES_PER_AUDIO_FRAME', 'target': 1, 'width': 4, 'delta': -324, 'sites': [918]},
    {'symbol': 'STATE_1EB8', 'target': 2, 'width': 2, 'delta': None, 'sites': [924, 1101, 1234, 1285, 1300, 1521, 1579]},
    {'symbol': 'STATE_1EC4', 'target': 2, 'width': 2, 'delta': None, 'sites': [1037, 1363, 1465, 1488, 1549, 1573, 1675, 4419]},
    {'symbol': 'STATE_EC734', 'target': 2, 'width': 4, 'delta': None, 'sites': [1077, 1205, 1369, 1494, 1639, 1661, 1709, 3768, 4031, 4151, 4454, 4581]},
    {'symbol': 'STATE_1EA8', 'target': 2, 'width': 2, 'delta': None, 'sites': [1109, 1242, 3832, 4235]},
    {'symbol': 'STATE_1EA4', 'target': 2, 'width': 2, 'delta': None, 'sites': [1116, 1249, 3823, 4273]},
    {'symbol': 'STATE_EC730', 'target': 2, 'width': 4, 'delta': None, 'sites': [1181]},
    {'symbol': 'STATE_1EC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [1869, 1879, 1895, 1905, 1951, 1963, 2002, 2014, 2026, 2040, 2152, 2164, 2178, 2196, 2208, 2220, 2287, 2299, 2338, 2350, 2362, 2376, 2488, 2500, 2514, 2532, 2544, 2556, 2600, 2628, 2659, 2740, 2752, 2771, 2783, 2795, 2812, 2870, 2889, 2907, 2919, 2937, 2992, 3004, 3023, 3035, 3047, 3064, 3122, 3141, 3159, 3171, 3189]},
    {'symbol': 'STATE_1ECC', 'target': 2, 'width': 2, 'delta': None, 'sites': [1923, 2110, 2259, 2446, 2634, 2653, 2668, 2715, 2844, 2967, 3096, 4077, 4474]},
    {'symbol': 'CODE_26824', 'target': 1, 'width': 4, 'delta': -304, 'sites': [2684]},
    {'symbol': 'STATE_1ED8', 'target': 2, 'width': 2, 'delta': None, 'sites': [2763, 2800, 2881, 2900, 4111, 4128, 4504, 4517]},
    {'symbol': 'STATE_1EDC', 'target': 2, 'width': 2, 'delta': None, 'sites': [2823, 2930, 4143, 4533]},
    {'symbol': 'STATE_1ED0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3015, 3052, 3133, 3152]},
    {'symbol': 'STATE_1ED4', 'target': 2, 'width': 2, 'delta': None, 'sites': [3075, 3182]},
    {'symbol': 'STATE_AD0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3257]},
    {'symbol': 'STATE_14A0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3371, 3551]},
    {'symbol': 'STATE_AD8', 'target': 2, 'width': 2, 'delta': None, 'sites': [3467, 3592]},
    {'symbol': 'STATE_ADC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3490, 3507, 3528, 3571]},
    {'symbol': 'STATE_1EB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3712, 3787, 3975, 4050, 4390, 4599]},
    {'symbol': 'AUDIO_IRQ_VECTORS', 'target': 1, 'width': 4, 'delta': -388, 'sites': [3755, 4018, 4318, 4568]},
    {'symbol': 'STATE_1EAC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3841]},
    {'symbol': 'CODE_2699C', 'target': 1, 'width': 4, 'delta': 72, 'sites': [4365]},
],
'src/game/audio_backend_dispatch_29ebd.asm': [
    {'symbol': 'CODE_29EBD', 'target': 1, 'width': 4, 'delta': 0, 'sites': [234]},
    {'symbol': 'STATE_EEBF4', 'target': 2, 'width': 4, 'delta': None, 'sites': [407, 2966]},
    {'symbol': 'STATE_1F6C', 'target': 2, 'width': 2, 'delta': None, 'sites': [483, 866, 1631, 2096, 2235, 2268, 2319]},
    {'symbol': 'STATE_1FB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [502, 539, 843, 885, 1667, 1692, 1779, 1927, 1965, 1986, 2007, 2019, 2029, 2254, 2280]},
    {'symbol': 'STATE_1F98', 'target': 2, 'width': 2, 'delta': None, 'sites': [786, 1805, 2451]},
    {'symbol': 'STATE_1F94', 'target': 2, 'width': 2, 'delta': None, 'sites': [800, 1797, 2292, 2446]},
    {'symbol': 'STATE_EC7EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [958, 1445, 1454]},
    {'symbol': 'STATE_EC7ED', 'target': 2, 'width': 4, 'delta': None, 'sites': [965, 1475]},
    {'symbol': 'STATE_1F68', 'target': 2, 'width': 2, 'delta': None, 'sites': [1024, 1074, 1226, 1341, 1349]},
    {'symbol': 'STATE_1F88', 'target': 2, 'width': 2, 'delta': None, 'sites': [1057]},
    {'symbol': 'STATE_EEBEC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1149, 1191, 1743, 2954]},
    {'symbol': 'STATE_1F64', 'target': 2, 'width': 2, 'delta': None, 'sites': [1244]},
    {'symbol': 'STATE_EEBF0', 'target': 2, 'width': 4, 'delta': None, 'sites': [1288, 1316, 1709, 1721, 1737, 2948]},
    {'symbol': 'STATE_EC9CC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1460]},
    {'symbol': 'STATE_EC9EC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1466]},
    {'symbol': 'STATE_EC80D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1484]},
    {'symbol': 'STATE_EC9AD', 'target': 2, 'width': 4, 'delta': None, 'sites': [1491]},
    {'symbol': 'STATE_ECA0D', 'target': 2, 'width': 4, 'delta': None, 'sites': [1499]},
    {'symbol': 'STATE_1F74', 'target': 2, 'width': 2, 'delta': None, 'sites': [1574, 1602, 2199]},
    {'symbol': 'STATE_1FB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1608, 2081]},
    {'symbol': 'STATE_1F90', 'target': 2, 'width': 2, 'delta': None, 'sites': [1654, 1758, 1846, 2412, 2441]},
    {'symbol': 'STATE_EEC00', 'target': 2, 'width': 4, 'delta': None, 'sites': [1749, 2972]},
    {'symbol': 'STATE_1F78', 'target': 2, 'width': 2, 'delta': None, 'sites': [1790, 2436]},
    {'symbol': 'STATE_1F9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [1812, 1841, 2456]},
    {'symbol': 'STATE_1FA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1820, 1836, 2461]},
    {'symbol': 'STATE_EEBFC', 'target': 2, 'width': 4, 'delta': None, 'sites': [1875, 2039, 2428, 2978]},
    {'symbol': 'STATE_1F70', 'target': 2, 'width': 2, 'delta': None, 'sites': [2075, 2313, 2361]},
    {'symbol': 'STATE_EEBF8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2086, 2960]},
    {'symbol': 'STATE_1F84', 'target': 2, 'width': 2, 'delta': None, 'sites': [2143]},
    {'symbol': 'STATE_EC7AC', 'target': 2, 'width': 4, 'delta': None, 'sites': [2162, 2477]},
    {'symbol': 'STATE_1F7C', 'target': 2, 'width': 2, 'delta': None, 'sites': [2168]},
    {'symbol': 'STATE_EEC0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2522, 2594, 2913]},
    {'symbol': 'STATE_EEC10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2585, 2602, 2907]},
    {'symbol': 'STATE_EED14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2626, 2700, 3021, 3467]},
    {'symbol': 'STATE_EED18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2631, 3026]},
    {'symbol': 'STATE_EED10', 'target': 2, 'width': 4, 'delta': None, 'sites': [2647, 3016, 3043, 3574]},
    {'symbol': 'STATE_EED0C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2652, 3011, 3048, 3556, 3569]},
    {'symbol': 'STATE_1FC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [2670, 2682]},
    {'symbol': 'STATE_1FCC', 'target': 2, 'width': 2, 'delta': None, 'sites': [2727, 2822, 2849, 3111, 3167, 3198, 3334, 3519, 3547]},
    {'symbol': 'STATE_EED2C', 'target': 2, 'width': 4, 'delta': None, 'sites': [2772, 2869, 3038]},
    {'symbol': 'STATE_EED30', 'target': 2, 'width': 4, 'delta': None, 'sites': [2878]},
    {'symbol': 'STATE_EEC18', 'target': 2, 'width': 4, 'delta': None, 'sites': [2919]},
    {'symbol': 'STATE_EEC14', 'target': 2, 'width': 4, 'delta': None, 'sites': [2925]},
    {'symbol': 'STATE_EEBE8', 'target': 2, 'width': 4, 'delta': None, 'sites': [2936]},
    {'symbol': 'STATE_EEBE4', 'target': 2, 'width': 4, 'delta': None, 'sites': [2942]},
    {'symbol': 'STATE_EEC08', 'target': 2, 'width': 4, 'delta': None, 'sites': [2984]},
    {'symbol': 'STATE_EEC04', 'target': 2, 'width': 4, 'delta': None, 'sites': [2990]},
    {'symbol': 'STATE_EED1C', 'target': 2, 'width': 4, 'delta': None, 'sites': [3002]},
    {'symbol': 'STATE_D8C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3231]},
    {'symbol': 'STATE_D94', 'target': 2, 'width': 2, 'delta': None, 'sites': [3237]},
    {'symbol': 'STATE_D9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [3245, 3251]},
    {'symbol': 'STATE_1FB8', 'target': 2, 'width': 2, 'delta': None, 'sites': [3303, 3389, 3404]},
    {'symbol': 'STATE_1FBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3443, 3494, 3602, 3620, 3631, 3655, 3661, 3669]},
    {'symbol': 'STATE_1FC0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3456]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 126, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 136, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 183, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 193, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 193, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 193, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 238, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 255, 'sites': [28]},
    {'symbol': 'TABLE_TARGET_8', 'target': 1, 'width': 4, 'delta': 193, 'sites': [32]},
    {'symbol': 'TABLE_TARGET_9', 'target': 1, 'width': 4, 'delta': 296, 'sites': [36]},
],
'src/game/audio_backend_query_28820.asm': [
    {'symbol': 'CODE_28820', 'target': 1, 'width': 4, 'delta': 0, 'sites': [32, 53]},
    {'symbol': 'STATE_1F3C', 'target': 2, 'width': 2, 'delta': None, 'sites': [37, 216, 429, 663, 1150, 1222, 1290]},
    {'symbol': 'STATE_BB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [58]},
    {'symbol': 'STATE_BC4', 'target': 2, 'width': 2, 'delta': None, 'sites': [64]},
    {'symbol': 'STATE_BEC', 'target': 2, 'width': 2, 'delta': None, 'sites': [70]},
    {'symbol': 'STATE_C14', 'target': 2, 'width': 2, 'delta': None, 'sites': [76]},
    {'symbol': 'STATE_1F34', 'target': 2, 'width': 2, 'delta': None, 'sites': [189, 378, 404, 615, 672, 683, 690, 701, 1036, 1050, 1106, 1172, 1244]},
    {'symbol': 'STATE_1F20', 'target': 2, 'width': 2, 'delta': None, 'sites': [197, 245, 416, 495, 732]},
    {'symbol': 'STATE_1F24', 'target': 2, 'width': 2, 'delta': None, 'sites': [251, 304, 321, 737]},
    {'symbol': 'STATE_EC780', 'target': 2, 'width': 4, 'delta': None, 'sites': [257, 364, 371, 723, 1062]},
    {'symbol': 'STATE_EC78C', 'target': 2, 'width': 4, 'delta': None, 'sites': [265, 645, 718]},
    {'symbol': 'STATE_1F28', 'target': 2, 'width': 2, 'delta': None, 'sites': [273, 287, 1081, 1217]},
    {'symbol': 'STATE_EC77C', 'target': 2, 'width': 4, 'delta': None, 'sites': [281, 746]},
    {'symbol': 'STATE_EC784', 'target': 2, 'width': 4, 'delta': None, 'sites': [346, 763]},
    {'symbol': 'STATE_1F2C', 'target': 2, 'width': 2, 'delta': None, 'sites': [468, 610, 629, 788]},
    {'symbol': 'STATE_EC788', 'target': 2, 'width': 4, 'delta': None, 'sites': [474, 605, 794]},
    {'symbol': 'STATE_1F38', 'target': 2, 'width': 2, 'delta': None, 'sites': [1095, 1142, 1212, 1236, 1280]},
    {'symbol': 'STATE_1F30', 'target': 2, 'width': 2, 'delta': None, 'sites': [1116, 1131, 1199, 1254, 1269]},
    {'symbol': 'CODE_2894C', 'target': 1, 'width': 4, 'delta': 300, 'sites': [1184]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 36, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 36, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 57, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 63, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 69, 'sites': [16]},
],
'src/game/fx_operation_03.asm': [
    {'symbol': 'FX_DEVICE', 'target': 2, 'width': 2, 'delta': None, 'sites': [36]},
    {'symbol': 'FX_OPERATION_03_TABLE', 'target': 1, 'width': 4, 'delta': 0, 'sites': [49]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 53, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 71, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 80, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 96, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 96, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 89, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 71, 'sites': [24]},
    {'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4, 'delta': 96, 'sites': [28]},
],
}
FX03_INTERIORS={'FUNCTION_27374': 2592, 'FUNCTION_27178': 2084, 'FUNCTION_2A4C8': 1547, 'FUNCTION_28A68': 584, 'FUNCTION_2ABD0': 3347}
FX03_TARGET_SOURCES={'FUNCTION_27374': 'src/game/audio_backend_26954.asm', 'FUNCTION_27178': 'src/game/audio_backend_26954.asm', 'FUNCTION_2A4C8': 'src/game/audio_backend_dispatch_29ebd.asm', 'FUNCTION_28A68': 'src/game/audio_backend_query_28820.asm', 'FUNCTION_2ABD0': 'src/game/audio_backend_dispatch_29ebd.asm'}

def fx03_context(blob,manifest,version,name,start):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('FX03 requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('FX03 manifest identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at);starts={}
    for source,(at,size,digest) in FX03_ANCHORS[key].items():
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('FX03 requires unique full contexts')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced FX03 context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete FX03 context bytes differ')
        expected={}
        for field in FX03_CONTEXT_FIELDS[source]:
            for site in field['sites']:
                target=int.from_bytes(code[site:site+4],'little');obj=field['target'];width=field['width']
                limit=layout.code_size if obj==1 else layout.data_size
                if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('FX03 context target outside object')
                expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    if starts['src/game/fx_operation_03.asm']!=start:raise ValueError('Displaced FX03 public')
    heap=heap_tail_targets(blob,manifest,version,name)
    device=heap['HEAP_LAST_REGION']+20
    data_start=data_at+layout.code_pages*4096;stored=(layout.data_pages-1)*4096+layout.final_page_size
    if device%4 or not 0<=device<=min(stored,layout.data_size,0x10000)-4 or blob[data_start+device:data_start+device+4]!=bytes.fromhex('ffffffff'):
        raise ValueError('FX device is not the aligned initialized DATA slot')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+device,4)
    targets={'FX_DEVICE':device}
    for define,delta in FX03_INTERIORS.items():
        parent=FX03_TARGET_SOURCES[define]
        targets[define]=starts[parent]+delta
    return targets

def fx03_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import Fx03Fragment,FX03_PUBLIC,FX03_TEMPLATE,FX03_BINDINGS
    entry=REPLACEMENTS['src/game/fx_operation_03.asm']
    if (type(fragment) is not Fx03Fragment or fragment.data!=FX03_TEMPLATE or fragment.bindings!=FX03_BINDINGS or
            fragment.internal_targets!=Fx03Fragment.internal_targets or entry.get('symbol')!=FX03_PUBLIC or entry.get('size')!=100 or
            entry.get('entry_offset')!=32 or entry.get('data_ranges')!=[[0,32]] or entry.get('kind','code')!='code' or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete FX03 fragment or attribution')
    if row['source']!='fx_operation_03' or row['size']!=100 or edition.get('size',100)!=100 or edition.get('fields',row['fields'])!=FX03_CONTEXT_FIELDS['src/game/fx_operation_03.asm']:
        raise ValueError('Wrong complete FX03 relocation layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=fx03_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Wrong FX03 native call')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=FX03_INTERIORS[b.define]))
        else:
            if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong FX03 device target')
            defines[b.define]=target;expected[b.offset]=(2,target,2)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=2))
    for site,delta in fragment.internal_targets:
        expected[site]=(1,start+delta,4)
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/fx_operation_03.asm',target_object=1,target_offset=start+delta,record_width=4,internal=True))
    if 'FX_OPERATION_03_TABLE' in defines and defines['FX_OPERATION_03_TABLE']!=start:raise ValueError('Wrong FX03 table base')
    defines['FX_OPERATION_03_TABLE']=start
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,100,expected)
    return expected,absolute,relative


MUSIC_REGISTER_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/music_operation_31f4c.asm': (204300,
                                                                                 336,
                                                                                 '7141467089d20cf1ec6abd8764d6a4191e8de86c3984154fe976d50771773c7a'),
                                          'src/game/music_operation_3208c.asm': (204636,
                                                                                 28,
                                                                                 '224f92562e890ad2e046370d033c187a0bdf7582e8d1fd1e6b00bdb18c8e1899'),
                                          'src/game/runtime_platform_37184.asm': (225364,
                                                                                  196,
                                                                                  '96356766a00dac6390f9417cf598f48a69bc881182cad28c6e7de97525da1bb6')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/music_operation_31f4c.asm': (172540,
                                                                                 336,
                                                                                 'ed65a68ed7764a077790b425655b6b91c8b2def03aa6af8be3b8efbdbd16e70c'),
                                          'src/game/music_operation_3208c.asm': (172876,
                                                                                 28,
                                                                                 'a82d77ca19b78b382c973c29f7eeb4ceea8fffbdc8c9b78c51403389c568f79a'),
                                          'src/game/runtime_platform_37184.asm': (193604,
                                                                                  196,
                                                                                  '93454188359e19e11bd6d47b033c2d5655207dffcc7b593f40f3a0decc7942e8')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/music_operation_31f4c.asm': (204604,
                                                                          336,
                                                                          'e006a61ac87bbd6920b6cb740af001046e15308ec89b54028d08d952c69ff711'),
                                   'src/game/music_operation_3208c.asm': (204940,
                                                                          28,
                                                                          '534e8b0f7411b00560b59ff29ddb451d615eabdee0dafadd397160ec066b215d'),
                                   'src/game/runtime_platform_37184.asm': (225668,
                                                                           196,
                                                                           '6b4105eebc02f173f81e91822b1b231b27c58953ef0ca438024b74ccf071d6e6')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/music_operation_31f4c.asm': (172572,
                                                                          336,
                                                                          '3a0654664293d2a1ac8f21542cacc4454c0ed47ef72acb0133a9c86bb46082b3'),
                                   'src/game/music_operation_3208c.asm': (172908,
                                                                          28,
                                                                          'b3fe3d5e4e1d919b860d7c8f0522a5d7f5fb8563562208ac6c2668896736e203'),
                                   'src/game/runtime_platform_37184.asm': (193636,
                                                                           196,
                                                                           '8fee799cd912652b3b54f21815b783dbd03186527690dcc9560ace00e9ad5251')}}
MUSIC_REGISTER_CONTEXT_FIELDS={
'src/game/runtime_platform_37184.asm': [
    {'symbol': 'STATE_32E6', 'target': 2, 'width': 2, 'delta': None, 'sites': [56, 96]},
    {'symbol': 'STATE_32EA', 'target': 2, 'width': 2, 'delta': None, 'sites': [71, 117]},
    {'symbol': 'STATE_F5DBC', 'target': 2, 'width': 4, 'delta': None, 'sites': [82, 111]},
    {'symbol': 'STATE_F5FAC', 'target': 2, 'width': 4, 'delta': None, 'sites': [128, 145, 163]},
    {'symbol': 'STATE_32D8', 'target': 2, 'width': 2, 'delta': None, 'sites': [139]},
    {'symbol': 'STATE_32DA', 'target': 2, 'width': 2, 'delta': None, 'sites': [169]},
],
'src/game/music_operation_31f4c.asm': [
    {'symbol': 'MUSIC_CHANNELS', 'target': 2, 'width': 4, 'delta': None, 'sites': [25]},
    {'symbol': 'STATE_F5B47', 'target': 2, 'width': 4, 'delta': None, 'sites': [71]},
    {'symbol': 'CODE_31F3C', 'target': 1, 'width': 4, 'delta': 0, 'sites': [123]},
    {'symbol': 'STATE_32E4', 'target': 2, 'width': 2, 'delta': None, 'sites': [211]},
    {'symbol': 'STATE_32E6', 'target': 2, 'width': 2, 'delta': None, 'sites': [229]},
    {'symbol': 'STATE_32E8', 'target': 2, 'width': 2, 'delta': None, 'sites': [250]},
    {'symbol': 'STATE_F5DA0', 'target': 2, 'width': 4, 'delta': None, 'sites': [309]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 154, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 127, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 139, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 143, 'sites': [12]},
],
'src/game/music_operation_3208c.asm': [
    {'symbol': 'CODE_31F4C', 'target': 1, 'width': 4, 'delta': -320, 'sites': [10]},
],
}
MUSIC_REGISTER_INTERIORS={'FUNCTION_37184': 0, 'CODE_31F4C': 16}
MUSIC_REGISTER_TARGET_SOURCES={'FUNCTION_37184': 'src/game/runtime_platform_37184.asm', 'CODE_31F4C': 'src/game/music_operation_31f4c.asm'}

def music_register_context(blob,manifest,version,name,start):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('Music installer requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Music installer manifest identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at);starts={}
    for source,(at,size,digest) in MUSIC_REGISTER_ANCHORS[key].items():
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('Music installer requires unique full contexts')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced music installer context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete music installer context bytes differ')
        expected={}
        for field in MUSIC_REGISTER_CONTEXT_FIELDS[source]:
            for site in field['sites']:
                target=int.from_bytes(code[site:site+4],'little');obj=field['target'];width=field['width']
                limit=layout.code_size if obj==1 else layout.data_size
                if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('Music installer context target outside object')
                expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    if starts['src/game/music_operation_3208c.asm']!=start:raise ValueError('Displaced music installer public')
    targets={}
    for define,delta in MUSIC_REGISTER_INTERIORS.items():
        parent=MUSIC_REGISTER_TARGET_SOURCES[define]
        targets[define]=starts[parent]+delta
    return targets

def music_register_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import MUSIC_REGISTER_PUBLIC,MUSIC_REGISTER_TEMPLATE,MUSIC_REGISTER_BINDINGS
    entry=REPLACEMENTS['src/game/music_operation_3208c.asm']
    if (type(fragment) is not Mixed32Fragment or fragment.data!=MUSIC_REGISTER_TEMPLATE or fragment.bindings!=MUSIC_REGISTER_BINDINGS or
            entry.get('symbol')!=MUSIC_REGISTER_PUBLIC or entry.get('entry_offset',0)!=0 or entry.get('data_ranges',[])!=[] or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete music callback installer fragment')
    if row['source']!='music_operation_3208c' or row['size']!=28 or edition.get('size',28)!=28 or edition.get('fields',row['fields'])!=MUSIC_REGISTER_CONTEXT_FIELDS['src/game/music_operation_3208c.asm']:
        raise ValueError('Wrong music callback installer layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=music_register_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Wrong music installer native call')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=MUSIC_REGISTER_INTERIORS[b.define]))
        else:
            obj,width=1,4
            if (target!=start-320 or (b.define in defines and defines[b.define]!=target) or
                    (b.define in edition.get('values',{}) and edition['values'][b.define]!=target)):
                raise ValueError('Wrong start-relative music callback target')
            defines[b.define]=target;expected[b.offset]=(obj,target,width)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=obj,target_offset=target,record_width=width))
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,28,expected)
    return expected,absolute,relative

MUSIC_CONFIG1_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/audio_backend_26954.asm': (157732,
                                                                               4608,
                                                                               '2ead5cc23d4d3ea3555efb39e1482171d5c7c4cb1a11cb2b44396fddd4a06038'),
                                          'src/game/audio_backend_dispatch_2b608.asm': (177368,
                                                                                        2365,
                                                                                        '0622dc554a0b2d79515365bdb4739ce3a74f6724463cae18b3779a96d3e0b8dc'),
                                          'src/game/audio_library_2da30.asm': (186624,
                                                                               426,
                                                                               'ab973321ced4052c7f2c5a4aaa48a33dee3992a13c9d50c790908474aa1dee81'),
                                          'src/game/configure_music_callbacks_1.asm': (149248,
                                                                                       160,
                                                                                       '8b3f69932e3dc08b3fdfca71bcd230d4d396904f0b39f04a6abf5a12883b8a64')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/audio_backend_26954.asm': (125972,
                                                                               4608,
                                                                               'd56abd08f6bc97e579b2d9bb760ee3dfd6b4d347b99fb43d038e3f2f96b0093a'),
                                          'src/game/audio_backend_dispatch_2b608.asm': (145608,
                                                                                        2365,
                                                                                        '0c5bca74a876829ff2fdd2e68ca4c76d4633d65ba9fcf2c4a17f492228466c64'),
                                          'src/game/audio_library_2da30.asm': (154864,
                                                                               426,
                                                                               '66d77fba8853b71bb0eff699b3cf6721d0b7fed1838bc101555ed4a659ebdd44'),
                                          'src/game/configure_music_callbacks_1.asm': (117536,
                                                                                       160,
                                                                                       'd0996fdd0bfb9ac60009cf87bf75daad7b2d34bb53401383a6719c9f6599725e')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/audio_backend_26954.asm': (158036,
                                                                        4608,
                                                                        '087d464081b7c97785edba33a5c2e9171190cd11493850bd229016ff8f4ac99e'),
                                   'src/game/audio_backend_dispatch_2b608.asm': (177672,
                                                                                 2365,
                                                                                 'a3bec8599ab72cf00357ec49f8df45ed9bb5210dc3e6a9a23f9b39e47bb8513f'),
                                   'src/game/audio_library_2da30.asm': (186928,
                                                                        426,
                                                                        'aa8205e89b6a1de4015a2f675fb92a913a31a9a020ffb15629f21a685cf2e8b1'),
                                   'src/game/configure_music_callbacks_1.asm': (149616,
                                                                                160,
                                                                                'e8fbfef5fa21844974c6570938ffb6d63d39fcdadaa59e57007436321f549f9a')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/audio_backend_26954.asm': (126004,
                                                                        4608,
                                                                        'd7c0be604ee9f8f13406840826e0bdf41ea80960e5852f9321dda7b157ed7e7c'),
                                   'src/game/audio_backend_dispatch_2b608.asm': (145640,
                                                                                 2365,
                                                                                 '8bd2dc0b059aaad5f3983277cf3d1dbd8ef0a457cb3a7a74d94dd3b92de468b9'),
                                   'src/game/audio_library_2da30.asm': (154896,
                                                                        426,
                                                                        '33ef1c0c83d4670044f62df37b6cd0ef776a8f391adf25ba23a25e5b9635054b'),
                                   'src/game/configure_music_callbacks_1.asm': (117616,
                                                                                160,
                                                                                'aae7812ad12911a452a594de2bc15ec413aad547d017450db54823a502edd42c')}}
MUSIC_CONFIG1_CONTEXT_FIELDS={
'src/game/audio_library_2da30.asm': [
    {'symbol': 'STATE_2728', 'target': 2, 'width': 2, 'delta': None, 'sites': [11, 63, 131, 213, 383]},
    {'symbol': 'STATE_F74', 'target': 2, 'width': 2, 'delta': None, 'sites': [188]},
    {'symbol': 'STATE_272C', 'target': 2, 'width': 2, 'delta': None, 'sites': [207, 389]},
],
'src/game/audio_backend_26954.asm': [
    {'symbol': 'STATE_1EA0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3, 43, 1011, 1758, 3735, 3814, 3998, 4311, 4548]},
    {'symbol': 'AUDIO_IRQ_MASKS', 'target': 1, 'width': 4, 'delta': -356, 'sites': [24, 50, 1018, 1775]},
    {'symbol': 'STATE_EC738', 'target': 2, 'width': 4, 'delta': None, 'sites': [89, 214, 597, 1419, 1806, 4212]},
    {'symbol': 'STATE_1E98', 'target': 2, 'width': 2, 'delta': None, 'sites': [101, 113, 129, 163, 303, 326, 372, 517, 945, 957, 3796]},
    {'symbol': 'STATE_EC74E', 'target': 2, 'width': 4, 'delta': None, 'sites': [145, 3742, 4005, 4372, 4555]},
    {'symbol': 'STATE_EC74A', 'target': 2, 'width': 4, 'delta': None, 'sites': [150, 3748, 4011, 4358, 4561]},
    {'symbol': 'STATE_1EB4', 'target': 2, 'width': 2, 'delta': None, 'sites': [174, 225, 1811]},
    {'symbol': 'STATE_EC73C', 'target': 2, 'width': 4, 'delta': None, 'sites': [180, 194, 208, 1175, 1279]},
    {'symbol': 'STATE_EC744', 'target': 2, 'width': 4, 'delta': None, 'sites': [188, 1191]},
    {'symbol': 'STATE_EC740', 'target': 2, 'width': 4, 'delta': None, 'sites': [203, 1083, 1169, 1714, 3776, 4039, 4168, 4460, 4587]},
    {'symbol': 'STATE_EC72C', 'target': 2, 'width': 4, 'delta': None, 'sites': [236, 245, 1768, 3961, 4162, 4593]},
    {'symbol': 'STATE_1EE0', 'target': 2, 'width': 2, 'delta': None, 'sites': [276, 352, 424, 550, 1127, 1155, 1224, 1260, 2077, 2244, 2413, 2580, 3284, 3394, 3619, 3692, 3881, 4258, 4296, 4338, 4395]},
    {'symbol': 'STATE_1E9C', 'target': 2, 'width': 2, 'delta': None, 'sites': [572, 862, 3805, 3860]},
    {'symbol': 'AUDIO_BACKEND_CAPABILITIES', 'target': 1, 'width': 4, 'delta': -308, 'sites': [586]},
    {'symbol': 'STATE_1EBC', 'target': 2, 'width': 2, 'delta': None, 'sites': [613, 629, 651, 664, 716, 929, 1437]},
    {'symbol': 'STATE_1EC0', 'target': 2, 'width': 2, 'delta': None, 'sites': [723, 730, 762, 772, 777, 790, 811, 845, 990, 1430]},
    {'symbol': 'STATE_1EC1', 'target': 2, 'width': 2, 'delta': None, 'sites': [805]},
    {'symbol': 'AUDIO_FORMAT_CAPABILITIES', 'target': 1, 'width': 4, 'delta': -300, 'sites': [878, 905, 3900, 3928]},
    {'symbol': 'BYTES_PER_AUDIO_FRAME', 'target': 1, 'width': 4, 'delta': -324, 'sites': [918]},
    {'symbol': 'STATE_1EB8', 'target': 2, 'width': 2, 'delta': None, 'sites': [924, 1101, 1234, 1285, 1300, 1521, 1579]},
    {'symbol': 'STATE_1EC4', 'target': 2, 'width': 2, 'delta': None, 'sites': [1037, 1363, 1465, 1488, 1549, 1573, 1675, 4419]},
    {'symbol': 'STATE_EC734', 'target': 2, 'width': 4, 'delta': None, 'sites': [1077, 1205, 1369, 1494, 1639, 1661, 1709, 3768, 4031, 4151, 4454, 4581]},
    {'symbol': 'STATE_1EA8', 'target': 2, 'width': 2, 'delta': None, 'sites': [1109, 1242, 3832, 4235]},
    {'symbol': 'STATE_1EA4', 'target': 2, 'width': 2, 'delta': None, 'sites': [1116, 1249, 3823, 4273]},
    {'symbol': 'STATE_EC730', 'target': 2, 'width': 4, 'delta': None, 'sites': [1181]},
    {'symbol': 'STATE_1EC8', 'target': 2, 'width': 2, 'delta': None, 'sites': [1869, 1879, 1895, 1905, 1951, 1963, 2002, 2014, 2026, 2040, 2152, 2164, 2178, 2196, 2208, 2220, 2287, 2299, 2338, 2350, 2362, 2376, 2488, 2500, 2514, 2532, 2544, 2556, 2600, 2628, 2659, 2740, 2752, 2771, 2783, 2795, 2812, 2870, 2889, 2907, 2919, 2937, 2992, 3004, 3023, 3035, 3047, 3064, 3122, 3141, 3159, 3171, 3189]},
    {'symbol': 'STATE_1ECC', 'target': 2, 'width': 2, 'delta': None, 'sites': [1923, 2110, 2259, 2446, 2634, 2653, 2668, 2715, 2844, 2967, 3096, 4077, 4474]},
    {'symbol': 'CODE_26824', 'target': 1, 'width': 4, 'delta': -304, 'sites': [2684]},
    {'symbol': 'STATE_1ED8', 'target': 2, 'width': 2, 'delta': None, 'sites': [2763, 2800, 2881, 2900, 4111, 4128, 4504, 4517]},
    {'symbol': 'STATE_1EDC', 'target': 2, 'width': 2, 'delta': None, 'sites': [2823, 2930, 4143, 4533]},
    {'symbol': 'STATE_1ED0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3015, 3052, 3133, 3152]},
    {'symbol': 'STATE_1ED4', 'target': 2, 'width': 2, 'delta': None, 'sites': [3075, 3182]},
    {'symbol': 'STATE_AD0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3257]},
    {'symbol': 'STATE_14A0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3371, 3551]},
    {'symbol': 'STATE_AD8', 'target': 2, 'width': 2, 'delta': None, 'sites': [3467, 3592]},
    {'symbol': 'STATE_ADC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3490, 3507, 3528, 3571]},
    {'symbol': 'STATE_1EB0', 'target': 2, 'width': 2, 'delta': None, 'sites': [3712, 3787, 3975, 4050, 4390, 4599]},
    {'symbol': 'AUDIO_IRQ_VECTORS', 'target': 1, 'width': 4, 'delta': -388, 'sites': [3755, 4018, 4318, 4568]},
    {'symbol': 'STATE_1EAC', 'target': 2, 'width': 2, 'delta': None, 'sites': [3841]},
    {'symbol': 'CODE_2699C', 'target': 1, 'width': 4, 'delta': 72, 'sites': [4365]},
],
'src/game/audio_backend_dispatch_2b608.asm': [
    {'symbol': 'STATE_1FEC', 'target': 2, 'width': 2, 'delta': None, 'sites': [42, 775, 1315, 1338, 1353, 1393, 2065]},
    {'symbol': 'STATE_EF1D0', 'target': 2, 'width': 4, 'delta': None, 'sites': [55, 710, 783, 1431, 1691, 1854, 1907, 2088, 2304]},
    {'symbol': 'STATE_EF218', 'target': 2, 'width': 4, 'delta': None, 'sites': [147, 156, 698, 720, 735, 1913, 1923, 1938, 2310, 2328]},
    {'symbol': 'STATE_EF21C', 'target': 2, 'width': 4, 'delta': None, 'sites': [203, 1658, 1993]},
    {'symbol': 'CODE_2B608', 'target': 1, 'width': 4, 'delta': 0, 'sites': [293]},
    {'symbol': 'STATE_2000', 'target': 2, 'width': 2, 'delta': None, 'sites': [317, 368, 425, 528, 565, 607, 659, 814, 840, 879, 913, 984, 1019, 1037, 1055, 1073, 1094, 1165, 1201, 1256, 1361, 1409, 1482, 1885, 1971, 2225, 2253]},
    {'symbol': 'STATE_1FF4', 'target': 2, 'width': 2, 'delta': None, 'sites': [765, 1297, 1488]},
    {'symbol': 'STATE_EF1D8', 'target': 2, 'width': 4, 'delta': None, 'sites': [874, 951, 1133, 1228]},
    {'symbol': 'STATE_1FFC', 'target': 2, 'width': 2, 'delta': None, 'sites': [892, 1209, 1288, 1899]},
    {'symbol': 'STATE_EF1D4', 'target': 2, 'width': 4, 'delta': None, 'sites': [1116, 1437, 1696, 1849]},
    {'symbol': 'STATE_1FF0', 'target': 2, 'width': 2, 'delta': None, 'sites': [1306, 1327, 1372, 1399, 1468, 2059]},
    {'symbol': 'STATE_1FF8', 'target': 2, 'width': 2, 'delta': None, 'sites': [1380, 2048]},
    {'symbol': 'STATE_1FE8', 'target': 2, 'width': 2, 'delta': None, 'sites': [1425, 1448, 1740, 1788, 1806]},
    {'symbol': 'CODE_2B624', 'target': 1, 'width': 4, 'delta': 28, 'sites': [2033]},
    {'symbol': 'MIDI_PAYLOAD_LENGTHS', 'target': 1, 'width': 4, 'delta': -248, 'sites': [2193]},
    {'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4, 'delta': 297, 'sites': [0]},
    {'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4, 'delta': 353, 'sites': [4]},
    {'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4, 'delta': 410, 'sites': [8]},
    {'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4, 'delta': 467, 'sites': [12]},
    {'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4, 'delta': 559, 'sites': [16]},
    {'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4, 'delta': 601, 'sites': [20]},
    {'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4, 'delta': 643, 'sites': [24]},
],
'src/game/configure_music_callbacks_1.asm': [
    {'symbol': 'MUSIC_ERROR', 'target': 2, 'width': 2, 'delta': None, 'sites': [28, 150]},
    {'symbol': 'CODE_2DB28', 'target': 1, 'width': 4, 'delta': None, 'sites': [36]},
    {'symbol': 'CODE_2DB40', 'target': 1, 'width': 4, 'delta': None, 'sites': [43]},
    {'symbol': 'CODE_2DB54', 'target': 1, 'width': 4, 'delta': None, 'sites': [50]},
    {'symbol': 'CODE_2DB68', 'target': 1, 'width': 4, 'delta': None, 'sites': [57]},
    {'symbol': 'CODE_2DB7C', 'target': 1, 'width': 4, 'delta': None, 'sites': [64]},
    {'symbol': 'CODE_2DB88', 'target': 1, 'width': 4, 'delta': None, 'sites': [71]},
    {'symbol': 'CODE_2DB94', 'target': 1, 'width': 4, 'delta': None, 'sites': [78]},
    {'symbol': 'CODE_272C8', 'target': 1, 'width': 4, 'delta': None, 'sites': [116]},
    {'symbol': 'CODE_27224', 'target': 1, 'width': 4, 'delta': None, 'sites': [123]},
],
}
MUSIC_CONFIG1_INTERIORS={'FUNCTION_2DAE8': 184, 'FUNCTION_27374': 2592, 'FUNCTION_274DC': 2952, 'FUNCTION_2BB58': 1360, 'CODE_2DB28': 248, 'CODE_2DB40': 272, 'CODE_2DB54': 292, 'CODE_2DB68': 312, 'CODE_2DB7C': 332, 'CODE_2DB88': 344, 'CODE_2DB94': 356, 'CODE_272C8': 2420, 'CODE_27224': 2256}
MUSIC_CONFIG1_TARGET_SOURCES={'FUNCTION_2DAE8': 'src/game/audio_library_2da30.asm', 'FUNCTION_27374': 'src/game/audio_backend_26954.asm', 'FUNCTION_274DC': 'src/game/audio_backend_26954.asm', 'FUNCTION_2BB58': 'src/game/audio_backend_dispatch_2b608.asm', 'CODE_2DB28': 'src/game/audio_library_2da30.asm', 'CODE_2DB40': 'src/game/audio_library_2da30.asm', 'CODE_2DB54': 'src/game/audio_library_2da30.asm', 'CODE_2DB68': 'src/game/audio_library_2da30.asm', 'CODE_2DB7C': 'src/game/audio_library_2da30.asm', 'CODE_2DB88': 'src/game/audio_library_2da30.asm', 'CODE_2DB94': 'src/game/audio_library_2da30.asm', 'CODE_272C8': 'src/game/audio_backend_26954.asm', 'CODE_27224': 'src/game/audio_backend_26954.asm'}

def music_config1_context(blob,manifest,version,name,start):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('Music installer requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Music installer manifest identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at);starts={}
    for source,(at,size,digest) in MUSIC_CONFIG1_ANCHORS[key].items():
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('Music installer requires unique full contexts')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced music installer context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete music installer context bytes differ')
        expected={}
        for field in MUSIC_CONFIG1_CONTEXT_FIELDS[source]:
            for site in field['sites']:
                target=int.from_bytes(code[site:site+4],'little');obj=field['target'];width=field['width']
                limit=layout.code_size if obj==1 else layout.data_size
                if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('Music installer context target outside object')
                expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    if starts['src/game/configure_music_callbacks_1.asm']!=start:raise ValueError('Displaced music installer public')
    targets={'MUSIC_ERROR':fade_state_targets(blob,version,name,return_error=True)}
    for define,delta in MUSIC_CONFIG1_INTERIORS.items():
        parent=MUSIC_CONFIG1_TARGET_SOURCES[define]
        targets[define]=starts[parent]+delta
    return targets

def music_config1_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import MUSIC_CONFIG1_PUBLIC,MUSIC_CONFIG1_TEMPLATE,MUSIC_CONFIG1_BINDINGS
    entry=REPLACEMENTS['src/game/configure_music_callbacks_1.asm']
    if (type(fragment) is not Mixed32Fragment or fragment.data!=MUSIC_CONFIG1_TEMPLATE or fragment.bindings!=MUSIC_CONFIG1_BINDINGS or
            entry.get('symbol')!=MUSIC_CONFIG1_PUBLIC or entry.get('entry_offset',0)!=0 or entry.get('data_ranges',[])!=[] or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete music callback installer fragment')
    if row['source']!='configure_music_callbacks_1' or row['size']!=160 or edition.get('size',160)!=160 or edition.get('fields',row['fields'])!=MUSIC_CONFIG1_CONTEXT_FIELDS['src/game/configure_music_callbacks_1.asm']:
        raise ValueError('Wrong music callback installer layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=music_config1_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Wrong music installer native call')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=MUSIC_CONFIG1_INTERIORS[b.define]))
        else:
            obj,width=(2,2) if b.define=='MUSIC_ERROR' else (1,4)
            if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong music installer absolute target')
            defines[b.define]=target;expected[b.offset]=(obj,target,width)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=obj,target_offset=target,record_width=width))
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,160,expected)
    return expected,absolute,relative

MUSIC_CONFIG2_ANCHORS={('patched-1994-11-04', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_2b608.asm': (177368,
                                                                                        2365,
                                                                                        '0622dc554a0b2d79515365bdb4739ce3a74f6724463cae18b3779a96d3e0b8dc'),
                                          'src/game/audio_backend_query_2d180.asm': (184400,
                                                                                     2213,
                                                                                     '5babb8a64643655ffa7e495a143cef5b4a79c0f5668fa9ee7cb412424ed5d541'),
                                          'src/game/configure_music_callbacks_2.asm': (149408,
                                                                                       128,
                                                                                       'c0101c7539caa732f4e4bb65aedd6a79b7a7038340bbb48303e8ea8c4161cdfa')},
 ('patched-1994-11-04', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_2b608.asm': (145608,
                                                                                        2365,
                                                                                        '0c5bca74a876829ff2fdd2e68ca4c76d4633d65ba9fcf2c4a17f492228466c64'),
                                          'src/game/audio_backend_query_2d180.asm': (152640,
                                                                                     2213,
                                                                                     '5b61509e785333cf79f715abc842bee67b47bb7ba3787a5cf780f854ed396cd7'),
                                          'src/game/configure_music_callbacks_2.asm': (117696,
                                                                                       128,
                                                                                       '6b3328e7b46f9923926ad84f28e5cf4c973f34d9a50903b10da913ac916fd2a5')},
 ('retail-1.00', 'LAART000.DAT'): {'src/game/audio_backend_dispatch_2b608.asm': (177672,
                                                                                 2365,
                                                                                 'a3bec8599ab72cf00357ec49f8df45ed9bb5210dc3e6a9a23f9b39e47bb8513f'),
                                   'src/game/audio_backend_query_2d180.asm': (184704,
                                                                              2213,
                                                                              '62e27c5bcd4a305cddc06b0178e004960dbafbbba1b041b351ff5f92ca494c63'),
                                   'src/game/configure_music_callbacks_2.asm': (149776,
                                                                                128,
                                                                                '4bd2fe87685df753a8908c68e3032f6b5ac0138b082298a63688b849649eb776')},
 ('retail-1.00', 'LTART000.DAT'): {'src/game/audio_backend_dispatch_2b608.asm': (145640,
                                                                                 2365,
                                                                                 '8bd2dc0b059aaad5f3983277cf3d1dbd8ef0a457cb3a7a74d94dd3b92de468b9'),
                                   'src/game/audio_backend_query_2d180.asm': (152672,
                                                                              2213,
                                                                              '2d99d024345a41a1a16f64d53d0990f90f0c80489013476d4ca0d30042a8bfe1'),
                                   'src/game/configure_music_callbacks_2.asm': (117776,
                                                                                128,
                                                                                'a5f6d13e4820b846b34c5e22c1d274dbaec3a50cb166dc7330c2a70687d30a3c')}}
MUSIC_CONFIG2_CONTEXT_FIELDS={
'src/game/audio_backend_dispatch_2b608.asm': [
    {'delta': None, 'sites': [42, 775, 1315, 1338, 1353, 1393, 2065], 'symbol': 'STATE_1FEC', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [55, 710, 783, 1431, 1691, 1854, 1907, 2088, 2304], 'symbol': 'STATE_EF1D0', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [147, 156, 698, 720, 735, 1913, 1923, 1938, 2310, 2328], 'symbol': 'STATE_EF218', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [203, 1658, 1993], 'symbol': 'STATE_EF21C', 'target': 2, 'width': 4},
    {'delta': 0, 'sites': [293], 'symbol': 'CODE_2B608', 'target': 1, 'width': 4},
    {'delta': None, 'sites': [317, 368, 425, 528, 565, 607, 659, 814, 840, 879, 913, 984, 1019, 1037, 1055, 1073, 1094, 1165, 1201, 1256, 1361, 1409, 1482, 1885, 1971, 2225, 2253], 'symbol': 'STATE_2000', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [765, 1297, 1488], 'symbol': 'STATE_1FF4', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [874, 951, 1133, 1228], 'symbol': 'STATE_EF1D8', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [892, 1209, 1288, 1899], 'symbol': 'STATE_1FFC', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [1116, 1437, 1696, 1849], 'symbol': 'STATE_EF1D4', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [1306, 1327, 1372, 1399, 1468, 2059], 'symbol': 'STATE_1FF0', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [1380, 2048], 'symbol': 'STATE_1FF8', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [1425, 1448, 1740, 1788, 1806], 'symbol': 'STATE_1FE8', 'target': 2, 'width': 2},
    {'delta': 28, 'sites': [2033], 'symbol': 'CODE_2B624', 'target': 1, 'width': 4},
    {'delta': -248, 'sites': [2193], 'symbol': 'MIDI_PAYLOAD_LENGTHS', 'target': 1, 'width': 4},
    {'delta': 297, 'sites': [0], 'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4},
    {'delta': 353, 'sites': [4], 'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4},
    {'delta': 410, 'sites': [8], 'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4},
    {'delta': 467, 'sites': [12], 'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4},
    {'delta': 559, 'sites': [16], 'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4},
    {'delta': 601, 'sites': [20], 'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4},
    {'delta': 643, 'sites': [24], 'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4},
],
'src/game/audio_backend_query_2d180.asm': [
    {'delta': 0, 'sites': [50, 69], 'symbol': 'CODE_2D180', 'target': 1, 'width': 4},
    {'delta': None, 'sites': [55, 274, 552, 1087, 1148, 1244, 1659, 1693, 1752, 1807, 1861, 2183], 'symbol': 'STATE_2720', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [74], 'symbol': 'STATE_E48', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [80], 'symbol': 'STATE_E60', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [86], 'symbol': 'STATE_E7C', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [92, 120, 1076, 1228, 1801], 'symbol': 'STATE_2724', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [102], 'symbol': 'STATE_EAC', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [108], 'symbol': 'STATE_ED0', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [114], 'symbol': 'STATE_EF8', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [130], 'symbol': 'STATE_F18', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [166], 'symbol': 'STATE_EFA1C', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [172], 'symbol': 'STATE_EFA20', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [178], 'symbol': 'STATE_EFA24', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [184], 'symbol': 'STATE_EFA28', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [190], 'symbol': 'STATE_EFA2C', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [199], 'symbol': 'STATE_EFA30', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [208], 'symbol': 'STATE_EFA34', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [214, 1998, 2052], 'symbol': 'STATE_F2B7A', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [220], 'symbol': 'STATE_EFA38', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [226, 2064], 'symbol': 'STATE_F2B83', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [243], 'symbol': 'STATE_F38', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [284, 446, 916], 'symbol': 'STATE_F0A3C', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [321, 401], 'symbol': 'STATE_F44', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [364], 'symbol': 'STATE_26C1', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [485], 'symbol': 'STATE_F4C', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [597], 'symbol': 'STATE_F50', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [627, 886, 951], 'symbol': 'STATE_F2B8C', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [640, 716, 849, 1378], 'symbol': 'STATE_EFA3C', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [663], 'symbol': 'STATE_F54', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [706, 839, 1368, 1436, 1928, 1940, 1946, 1955], 'symbol': 'STATE_F3498', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [722, 807, 855, 1263, 1279, 1384, 1452], 'symbol': 'STATE_F0E8C', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [749, 801, 1168, 1406, 1489], 'symbol': 'STATE_F0F8C', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [761, 780, 1273], 'symbol': 'STATE_F0A8C', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [1010], 'symbol': 'STATE_F6C', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [1187, 1727], 'symbol': 'STATE_F348C', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [1446], 'symbol': 'STATE_F023C', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [1594, 1613, 2096], 'symbol': 'STATE_2718', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [1629, 1644, 1665, 1830, 1855, 1874, 2177, 2196], 'symbol': 'STATE_271C', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [1707, 1776], 'symbol': 'STATE_2714', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [1770], 'symbol': 'STATE_F3490', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [1922], 'symbol': 'STATE_F3494', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [1992], 'symbol': 'STATE_F0E88', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [2004], 'symbol': 'STATE_F0E89', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [2010, 2058], 'symbol': 'STATE_F0A84', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [2016], 'symbol': 'STATE_F0E8A', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [2034], 'symbol': 'STATE_F0E8B', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [2040], 'symbol': 'STATE_F2B71', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [2046], 'symbol': 'STATE_F0A80', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [2070], 'symbol': 'STATE_F0A88', 'target': 2, 'width': 4},
    {'delta': None, 'sites': [2106], 'symbol': 'STATE_26B4', 'target': 2, 'width': 2},
    {'delta': 54, 'sites': [0], 'symbol': 'TABLE_TARGET_0', 'target': 1, 'width': 4},
    {'delta': 73, 'sites': [4], 'symbol': 'TABLE_TARGET_1', 'target': 1, 'width': 4},
    {'delta': 79, 'sites': [8], 'symbol': 'TABLE_TARGET_2', 'target': 1, 'width': 4},
    {'delta': 85, 'sites': [12], 'symbol': 'TABLE_TARGET_3', 'target': 1, 'width': 4},
    {'delta': 129, 'sites': [16], 'symbol': 'TABLE_TARGET_4', 'target': 1, 'width': 4},
    {'delta': 91, 'sites': [20], 'symbol': 'TABLE_TARGET_5', 'target': 1, 'width': 4},
    {'delta': 101, 'sites': [24], 'symbol': 'TABLE_TARGET_6', 'target': 1, 'width': 4},
    {'delta': 107, 'sites': [28], 'symbol': 'TABLE_TARGET_7', 'target': 1, 'width': 4},
    {'delta': 113, 'sites': [32], 'symbol': 'TABLE_TARGET_8', 'target': 1, 'width': 4},
    {'delta': 119, 'sites': [36], 'symbol': 'TABLE_TARGET_9', 'target': 1, 'width': 4},
],
'src/game/configure_music_callbacks_2.asm': [
    {'delta': None, 'sites': [27, 117], 'symbol': 'MUSIC_ERROR', 'target': 2, 'width': 2},
    {'delta': None, 'sites': [36], 'symbol': 'CODE_2D76C', 'target': 1, 'width': 4},
    {'delta': None, 'sites': [43], 'symbol': 'CODE_2D710', 'target': 1, 'width': 4},
    {'delta': None, 'sites': [50], 'symbol': 'CODE_2D77C', 'target': 1, 'width': 4},
    {'delta': None, 'sites': [57], 'symbol': 'CODE_2D6D4', 'target': 1, 'width': 4},
    {'delta': None, 'sites': [64], 'symbol': 'CODE_2D784', 'target': 1, 'width': 4},
    {'delta': None, 'sites': [71], 'symbol': 'CODE_2D7A4', 'target': 1, 'width': 4},
    {'delta': None, 'sites': [78], 'symbol': 'CODE_2D7CC', 'target': 1, 'width': 4},
],
}

MUSIC_CONFIG2_INTERIORS={'FUNCTION_2D8E4':0x764,'FUNCTION_2BB58':0x550,
    'CODE_2D76C':0x5ec,'CODE_2D710':0x590,'CODE_2D77C':0x5fc,'CODE_2D6D4':0x554,
    'CODE_2D784':0x604,'CODE_2D7A4':0x624,'CODE_2D7CC':0x64c}

def music_config2_context(blob,manifest,version,name,start):
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('Music installer requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Music installer manifest identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at);starts={}
    for source,(at,size,digest) in MUSIC_CONFIG2_ANCHORS[key].items():
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('Music installer requires unique full contexts')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced music installer context')
        code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete music installer context bytes differ')
        expected={}
        for field in MUSIC_CONFIG2_CONTEXT_FIELDS[source]:
            for site in field['sites']:
                target=int.from_bytes(code[site:site+4],'little');obj=field['target'];width=field['width']
                limit=layout.code_size if obj==1 else layout.data_size
                if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('Music installer context target outside object')
                expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected);starts[source]=at
    if starts['src/game/configure_music_callbacks_2.asm']!=start:raise ValueError('Displaced music installer public')
    targets={'MUSIC_ERROR':fade_state_targets(blob,version,name,return_error=True)}
    for define,delta in MUSIC_CONFIG2_INTERIORS.items():
        parent='src/game/audio_backend_dispatch_2b608.asm' if define=='FUNCTION_2BB58' else 'src/game/audio_backend_query_2d180.asm'
        targets[define]=starts[parent]+delta
    return targets

def music_config2_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import MUSIC_CONFIG2_PUBLIC,MUSIC_CONFIG2_TEMPLATE,MUSIC_CONFIG2_BINDINGS
    entry=REPLACEMENTS['src/game/configure_music_callbacks_2.asm']
    if (type(fragment) is not Mixed32Fragment or fragment.data!=MUSIC_CONFIG2_TEMPLATE or fragment.bindings!=MUSIC_CONFIG2_BINDINGS or
            entry.get('symbol')!=MUSIC_CONFIG2_PUBLIC or entry.get('entry_offset',0)!=0 or entry.get('data_ranges',[])!=[] or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete music callback installer fragment')
    if row['source']!='configure_music_callbacks_2' or row['size']!=128 or edition.get('size',128)!=128 or edition.get('fields',row['fields'])!=MUSIC_CONFIG2_CONTEXT_FIELDS['src/game/configure_music_callbacks_2.asm']:
        raise ValueError('Wrong music callback installer layout')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=music_config2_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Wrong music installer native call')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=MUSIC_CONFIG2_INTERIORS[b.define]))
        else:
            obj,width=(2,2) if b.define=='MUSIC_ERROR' else (1,4)
            if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Wrong music installer absolute target')
            defines[b.define]=target;expected[b.offset]=(obj,target,width)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=obj,target_offset=target,record_width=width))
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,128,expected)
    return expected,absolute,relative

def dispatch_error_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import DispatchErrorFragment,DISPATCH_ERROR_TEMPLATE,DISPATCH_ERROR_BINDINGS
    entry=REPLACEMENTS['src/game/music_error_message.asm']
    if (type(fragment) is not DispatchErrorFragment or fragment.data!=DISPATCH_ERROR_TEMPLATE or
            fragment.bindings!=DISPATCH_ERROR_BINDINGS or fragment.internal_targets!=DispatchErrorFragment.internal_targets or
            defines.get('CODE_BASE')!=start or entry.get('entry_offset')!=32 or entry.get('data_ranges')!=[[0,32]]):
        raise ValueError('Wrong complete dispatch-error fragment or attribution')
    if (row['source']!='music_error_message' or row['size']!=112 or edition.get('size',112)!=112 or
            edition.get('fields',row['fields'])!=DISPATCH_ERROR_FIELDS):
        raise ValueError('Wrong complete dispatch-error layout or relocation roles')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    runtime_error_text_targets(blob,manifest,version,name)
    layout,pages,data_at=parse(blob)
    image=next(im for im in manifest['images'] if (im['version'],im['program'])==(version,name))
    def locate(source,size):
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in image['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('Dispatch-error requires unique full placements')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size:raise ValueError('Sliced dispatch-error context')
        return p['offset']
    if locate('src/game/music_error_message.asm',112)!=data_at+start or not 0<=start<=min(layout.code_size,len(blob)-data_at)-112:
        raise ValueError('Displaced or out-of-range dispatch-error entry')
    parent=locate('src/game/shared_data.asm',4008)
    shared=parent-data_at-layout.code_pages*4096
    targets={'MUSIC_ERROR':fade_state_targets(blob,version,name,return_error=True)}
    for define,offset,text in DISPATCH_ERROR_MESSAGES:
        target=shared+offset
        if not 0<=target<=min(0xffff,layout.data_size-len(text)) or blob[parent+offset:parent+offset+len(text)]!=text:
            raise ValueError('Dispatch-error message differs or is outside DATA')
        targets[define]=target
    expected={};absolute=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):
            raise ValueError('Dispatch-error DATA role differs')
        defines[b.define]=target;expected[b.offset]=(2,target,2)
        absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=2))
    for site,delta in fragment.internal_targets:
        expected[site]=(1,start+delta,4)
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/music_error_message.asm',target_object=1,target_offset=start+delta,record_width=4,internal=True))
    if 'MUSIC_ERROR_MESSAGE_TABLE' in defines and defines['MUSIC_ERROR_MESSAGE_TABLE']!=start:raise ValueError('Wrong dispatch-error table base')
    defines['MUSIC_ERROR_MESSAGE_TABLE']=start
    require_canonical_page_fixups(pages,start,112,expected)
    return expected,absolute,[]


def select_music_context(blob,manifest,version,name,start):
    """Check three full callback installers and independently bracket the BSS record."""
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('Music selector requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Music selector image identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at)
    def locate(source,size,at):
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('Music selector needs unique full placements')
        p,a=matches[0]
        if p['start']!=0 or p['size']!=size or a['size']!=size or p['offset']!=data_at+at or not 0<=at<=bound-size:
            raise ValueError('Sliced or displaced music selector context')
    locate('src/game/select_music_device.asm',108,start)
    targets={}
    for number,(source,(at,size,digest)) in enumerate(SELECT_MUSIC_HELPER_ANCHORS[key].items()):
        locate(source,size,at);code=blob[data_at+at:data_at+at+size]
        if hashlib.sha256(code).hexdigest()!=digest:raise ValueError('Complete music installer bytes differ')
        expected={}
        for site,obj,width in SELECT_MUSIC_HELPER_ROLES[source]:
            target=int.from_bytes(code[site:site+4],'little');limit=layout.code_size if obj==1 else layout.data_size
            if not 0<=target<=limit-4 or (width==2 and target>0xffff):raise ValueError('Music installer target outside object')
            expected[site]=(obj,target,width)
        require_canonical_page_fixups(pages,at,size,expected)
        call={'src/game/configure_music_callbacks_0.asm':'FUNCTION_247BC','src/game/configure_music_callbacks_1.asm':'FUNCTION_24870','src/game/configure_music_callbacks_2.asm':'FUNCTION_24910'}[source]
        targets[call]=at
    state=fade_state_targets(blob,version,name)
    configuration=state['FADE_STEP'][0]+4
    stored=(layout.data_pages-1)*4096+layout.final_page_size
    if (state['FADE_STEP'][1]!=4 or state['FADE_TICKS_REMAINING'][1]!=4 or
            configuration!=state['FADE_TICKS_REMAINING'][0]-44 or configuration%4 or
            layout.data_pages<1 or not 1<=layout.final_page_size<=4096 or
            configuration<stored or configuration+44>layout.data_size):
        raise ValueError('Music configuration is not the full aligned44-byte BSS gap')
    targets.update(MUSIC_CONFIGURATION=configuration,MUSIC_ERROR=fade_state_targets(blob,version,name,return_error=True),
                   MUSIC_DEVICE=music_backend_control_target(blob,version,name,return_device=True))
    return targets


def select_music_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import SelectMusicFragment,SELECT_MUSIC_BINDINGS,SELECT_MUSIC_TEMPLATE
    if (type(fragment) is not SelectMusicFragment or fragment.data!=SELECT_MUSIC_TEMPLATE or
            fragment.internal_targets!=SelectMusicFragment.internal_targets or fragment.bindings!=SELECT_MUSIC_BINDINGS or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete music selector fragment')
    entry=REPLACEMENTS['src/game/select_music_device.asm']
    if (row['source']!='select_music_device' or row['size']!=108 or edition.get('size',108)!=108 or
            edition.get('fields',row['fields'])!=SELECT_MUSIC_FIELDS or entry.get('entry_offset')!=32 or entry.get('data_ranges')!=[[0,32]]):
        raise ValueError('Music selector layout, roles or attribution differ')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=select_music_context(blob,manifest,version,name,start);expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='rel32':
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:raise ValueError('Music selector native call differs')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target))
        else:
            declared=(MAP_LOAD_LAYOUT[version,name][6]+4600 if b.define=='MUSIC_CONFIGURATION' else edition.get('values',{}).get(b.define))
            if declared!=target or (b.define in defines and defines[b.define]!=target):raise ValueError('Music selector DATA role differs')
            width=4 if b.define=='MUSIC_CONFIGURATION' else 2
            defines[b.define]=target;expected[b.offset]=(2,target,width)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=width))
    for site,delta in fragment.internal_targets:
        expected[site]=(1,start+delta,4)
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/select_music_device.asm',target_object=1,target_offset=start+delta,record_width=4,internal=True))
    if 'SELECT_MUSIC_DEVICE_TABLE' in defines and defines['SELECT_MUSIC_DEVICE_TABLE']!=start:raise ValueError('Wrong music selector table base')
    defines['SELECT_MUSIC_DEVICE_TABLE']=start
    _,pages,_=parse(blob);require_canonical_page_fixups(pages,start,108,expected)
    return expected,absolute,relative


def music_operation04_context(blob,manifest,version,name,start):
    """Anchor both native interiors through the full unsliced backend and all LE writes."""
    key=version,name;identity=TARGETS.get(key)
    if identity is None or hashlib.sha256(blob).hexdigest()!=identity or manifest.get('format')!=1:
        raise ValueError('Music-operation04 requires a pinned reference')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==key]
    if len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Music-operation04 image identity differs')
    layout,pages,data_at=parse(blob);bound=min(layout.code_size,len(blob)-data_at)
    def locate(source,size):
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('Music-operation04 requires unique full placements')
        p,a=matches[0];at=p['offset']-data_at
        if p['start']!=0 or p['size']!=size or a['size']!=size or not 0<=at<=bound-size:
            raise ValueError('Sliced or out-of-range music-operation04 context')
        return at,a
    public,_=locate('src/game/music_operation_04.asm',108)
    if public!=start:raise ValueError('Displaced music-operation04 placement')
    parent,assembly=locate('src/game/audio_backend_dispatch_2b608.asm',2365)
    digest=MUSIC_OPERATION04_BACKEND_HASHES.get(key)
    code=blob[data_at+parent:data_at+parent+2365]
    if digest is None or hashlib.sha256(code).hexdigest()!=digest:
        raise ValueError('Complete music-operation04 backend bytes differ')
    rows=[r for r in ENGINE_HELPER_LAYOUTS if r['source']=='audio_backend_dispatch_2b608']
    if len(rows)!=1 or rows[0]['size']!=2365:raise ValueError('Wrong complete music backend layout')
    row=rows[0];editions=[e for e in row['editions'] if (e['version'],e['name'])==key]
    if len(editions)!=1:raise ValueError('Wrong unique music backend edition')
    e=editions[0];mapping=MAP_LOAD_LAYOUT[key]
    if (e.get('size',2365)!=2365 or e.get('fields',row['fields'])!=MUSIC_OPERATION04_BACKEND_FIELDS or
            mapping[0]+mapping[3]-0x40c4+row['offset']+e.get('offset_delta',0)!=parent):
        raise ValueError('Music backend position or relocation roles differ')
    expected={}
    for field in MUSIC_OPERATION04_BACKEND_FIELDS:
        target=(e.get('values',{}).get(field['symbol']) if field['delta'] is None else
                (parent if field['target']==1 else mapping[6])+field['delta'])
        limit=layout.code_size if field['target']==1 else layout.data_size
        if type(target) is not int or not 0<=target<=limit-4 or (field['width']==2 and target>0xffff):
            raise ValueError('Music backend target outside declared object')
        for site in field['sites']:
            if int.from_bytes(code[site:site+4],'little')!=target:raise ValueError('Music backend field bytes differ')
            expected[site]=(field['target'],target,field['width'])
    compare_fixups(pages,parent,2365,expected,'complete music-operation04 backend')
    require_canonical_page_fixups(pages,parent,2365,expected)
    stop=music_query_or_error_target(blob,version,name,error=True,return_backend=True)
    if stop!=parent+0x558:raise ValueError('Music stop does not select backend interior558')
    return dict(MUSIC_DEVICE=music_backend_control_target(blob,version,name,return_device=True),
                MUSIC_ERROR=fade_state_targets(blob,version,name,return_error=True),
                FUNCTION_2BB60=stop,FUNCTION_2BBB8=parent+0x5b0)


def music_operation04_targets(fragment,row,edition,start,version,name,defines,blob):
    from omf_leaf import MusicOperation04Fragment,MUSIC_OPERATION04_BINDINGS,MUSIC_OPERATION04_TEMPLATE
    if (type(fragment) is not MusicOperation04Fragment or fragment.data!=MUSIC_OPERATION04_TEMPLATE or
            fragment.internal_targets!=MusicOperation04Fragment.internal_targets or
            fragment.bindings!=MUSIC_OPERATION04_BINDINGS or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete music-operation04 fragment')
    if row['source']!='music_operation_04' or row['size']!=108 or edition.get('size',108)!=108 or edition.get('fields',row['fields'])!=MUSIC_OPERATION04_FIELDS:
        raise ValueError('Wrong complete music-operation04 relocation roles')
    entry=REPLACEMENTS['src/game/music_operation_04.asm']
    if entry.get('entry_offset')!=32 or entry.get('data_ranges')!=[[0,32]]:
        raise ValueError('Music-operation04 entry or constant attribution differs')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    targets=music_operation04_context(blob,manifest,version,name,start)
    expected={};absolute=[];relative=[]
    for b in fragment.bindings:
        target=targets[b.define]
        if b.kind=='abs32':
            if edition.get('values',{}).get(b.define)!=target or (b.define in defines and defines[b.define]!=target):
                raise ValueError('Music-operation04 DATA binding differs')
            defines[b.define]=target;expected[b.offset]=(2,target,2)
            absolute.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,target_object=2,target_offset=target,record_width=2))
        else:
            if edition.get('calls',{}).get(b.define)!=target-start or defines.get(b.define)!=target-start:
                raise ValueError('Music-operation04 native interior call differs')
            relative.append(dict(offset=b.offset,symbol=b.symbol,target_source=b.target_source,code_offset=target,interior_offset=0x558 if b.define=='FUNCTION_2BB60' else 0x5b0))
    for site,delta in fragment.internal_targets:
        target=start+delta;expected[site]=(1,target,4)
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/music_operation_04.asm',target_object=1,target_offset=target,record_width=4,internal=True))
    if 'MUSIC_OPERATION_04_TABLE' in defines and defines['MUSIC_OPERATION_04_TABLE']!=start:
        raise ValueError('Wrong music-operation04 dispatch base')
    defines['MUSIC_OPERATION_04_TABLE']=start
    _,pages,_=parse(blob)
    require_canonical_page_fixups(pages,start,108,expected)
    return expected,absolute,relative


def dma_error_message_targets(fragment,row,edition,start,version,name,defines,blob):
    """Keep the interior function entry, switch table and five DATA targets distinct."""
    from omf_leaf import DmaErrorFragment,DMA_ERROR_BINDINGS,DMA_ERROR_TEMPLATE
    if (not isinstance(fragment,DmaErrorFragment) or fragment.internal_targets!=DmaErrorFragment.internal_targets or fragment.bindings!=DMA_ERROR_BINDINGS
            or fragment.data!=DMA_ERROR_TEMPLATE or defines.get('CODE_BASE')!=start):
        raise ValueError('Wrong complete DMA error-message fragment')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    state=dma_validator_targets(blob,manifest,version,name)
    runtime_error_text_targets(blob,manifest,version,name)
    layout,_,data_at=parse(blob)
    image=next(im for im in manifest['images'] if (im['version'],im['program'])==(version,name))
    parent=next(p for p in image['pieces'] if manifest['assemblies'][p['assembly']]['source']=='src/game/shared_data.asm')
    shared=parent['offset']-data_at-layout.code_pages*4096
    offsets=(2416,2432,2464,2492)
    texts=(b'DMA channel ok.\0',b'DMA channel out of valid range.\0',b'Unsupported DMA channel.\0',b'Unknown DMA error code.\0')
    targets={'DMA_ERROR':state['DMA_ERROR']}
    for binding,offset,text in zip(DMA_ERROR_BINDINGS[1:],offsets,texts):
        target=shared+offset
        if not 0<=target<=0xffff or blob[parent['offset']+offset:parent['offset']+offset+len(text)]!=text:
            raise ValueError('DMA message outside pinned DATA text')
        targets[binding.define]=target
    fields=[dict(symbol='DMA_ERROR_DISPATCH',target=1,width=4,delta=0,sites=[26,45])]
    expected={};absolute=[]
    for binding in fragment.bindings:
        target=targets[binding.define]
        if edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):
            raise ValueError('DMA error-message DATA role differs')
        defines[binding.define]=target;expected[binding.offset]=(2,target,2)
        fields.append(dict(symbol=binding.define,target=2,width=2,delta=None,sites=[binding.offset]))
        absolute.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=2,target_offset=target,record_width=2))
    for index,(site,delta) in enumerate(fragment.internal_targets):
        target=start+delta
        if not 0<=target<layout.code_size:raise ValueError('DMA switch target outside CODE')
        expected[site]=(1,target,4)
        if index<4:fields.append(dict(symbol='TABLE_TARGET_'+str(index),target=1,width=4,delta=delta,sites=[site]))
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/dma_error_message.asm',target_object=1,target_offset=target,record_width=4,internal=True))
    if edition.get('fields',row['fields'])!=fields:raise ValueError('DMA switch differs from complete LE field roles')
    entry=REPLACEMENTS['src/game/dma_error_message.asm']
    if entry.get('entry_offset')!=16 or entry.get('data_ranges')!=[[0,16]]:
        raise ValueError('DMA switch entry or constant attribution differs')
    if 'DMA_ERROR_DISPATCH' in defines and defines['DMA_ERROR_DISPATCH']!=start:raise ValueError('Wrong DMA dispatch base')
    defines['DMA_ERROR_DISPATCH']=start
    return expected,absolute,[]


MUSIC_ERROR_TEXT_OFFSETS=(2540,2544,2572,2592,2620,2648,2668,2700,2744,2776,2804,2836,2864,2912,2948,2976,3004,3036,3048,3064)
MUSIC_ERROR_TEXTS=(
    b'Ok\0',b'No more voices available\0',b'Base port not found\0',
    b'Invalid IRQ - run setgus\0',b'Invalid DMA - run setgus\0',b'OS already loaded\0',
    b"Can't unload OS.  Not loaded\0",b'No more memory available on UltraSound card\0',
    b'DMA channel busy (conflict?)\0',b'Too many interrupt handlers\0',
    b'No response from DMA channel\0',b'UltraSound card not found\0',
    b'Another program is using the UltraSound card\0',b'No more DOS multiplex interrupts\0',
    b'Timer value must be 1 or 2\0',b'Invalid or malformed patch\0',
    b'Old patch, run update program\0',b'DOS error\0',b'File not found\0',
    b'Unknown error\0')


def music_error_message_targets(fragment,row,edition,start,version,name,defines,blob):
    """Anchor all twenty strings and distinguish the nineteen table destinations."""
    from omf_leaf import MusicErrorFragment,MUSIC_ERROR_BINDINGS,MUSIC_ERROR_TEMPLATE
    if (not isinstance(fragment,MusicErrorFragment) or fragment.internal_targets!=MusicErrorFragment.internal_targets
            or fragment.bindings!=MUSIC_ERROR_BINDINGS or fragment.data!=MUSIC_ERROR_TEMPLATE
            or defines.get('CODE_BASE')!=start):raise ValueError('Wrong complete music error-message fragment')
    manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
    anchor=runtime_error_text_targets(blob,manifest,version,name)
    shared=anchor['UNKNOWN_MUSIC_DEVICE_NAME']-3383
    layout,_,data_at=parse(blob);data_start=data_at+layout.code_pages*4096
    if start<0 or start+277>layout.code_size:raise ValueError('Music switch outside CODE')
    fields=[dict(symbol='MUSIC_ERROR_DISPATCH',target=1,width=4,delta=0,sites=[93])]
    expected={};absolute=[]
    for binding,offset,text in zip(fragment.bindings,MUSIC_ERROR_TEXT_OFFSETS,MUSIC_ERROR_TEXTS):
        target=shared+offset
        if (not 0<=target<=0xffff or target+len(text)>layout.data_size
                or blob[data_start+target:data_start+target+len(text)]!=text
                or edition.get('values',{}).get(binding.define)!=target
                or (binding.define in defines and defines[binding.define]!=target)):
            raise ValueError('Music error message differs from independently pinned DATA')
        defines[binding.define]=target;expected[binding.offset]=(2,target,2)
        fields.append(dict(symbol=binding.define,target=2,width=2,delta=None,sites=[binding.offset]))
        absolute.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=2,target_offset=target,record_width=2))
    for index,(site,delta) in enumerate(fragment.internal_targets):
        target=start+delta;expected[site]=(1,target,4)
        if index<19:fields.append(dict(symbol='TABLE_TARGET_'+str(index),target=1,width=4,delta=delta,sites=[site]))
        absolute.append(dict(offset=site,symbol='CODE_BASE',target_source='src/game/music_runtime_error_message.asm',target_object=1,target_offset=target,record_width=4,internal=True))
    if edition.get('fields',row['fields'])!=fields:raise ValueError('Music switch differs from complete LE field roles')
    entry=REPLACEMENTS['src/game/music_runtime_error_message.asm']
    if entry.get('entry_offset')!=76 or entry.get('data_ranges')!=[[0,76]]:raise ValueError('Music switch entry or constant attribution differs')
    if 'MUSIC_ERROR_DISPATCH' in defines and defines['MUSIC_ERROR_DISPATCH']!=start:raise ValueError('Wrong music dispatch base')
    defines['MUSIC_ERROR_DISPATCH']=start
    return expected,absolute,[]


ENVIRONMENT_LENGTH_CODE=bytes.fromhex('515789c7068cd88ec029c94931c0f2aef7d1490789c85f59c3')


def environment_lookup_targets(blob,manifest,version,name):
    """Anchor the DATA vector, complete string block and whole prefix comparator."""
    identity=TARGETS.get((version,name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest()!=identity:
        raise ValueError('Environment lookup requires a pinned reference')
    layout,pages,data_at=parse(blob)
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if manifest.get('format')!=1 or len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Environment manifest identity differs')
    def locate(source,size):
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(rows)!=1:raise ValueError('Missing unique complete environment anchor')
        piece,assembly=rows[0]
        if piece['start']!=0 or piece['size']!=size or assembly['size']!=size:raise ValueError('Sliced environment anchor')
        return piece['offset']
    begin,size,sha=VOICE_INIT_DATA_ANCHORS[version,name]
    parent=locate('src/game/runtime_voice_music_fpu_data.asm',size)
    if layout.data_pages<1 or not 1<=layout.final_page_size<=4096:raise ValueError('Invalid environment DATA pages')
    stored=(layout.data_pages-1)*4096+layout.final_page_size;data_start=data_at+layout.code_pages*4096
    if (stored>layout.data_size or data_start+stored>len(blob) or begin<0 or size<36 or begin+size>stored
            or parent!=data_start+begin or hashlib.sha256(blob[parent:parent+size]).hexdigest()!=sha):
        raise ValueError('Complete environment DATA parent differs or exceeds stored DATA')
    vector=begin+32
    if vector%4 or vector>0xffff or blob[parent+32:parent+36]!=bytes(4):raise ValueError('Environment pointer slot differs')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+vector,4)
    strings=locate('src/game/runtime_strings.asm',204)
    prefix=locate('src/game/compare_string_prefix_ignore_case.asm',66)
    for at,length,digest in ((strings,204,'17a232b4793e8217e92fe47625b9d45c90f79ebffb96e92ea1474faf78ab7b9d'),(prefix,66,'5f3bbe2e0c2e8db5222e53f7db332da55db22219292b9d531643c7103ec51fc8')):
        if not data_at<=at<=min(len(blob),data_at+layout.code_size)-length or hashlib.sha256(blob[at:at+length]).hexdigest()!=digest:
            raise ValueError('Complete environment CODE anchor differs or exceeds CODE')
        require_no_intersecting_fixups(pages,at-data_at,length)
    if blob[strings+124:strings+149]!=ENVIRONMENT_LENGTH_CODE:raise ValueError('Environment length entry differs')
    entry=REPLACEMENTS.get('src/game/compare_string_prefix_ignore_case.asm')
    if not entry or entry['symbol']!='lot7p_compare_string_prefix_ignore_case_' or entry['size']!=66 or entry.get('kind','code')!='code':
        raise ValueError('Environment comparator C contract differs')
    return {'ENVIRONMENT_VECTOR':vector,'STRING_LENGTH':strings-data_at+124,'COMPARE_STRING_PREFIX':prefix-data_at}


def mixed_leaf_targets(fragment, row, edition, mapping, start, version, name, defines, blob=None):
    """Resolve every callback and call in the observed scanner wrapper."""
    if row.get('source') in ('voice_support_35c70','voice_support_35c94'):
        return voice_config_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='find_environment_value':
        from omf_leaf import ENVIRONMENT_BINDINGS,ENVIRONMENT_TEMPLATE
        if fragment.bindings!=ENVIRONMENT_BINDINGS or fragment.data!=ENVIRONMENT_TEMPLATE:
            raise ValueError('Wrong complete environment fragment')
        manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
        targets=environment_lookup_targets(blob,manifest,version,name)
        if edition.get('fields',row['fields'])!=[dict(symbol='ENVIRONMENT_VECTOR',target=2,width=2,delta=None,sites=[11])]:
            raise ValueError('Environment pointer LE role differs')
        expected={};absolute=[];relative=[]
        for binding in fragment.bindings:
            target=targets[binding.define]
            if binding.kind=='abs32':
                if edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):
                    raise ValueError('Environment pointer differs from independent DATA anchor')
                defines[binding.define]=target;expected[binding.offset]=(2,target,2)
                absolute.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=2,target_offset=target,record_width=2))
            else:
                if edition.get('calls',{}).get(binding.define)!=target-start or defines.get(binding.define)!=target-start:
                    raise ValueError('Environment call selects a different CODE entry')
                relative.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,code_offset=target,interior_offset=124 if binding.define=='STRING_LENGTH' else 0))
        return expected,absolute,relative
    if row.get('source')=='music_runtime_error_message':
        return music_error_message_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='music_error_message':
        return dispatch_error_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='fx_operation_11':
        return fx11_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='fx_operation_05':
        return fx05_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='fx_operation_04':
        return fx04_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='fx_operation_09':
        return fx09_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='fx_operation_01':
        return fx01_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='fx_operation_12':
        return fx12_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='fx_operation_10':
        return fx10_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='fx_operation_03':
        return fx03_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='music_operation_3208c':
        return music_register_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='configure_music_callbacks_1':
        return music_config1_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='configure_music_callbacks_2':
        return music_config2_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='select_music_device':
        return select_music_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='music_operation_04':
        return music_operation04_targets(fragment,row,edition,start,version,name,defines,blob)
    if row.get('source')=='dma_error_message':
        return dma_error_message_targets(fragment,row,edition,start,version,name,defines,blob)
    expected, fields, absolute_targets, relative_targets = {}, [], [], []
    stream_globals = None
    handle_globals = None
    dos_error_globals = None
    character_class_target = None
    fade_pointer = None
    fade_state = None
    runtime_error_text = None
    validator_state=None
    voice_init_state=None
    callback_setter=None
    voice_startup_state=None
    dma_state=None
    for binding in fragment.bindings:
        if row.get('source')=='dma_validate_channel':
            from omf_leaf import DMA_VALIDATE_BINDINGS
            if fragment.bindings!=DMA_VALIDATE_BINDINGS:raise ValueError('Wrong DMA validation roles')
            if dma_state is None:
                manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
                dma_state=dma_validator_targets(blob,manifest,version,name)
            target=dma_state[binding.define];table=binding.define=='DMA_CHANNELS';obj=1 if table else 2;width=4 if table else 2
            if table:
                if target!=start-332:raise ValueError('DMA validation selects a different CODE table')
            elif edition.get('values',{}).get(binding.define)!=target:raise ValueError('DMA validation selects a different error slot')
            if binding.define in defines and defines[binding.define]!=target:raise ValueError('Wrong DMA absolute target')
            defines[binding.define]=target;expected[binding.offset]=(obj,target,width)
            fields.append(dict(symbol=binding.define,target=obj,width=width,delta=-332 if table else None,sites=[binding.offset]))
            absolute_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=obj,target_offset=target,record_width=width))
            continue
        if row.get('source')=='voice_support_35cbc':
            from omf_leaf import VOICE_STARTUP_BINDINGS
            if fragment.bindings!=VOICE_STARTUP_BINDINGS:raise ValueError('Wrong voice startup roles')
            if voice_startup_state is None:
                manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
                voice_startup_state=voice_startup_targets(blob,manifest,version,name)
            target=voice_startup_state[binding.define]
            if binding.kind=='abs32':
                code=binding.define=='CODE_35EE4';obj=1 if code else 2;width=2 if binding.define in ('STATE_36EC','STATE_336C') else 4
                if code:
                    if target!=start+552:raise ValueError('Startup callback selects a different CODE entry')
                elif edition.get('values',{}).get(binding.define)!=target:
                    raise ValueError('Voice startup data differs from independent anchors')
                if binding.define in defines and defines[binding.define]!=target:raise ValueError('Wrong startup absolute target')
                defines[binding.define]=target;expected[binding.offset]=(obj,target,width)
                fields.append(dict(symbol=binding.define,target=obj,width=width,delta=552 if code else None,sites=[binding.offset]))
                absolute_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=obj,target_offset=target,record_width=width))
            else:
                if defines.get(binding.define)!=target-start:raise ValueError('Wrong startup call destination')
                relative_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,code_offset=target))
            continue
        if row.get('source') in ('voice_support_355dc','voice_support_35614','voice_support_3564c','voice_support_35684'):
            from omf_leaf import VOICE_INSTALLER_BINDINGS
            role=row['source'].removeprefix('voice_support_')
            if fragment.bindings!=VOICE_INSTALLER_BINDINGS[role]:raise ValueError('Wrong voice installer roles')
            manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
            if binding.kind=='abs32':
                if voice_init_state is None:voice_init_state=voice_initializer_targets(blob,manifest,version,name)
                base=voice_init_state['STATE_32FC'];target=base+binding.symbol_addend
                if target not in voice_init_state.values() or edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):
                    raise ValueError('Voice installer selects a different slot')
                defines[binding.define]=target;expected[binding.offset]=(2,target,2)
                fields.append(dict(symbol=binding.define,target=2,width=2,delta=None,sites=[binding.offset]))
                absolute_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=2,target_offset=target,record_width=2,symbol_offset=base,symbol_addend=binding.symbol_addend))
            else:
                if callback_setter is None:callback_setter=voice_callback_setter_target(blob,manifest,version,name,Path(binding.target_source).stem)
                if defines.get(binding.define)!=callback_setter-start:raise ValueError('Voice installer selects a different setter entry')
                relative_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,code_offset=callback_setter))
            continue
        if row.get('source') in ('voice_support_356c8','voice_support_356e8','voice_support_35708'):
            from omf_leaf import VOICE_CALLBACK_WRAPPER_BINDINGS
            role=row['source'].removeprefix('voice_support_')
            if fragment.bindings!=VOICE_CALLBACK_WRAPPER_BINDINGS[role]:raise ValueError('Wrong callback wrapper roles')
            manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
            if binding.kind=='abs32':
                if voice_init_state is None:voice_init_state=voice_initializer_targets(blob,manifest,version,name)
                target=voice_init_state[binding.define];base=voice_init_state['STATE_32FC']
                if target!=base+binding.symbol_addend or edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):
                    raise ValueError('Callback wrapper selects a different slot')
                defines[binding.define]=target;expected[7]=(2,target,2)
                fields.append(dict(symbol=binding.define,target=2,width=2,delta=None,sites=[7]))
                absolute_targets.append(dict(offset=7,symbol=binding.symbol,target_source=binding.target_source,target_object=2,target_offset=target,record_width=2,symbol_offset=base,symbol_addend=binding.symbol_addend))
            else:
                if callback_setter is None:callback_setter=voice_callback_setter_target(blob,manifest,version,name)
                if defines.get(binding.define)!=callback_setter-start:raise ValueError('Callback wrapper selects a different setter entry')
                relative_targets.append(dict(offset=12,symbol=binding.symbol,target_source=binding.target_source,code_offset=callback_setter))
            continue
        if row.get('source')=='initialize_voice_callbacks':
            from omf_leaf import VOICE_INIT_BINDINGS
            if fragment.bindings!=VOICE_INIT_BINDINGS:raise ValueError('Wrong voice initializer binding roles')
            if voice_init_state is None:
                manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
                voice_init_state=voice_initializer_targets(blob,manifest,version,name)
            target=voice_init_state[binding.define];width=4 if binding.define=='STATE_F5DBC' else 2
            if edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):
                raise ValueError('Voice initializer target differs from independent data/BSS anchors')
            defines[binding.define]=target
            fields.append(dict(symbol=binding.define,target=2,width=width,delta=None,sites=[binding.offset]))
            expected[binding.offset]=(2,target,width)
            absolute_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=2,target_offset=target,record_width=width,symbol_offset=target-binding.symbol_addend,symbol_addend=binding.symbol_addend))
            continue
        if row.get('source')=='validate_patch_file':
            from omf_leaf import PATCH_VALIDATOR_BINDINGS
            if fragment.bindings!=PATCH_VALIDATOR_BINDINGS:raise ValueError('Wrong validator binding roles')
            if validator_state is None:validator_state=patch_validator_targets(blob,version,name)
            target=validator_state[binding.define]
            if binding.kind=='abs32':
                if edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):raise ValueError('Validator data differs from independent anchor')
                width=4 if binding.define=='PATCH_FILE_ERROR' else 2
                defines[binding.define]=target;fields.append(dict(symbol=binding.define,target=2,width=width,delta=None,sites=[binding.offset]));expected[binding.offset]=(2,target,width)
                absolute_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=2,target_offset=target,record_width=width))
            else:
                if defines.get(binding.define)!=target-start:raise ValueError('Wrong validator call destination')
                relative_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,code_offset=target))
            continue
        if row.get('source') in ('patch_file_open','patch_file_close'):
            role=row['source'].removeprefix('patch_file_');anchors=patch_io_targets(blob,version,name)
            if binding.kind=='abs32':
                if (binding.symbol,binding.define,binding.target_source,binding.offset)!=('_lot7p_patch_file_error','PATCH_FILE_ERROR','src/game/validate_patch_file.asm',20 if role=='open' else 10):raise ValueError('Wrong patch error binding')
                target=anchors['error']
                if edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):raise ValueError('Patch error definition differs')
                defines[binding.define]=target;fields.append(dict(symbol=binding.define,target=2,width=4,delta=None,sites=[binding.offset]));expected[binding.offset]=(2,target,4)
                absolute_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,target_object=2,target_offset=target,record_width=4))
            else:
                if (binding.symbol,binding.define,binding.target_source,binding.offset)!=('lot7p_dos_'+role+'_','FUNCTION_3AE47' if role=='open' else 'FUNCTION_3AE38','src/game/dos_close_open_helpers.asm',14 if role=='open' else 4):raise ValueError('Wrong patch service binding')
                target=anchors['dos_close_open_helpers']+(15 if role=='open' else 0)
                if defines.get(binding.define)!=target-start:raise ValueError('Wrong patch service entry')
                relative_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,code_offset=target))
            continue
        if row.get('source')=='music_operation_33940':
            if (binding.kind,binding.offset,binding.symbol,binding.define,binding.target_source,binding.symbol_addend)!=('abs32',18,'_lot7p_music_note_records','STATE_F5B42','src/game/music_operation_316d0.asm',6):
                raise ValueError('Note field requires the canonical record base and exact +6 addend')
            base=music_note_record_base(blob,version,name);target=base+6
            if edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):
                raise ValueError('Note field does not select initializer record base+6')
            fields.append(dict(symbol=binding.define,target=2,width=4,delta=None,sites=[18]))
            defines[binding.define]=target;expected[18]=(2,target,4)
            absolute_targets.append(dict(offset=18,symbol=binding.symbol,target_source=binding.target_source,
                target_object=2,target_offset=target,record_width=4,symbol_offset=base,symbol_addend=6))
            continue
        if row.get('source')=='runtime_vector_set':
            if (binding.kind,binding.offset,binding.symbol,binding.define,binding.target_source)!=('rel32',4,'lot7p_runtime_set_interrupt_vector_','FUNCTION_2586B','src/game/runtime_entry.asm'):
                raise ValueError('Runtime vector wrapper requires its canonical service binding')
            target=runtime_vector_service_target(blob,version,name)
            if defines.get(binding.define)!=target-start:
                raise ValueError('Runtime vector wrapper selects a different service entry')
            relative_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,code_offset=target))
            continue
        if row.get('source')=='music_device_name':
            canonical=RUNTIME_ERROR_TEXT_SYMBOLS.get(binding.define)
            if canonical is None or (binding.symbol,binding.target_source,binding.offset)!=canonical or binding.kind!='abs32':
                raise ValueError('Runtime error lookup requires its canonical data symbols and sites')
            if runtime_error_text is None:
                manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
                runtime_error_text=runtime_error_text_targets(blob,manifest,version,name)
            target=runtime_error_text[binding.define]
            if edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):
                raise ValueError('Runtime error lookup differs from independent data anchors')
            fields.append(dict(symbol=binding.define,target=2,width=2,delta=None,sites=[binding.offset]))
            defines[binding.define]=target;expected[binding.offset]=(2,target,2)
            absolute_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,
                target_object=2,target_offset=target,record_width=2))
            continue
        if row.get('source') in MUSIC_TAIL_ROLES:
            define,symbol,*_=MUSIC_TAIL_ROLES[row['source']]
            if (binding.kind,binding.offset,binding.define,binding.symbol,binding.target_source)!=('rel32',1,define,symbol,'src/game/audio_backend_dispatch_2b608.asm'):
                raise ValueError('Music tail must identify its canonical backend role')
            target=music_tail_target(blob,version,name,row['source'])
            if defines.get(binding.define)!=target-start:
                raise ValueError('Music tail binding does not select its backend')
            relative_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,code_offset=target))
            continue
        if row.get('source')=='reset_music_error' and binding.define=='FUNCTION_2BB60':
            if (binding.kind,binding.symbol,binding.target_source)!=('rel32','lot7p_backend_stop_music_','src/game/audio_backend_dispatch_2b608.asm'):
                raise ValueError('Music reset requires its canonical backend stop entry')
            target=music_query_or_error_target(blob,version,name,error=True,return_backend=True)
            if defines.get(binding.define)!=target-start:
                raise ValueError('Music reset call does not select the backend stop entry')
            relative_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,code_offset=target))
            continue
        if row.get('source')=='reset_music_error' and binding.define=='MUSIC_ERROR':
            if (binding.kind,binding.symbol,binding.target_source)!=('abs32','_lot7p_music_error','src/game/start_music_fade.asm'):
                raise ValueError('Music reset error requires its independent fade producer')
            target=fade_state_targets(blob,version,name,return_error=True)
            if edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):
                raise ValueError('Music reset error differs from independent producer')
            fields.append(dict(symbol=binding.define,target=2,width=2,delta=None,sites=[binding.offset]))
            defines[binding.define]=target;expected[binding.offset]=(2,target,2)
            absolute_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,
                target_object=2,target_offset=target,record_width=2))
            continue
        if binding.define in ('SET_MUSIC_CONTROL','GET_MUSIC_CONTROL','FUNCTION_2BA90','FUNCTION_2BAEC'):
            setter=binding.define in ('SET_MUSIC_CONTROL','FUNCTION_2BA90')
            canonical='lot7p_backend_set_music_control_' if setter else 'lot7p_backend_get_music_control_'
            if (binding.kind,binding.symbol,binding.target_source)!=('rel32',canonical,'src/game/audio_backend_dispatch_2b608.asm'):
                raise ValueError('Tick setter must identify the canonical backend interior entry')
            target=(music_backend_control_target(blob,version,name) if setter else
                    music_query_or_error_target(blob,version,name))
            if defines.get(binding.define)!=target-start:
                raise ValueError('Tick setter call does not select the backend')
            relative_targets.append(dict(offset=binding.offset,symbol=binding.symbol,
                target_source=binding.target_source,code_offset=target))
            continue
        if binding.define in FADE_STATE_SYMBOLS:
            symbol,delta=FADE_STATE_SYMBOLS[binding.define]
            group=[b for b in fragment.bindings if b.define==binding.define]
            producer=row['source']=='start_music_fade'
            anchor='src/game/music_fade_tick.asm' if producer else 'src/game/start_music_fade.asm'
            if any((b.kind,b.symbol,b.target_source)!=('abs32',symbol,anchor) for b in group):
                raise ValueError('Fade state requires its canonical producer and symbol')
            if fade_state is None:
                fade_state=(fade_tick_pointer_target(blob,version,name,return_state=True) if producer else
                            fade_state_targets(blob,version,name))
            target,width=fade_state[binding.define]
            if binding.define in defines and defines[binding.define]!=target:
                raise ValueError('Conflicting fade state definition')
            if not any(f['symbol']==binding.define for f in fields):
                fields.append(dict(symbol=binding.define,target=2,width=width,delta=delta,sites=[b.offset for b in group]))
            defines[binding.define]=target;expected[binding.offset]=(2,target,width)
            absolute_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,
                                         target_object=2,target_offset=target,record_width=width))
            continue
        if row.get('source') in ('set_music_control','get_music_control') and binding.define=='MUSIC_DEVICE':
            setter=row['source']=='set_music_control'
            anchor='src/game/get_music_control.asm' if setter else 'src/game/set_music_control.asm'
            if (binding.kind,binding.symbol,binding.target_source)!=('abs32','_lot7p_music_device',anchor):
                raise ValueError('Music wrapper requires the other complete wrapper as device anchor')
            target=(music_query_or_error_target(blob,version,name,return_device=True) if setter else
                    music_backend_control_target(blob,version,name,return_device=True))
            if edition.get('values',{}).get('MUSIC_DEVICE')!=target or (binding.define in defines and defines[binding.define]!=target):
                raise ValueError('Music device differs between independent wrappers')
            fields.append(dict(symbol=binding.define,target=2,width=2,delta=None,sites=[binding.offset]))
            defines[binding.define]=target;expected[binding.offset]=(2,target,2)
            absolute_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=anchor,
                target_object=2,target_offset=target,record_width=2))
            continue
        if row.get('source')=='start_music_fade' and binding.define in ('MUSIC_DEVICE','MUSIC_ERROR'):
            device=binding.define=='MUSIC_DEVICE'
            symbol='_lot7p_music_device' if device else '_lot7p_music_error'
            anchor='src/game/set_music_control.asm' if device else 'src/game/reset_music_error.asm'
            if (binding.kind,binding.symbol,binding.target_source)!=('abs32',symbol,anchor):
                raise ValueError('Fade starter must use its independent music global anchor')
            target=(music_backend_control_target(blob,version,name,return_device=True) if device else
                    music_query_or_error_target(blob,version,name,error=True))
            if edition.get('values',{}).get(binding.define)!=target or (binding.define in defines and defines[binding.define]!=target):
                raise ValueError('Fade starter global differs from independent anchor')
            fields.append(dict(symbol=binding.define,target=2,width=2,delta=None,sites=[binding.offset]))
            defines[binding.define]=target;expected[binding.offset]=(2,target,2)
            absolute_targets.append(dict(offset=binding.offset,symbol=binding.symbol,target_source=anchor,
                target_object=2,target_offset=target,record_width=2))
            continue
        if binding.define == "MUSIC_FADE_TASK":
            group = [item for item in fragment.bindings if item.define == binding.define]
            pointer_anchor = ('src/game/cancel_music_fade.asm' if row['source'] in ('music_fade_tick','start_music_fade') else
                              'src/game/music_fade_tick.asm')
            if any((item.kind, item.symbol, item.target_source) != (
                    'abs32', '_lot7p_music_fade_task', pointer_anchor) for item in group):
                raise ValueError("Fade pointer requires its independent tick anchor")
            if fade_pointer is None:
                fade_pointer = (fade_task_target(blob,version,name) if row['source'] in ('music_fade_tick','start_music_fade') else
                                fade_tick_pointer_target(blob, version, name))
            if (edition.get('values', {}).get(binding.define) != fade_pointer or
                    (binding.define in defines and defines[binding.define] != fade_pointer)):
                raise ValueError("Fade pointer differs from independent tick anchor")
            if not any(field['symbol'] == binding.define for field in fields):
                fields.append(dict(symbol=binding.define, target=2, width=2, delta=None,
                                   sites=[item.offset for item in group]))
            defines[binding.define] = fade_pointer
            expected[binding.offset] = (2, fade_pointer, 2)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                target_source=binding.target_source, target_object=2,
                target_offset=fade_pointer, record_width=2))
            continue
        if (binding.define == "CHARACTER_CLASS_TABLE" or
                (row.get('source')=='runtime_platform_373f0' and binding.define=='STATE_14A0')):
            group = [item for item in fragment.bindings if item.define == binding.define]
            if any((item.kind, item.symbol, item.target_source) != (
                    "abs32", "_lot7p_character_class", "src/game/shared_data.asm") for item in group):
                raise ValueError("Character table requires its canonical symbol and source")
            if character_class_target is None:
                manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text())
                character_class_target = runtime_character_class_target(blob, manifest, version, name)
            target = character_class_target
            if (edition.get("values", {}).get(binding.define) != target or
                    (binding.define in defines and defines[binding.define] != target)):
                raise ValueError("Character-table definition differs from its independent anchor")
            if not any(field["symbol"] == binding.define for field in fields):
                fields.append(dict(symbol=binding.define, target=2, width=2, delta=None,
                                   sites=[item.offset for item in group]))
            defines[binding.define] = target
            expected[binding.offset] = (2, target, 2)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, target_object=2,
                                         target_offset=target, record_width=2))
            continue
        if binding.define in DOS_ERROR_ANCHORS:
            symbol, source = DOS_ERROR_ANCHORS[binding.define]
            if (binding.kind, binding.symbol, binding.target_source) != ("abs32", symbol, source):
                raise ValueError("DOS-error global must use its canonical anchor and symbol")
            if dos_error_globals is None:
                manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text())
                dos_error_globals = runtime_dos_error_targets(blob, manifest, version, name)
            target, width = dos_error_globals[binding.define]
            if (edition.get("values", {}).get(binding.define) != target or
                    (binding.define in defines and defines[binding.define] != target)):
                raise ValueError("DOS-error definition differs from its independent anchor")
            fields.append(dict(symbol=binding.define, target=2, width=width, delta=None,
                               sites=[binding.offset]))
            defines[binding.define] = target
            expected[binding.offset] = (2, target, width)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=source, target_object=2,
                                         target_offset=target, record_width=width))
            continue
        if binding.target_source == "src/game/runtime_file_and_opl_data.asm":
            symbol = {"HANDLE_TABLE_COUNT":"_lot7p_handle_table_count",
                      "HANDLE_FLAGS_POINTER":"_lot7p_handle_flags"}.get(binding.define)
            group = [item for item in fragment.bindings if item.define == binding.define]
            if symbol is None or any((item.kind, item.symbol, item.target_source) !=
                    ("abs32", symbol, "src/game/runtime_file_and_opl_data.asm") for item in group):
                raise ValueError("Handle operands must use their canonical DATA symbol")
            if handle_globals is None:
                manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text())
                handle_globals = runtime_handle_targets(blob, manifest, version, name)
            target, width = handle_globals[binding.define]
            if (edition.get("values", {}).get(binding.define) != target or
                    (binding.define in defines and defines[binding.define] != target)):
                raise ValueError("Handle definition differs from its independent DATA anchor")
            if not any(field["symbol"] == binding.define for field in fields):
                fields.append(dict(symbol=binding.define, target=2, width=width, delta=None,
                                   sites=[item.offset for item in group]))
            defines[binding.define] = target
            expected[binding.offset] = (2, target, width)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, target_object=2,
                                         target_offset=target, record_width=width))
            continue
        if (binding.target_source == "src/game/runtime_initialized_state.asm" and
                binding.define in ("DEFAULT_STREAM_TRANSLATION", "STREAM_LIST", "STATE_F3520",
                                   "STATE_1C84", "STATE_1E8C", "STANDARD_STREAMS", "STANDARD_STREAM_BUFFER_FLAGS")):
            symbol = {"DEFAULT_STREAM_TRANSLATION":"_lot7p_default_stream_translation",
                      "STREAM_LIST":"_lot7p_stream_list",
                      "STATE_F3520":"_lot7p_stream_list",
                      "STATE_1C84":"_lot7p_standard_streams",
                      "STANDARD_STREAMS":"_lot7p_standard_streams",
                      "STANDARD_STREAM_BUFFER_FLAGS":"_lot7p_stderr_buffer_flags",
                      "STATE_1E8C":"_lot7p_standard_streams_end"}[binding.define]
            group = [item for item in fragment.bindings if item.define == binding.define]
            if any((item.kind, item.symbol, item.target_source) != ("abs32", symbol,
                   "src/game/runtime_initialized_state.asm") for item in group):
                raise ValueError("Stream-global operands must use their canonical data symbol")
            if stream_globals is None:
                manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text())
                stream_globals = runtime_stream_global_targets(blob, manifest, version, name)
            target_name = {"STATE_F3520":"STREAM_LIST", "STATE_1C84":"STANDARD_STREAMS",
                           "STATE_1E8C":"STANDARD_STREAMS_END"}.get(binding.define, binding.define)
            if target_name not in stream_globals:
                stream_globals.update(runtime_standard_stream_targets(blob, manifest, version, name))
                if target_name=='STANDARD_STREAM_BUFFER_FLAGS':
                    # Third packed record (stderr), byte 1 of its flags dword.
                    stream_globals[target_name]=(stream_globals['STANDARD_STREAMS'][0]+2*26+13,2)
            target, width = stream_globals[target_name]
            if (edition.get("values", {}).get(binding.define) != target or
                    (binding.define in defines and defines[binding.define] != target)):
                raise ValueError("Stream-global definition differs from its independent anchor")
            if not any(field["symbol"] == binding.define for field in fields):
                fields.append(dict(symbol=binding.define, target=2, width=width, delta=None,
                                   sites=[item.offset for item in group]))
            defines[binding.define] = target
            expected[binding.offset] = (2, target, width)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, target_object=2,
                                         target_offset=target, record_width=width))
            continue
        if binding.target_source == "src/game/runtime_initialized_state.asm":
            if (binding.kind, binding.offset, binding.symbol, binding.define) != (
                    "abs32", 12, "_lot7p_printf_stream", "PRINTF_STREAM"):
                raise ValueError("Unsupported stdout binding")
            manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text())
            target = printf_stream_target(blob, manifest, version, name)
            fields.append(dict(symbol=binding.define, target=2, width=2, delta=None, sites=[12]))
            if (edition.get("values", {}).get(binding.define) != target or
                    (binding.define in defines and defines[binding.define] != target)):
                raise ValueError("Stdout definition differs from source placement")
            defines[binding.define] = target
            expected[12] = (2, target, 2)
            absolute_targets.append(dict(offset=12, symbol=binding.symbol,
                                         target_source=binding.target_source, target_object=2,
                                         target_offset=target, record_width=2))
            continue
        if binding.target_source == "src/game/copy_bytes.asm":
            if (binding.kind != "rel32" or binding.define != "COPY_BYTES" or
                    binding.symbol != "lot7p_copy_bytes_"):
                raise ValueError("Copy call must use its canonical CODE symbol and definition")
            target = copy_bytes_target(blob, version, name)
            if defines.get(binding.define) != target-start:
                raise ValueError("Copy call definition selects a different routine")
            relative_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, code_offset=target))
            continue
        targets = [item for item in ENGINE_HELPER_LAYOUTS
                   if item["source"] == Path(binding.target_source).stem]
        if len(targets) != 1:
            raise ValueError("Unknown or ambiguous mixed external target")
        target_row = targets[0]
        if binding.target_source != f"src/game/{target_row['source']}.asm":
            raise ValueError("Mixed target must use its canonical assembly path")
        editions = [item for item in target_row["editions"]
                    if (item["version"], item["name"]) == (version, name)]
        if len(editions) != 1 or editions[0].get("size", target_row["size"]) <= 0:
            raise ValueError("Missing mixed target edition")
        target_entry = REPLACEMENTS.get(binding.target_source)
        if target_entry and (target_entry["symbol"] != binding.symbol or
                             target_entry.get("kind", "code") != "code" or
                             target_entry.get("le_object", 1) != 1):
            raise ValueError("Mixed target symbol/object does not identify a CODE routine")
        target = (mapping[0] + mapping[3] - 0x40c4 + target_row["offset"] +
                  editions[0].get("offset_delta", 0))
        if not target_entry and MIXED_ASSEMBLY_TARGETS.get(binding.target_source) != binding.symbol:
            raise ValueError("Mixed assembly target must use its canonical external symbol")
        if binding.kind == "abs32":
            if not target_entry:
                raise ValueError("Scanner callback must identify its qualified C routine")
            fields.append(dict(symbol=binding.define, target=1, width=4,
                               delta=target-start, sites=[binding.offset]))
            if binding.define in defines and defines[binding.define] != target:
                raise ValueError("Conflicting mixed callback definition")
            defines[binding.define] = target
            expected[binding.offset] = (1, target, 4)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, target_object=1,
                                         target_offset=target, record_width=4))
        else:
            if defines.get(binding.define) != target-start:
                raise ValueError("Mixed call definition selects a different routine")
            relative_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, code_offset=target))
    if edition.get("fields", row["fields"]) != fields:
        raise ValueError("Mixed callbacks differ from the complete declared LE fields")
    return expected, absolute_targets, relative_targets


def require_expected_intersecting_fixups(pages, start, size, expected, *, unique=False):
    """Every write touching the span must match a declared dword relocation."""
    seen = set()
    for page_index, page in enumerate(pages):
        for source, target, operand, width in page:
            address = page_index*4096 + source
            if address < start+size and address+4 > start:
                if expected.get(address-start) != (target, operand, width):
                    raise ValueError(f"Unexpected LE write intersects C leaf at {address:#x}")
                if unique and address in seen:
                    raise ValueError("Duplicate LE write in mixed C leaf")
                seen.add(address)


def require_canonical_page_fixups(pages,start,size,expected):
    """Require each dword's exact primary and, when crossing, continuation record."""
    projections={}
    for offset,target in expected.items():
        if type(offset) is not int or not 0<=offset<=size-4:
            raise ValueError('Relocation declaration outside complete C span')
        address=start+offset
        for page in range(address//4096,(address+3)//4096+1):
            projections[page,address-page*4096]=target
    seen=set()
    for page_index,page in enumerate(pages):
        for source,target,operand,width in page:
            address=page_index*4096+source
            if address<start+size and address+4>start:
                key=page_index,source
                if key in seen or projections.get(key)!=(target,operand,width):
                    raise ValueError('Noncanonical, duplicate or mismatching C relocation projection')
                seen.add(key)
    if seen!=set(projections):raise ValueError('Missing C relocation primary or continuation record')
    return len(seen)


SCAN_FLOAT_CODE_ANCHORS = {('patched-1994-11-04', 'LAART000.DAT'): [241205,
                                          1021,
                                          '60768764ca9e70513ae90c467d2bf5658fee34d97427fe05f981a8715da9649b',
                                          {916: (2, 4972, 2),
                                           923: (2, 4972, 2),
                                           931: (2, 4976, 2),
                                           1016: (2, 22664, 2)}],
 ('patched-1994-11-04', 'LTART000.DAT'): [209445,
                                          1021,
                                          'dc4564a0aff11e7ba223be3bc8b67286b8a314527358f04b17a2b67530a78399',
                                          {916: (2, 5160, 2),
                                           923: (2, 5160, 2),
                                           931: (2, 5164, 2),
                                           1016: (2, 22884, 2)}],
 ('retail-1.00', 'LAART000.DAT'): [241509,
                                   1021,
                                   'da0b58a3bea4f9a0fb037ce3f3988b8c22b956cc548f5a619060d3b0e8a0c741',
                                   {916: (2, 5548, 2),
                                    923: (2, 5548, 2),
                                    931: (2, 5552, 2),
                                    1016: (2, 14296, 2)}],
 ('retail-1.00', 'LTART000.DAT'): [209477,
                                   1021,
                                   '191f7110eb7ef21a3c926c00af2be1e7aacc03cc59959e98bd7f6868ab45eebf',
                                   {916: (2, 5404, 2),
                                    923: (2, 5404, 2),
                                    931: (2, 5408, 2),
                                    1016: (2, 14184, 2)}]}

def scan_float_call_target(blob,manifest,version,name):
    """Resolve the exact native-double parser entry inside its complete runtime CODE parent."""
    identity=TARGETS.get((version,name));anchor=SCAN_FLOAT_CODE_ANCHORS.get((version,name))
    if blob is None or identity is None or anchor is None or hashlib.sha256(blob).hexdigest()!=identity:
        raise ValueError('Floating parser requires a pinned reference')
    layout,pages,data_at=parse(blob)
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if manifest.get('format')!=1 or len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Floating parser manifest identity differs')
    rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces']
          if manifest['assemblies'][p['assembly']]['source']=='src/game/runtime_float_3af65.asm']
    if len(rows)!=1:raise ValueError('Floating parser requires one complete runtime parent')
    piece,entry=rows[0];start,size,digest,fixups=anchor
    if (size!=1021 or piece['start']!=0 or piece['size']!=size or entry['size']!=size
            or not 0<=start<=min(layout.code_size,len(blob)-data_at)-size
            or piece['offset']!=data_at+start or hashlib.sha256(blob[data_at+start:data_at+start+size]).hexdigest()!=digest):
        raise ValueError('Complete floating parser CODE parent differs')
    require_canonical_page_fixups(pages,start,size,fixups)
    target=start+589
    if blob[data_at+target:data_at+target+14]!=bytes.fromhex('535156575589e583ec28528945f4'):
        raise ValueError('Floating parser entry prologue differs')
    return target


def scan_float_relative_target(fragment,binding,row,defines,start,blob,manifest,version,name):
    from omf_leaf import SCAN_FLOAT_BINDING,SCAN_FLOAT_TEMPLATE
    if (row.get('source')!='scan_floating_argument' or fragment.data!=SCAN_FLOAT_TEMPLATE
            or fragment.bindings!=(SCAN_FLOAT_BINDING,) or binding!=SCAN_FLOAT_BINDING):
        raise ValueError('Wrong complete floating-input wrapper role')
    target=scan_float_call_target(blob,manifest,version,name)
    if defines.get(binding.define)!=target-start:
        raise ValueError('Floating-input call selects a different parser entry')
    actual=start+binding.offset+4+int.from_bytes(fragment.bind(defines)[binding.offset:binding.offset+4],'little',signed=True)
    if actual!=target:raise ValueError('Bound floating parser call differs')
    return dict(offset=binding.offset,symbol=binding.symbol,target_source=binding.target_source,
                code_offset=target,interior_offset=589)


def close_streams_entry_context(blob,manifest,version,name,mapping,helper_start):
    """Preserve both original ASM entry thunks around the complete shared C helper."""
    identity=TARGETS.get((version,name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest()!=identity:
        raise ValueError('Shared close context requires a pinned reference')
    old=[r for r in ENGINE_HELPER_LAYOUTS if r['source']=='close_runtime_streams']
    if len(old)!=1 or old[0]['size']!=70:raise ValueError('Missing complete original close context')
    editions=[e for e in old[0]['editions'] if (e['version'],e['name'])==(version,name)]
    if len(editions)!=1:raise ValueError('Missing original close-context edition')
    start=mapping[0]+mapping[3]-0x40c4+old[0]['offset']+editions[0].get('offset_delta',0)
    layout,pages,data_at=parse(blob)
    if helper_start!=start+9 or not 0<=start<=min(layout.code_size,len(blob)-data_at)-70:
        raise ValueError('Shared close helper does not start at original context+9')
    if blob[data_at+start:data_at+start+9]!=bytes.fromhex('31c0eb05b805000000'):
        raise ValueError('Original close entries or arguments differ')
    require_no_intersecting_fixups(pages,start,9)
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if manifest.get('format')!=1 or len(images)!=1 or images[0]['sha256']!=identity or images[0]['size']!=len(blob):
        raise ValueError('Shared close context manifest identity differs')
    for source,size,at in [('src/game/close_runtime_streams_entries.asm',9,start),('src/game/close_runtime_streams_body.asm',61,helper_start)]:
        rows=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(rows)!=1:raise ValueError('Shared close context needs one prefix and one helper placement')
        piece,entry=rows[0]
        if piece['start']!=0 or piece['size']!=size or entry['size']!=size or piece['offset']!=data_at+at:
            raise ValueError('Shared close context placement is sliced or not contiguous')
    return dict(code_offset=start,size=70,assembly_prefix_bytes=9,c_helper_bytes=61,entry_offsets=[0,4],helper_offset=9)


FORMAT_PARSER_SOURCES=('src/game/shared_library_2df93.asm','src/game/shared_library_2e08d.asm')

def format_parser_module_context(blob,manifest,version,name):
    """Validate both compiler-bounded parsers and their one shared RET together."""
    if hashlib.sha256(blob).hexdigest()!=TARGETS.get((version,name)):
        raise ValueError('Unpinned format parser reference')
    if manifest.get('format')!=1:raise ValueError('Unsupported format parser manifest')
    images=[im for im in manifest['images'] if (im['version'],im['program'])==(version,name)]
    if len(images)!=1 or images[0]['sha256']!=TARGETS[version,name] or images[0]['size']!=len(blob):
        raise ValueError('Wrong unique format parser image')
    layout,pages,data_at=parse(blob);placements=[]
    for source,size in zip(FORMAT_PARSER_SOURCES,(250,70)):
        matches=[(p,manifest['assemblies'][p['assembly']]) for p in images[0]['pieces'] if manifest['assemblies'][p['assembly']]['source']==source]
        if len(matches)!=1:raise ValueError('Wrong unique complete format parser placement')
        piece,assembly=matches[0]
        if piece['start']!=0 or piece['size']!=size or assembly['size']!=size:
            raise ValueError('Sliced format parser procedure')
        if not data_at<=piece['offset']<=data_at+layout.code_size-size:
            raise ValueError('Format parser outside CODE')
        rows=[r for r in ENGINE_HELPER_LAYOUTS if r['source']==Path(source).stem]
        if len(rows)!=1 or rows[0]['size']!=size or rows[0]['fields']:
            raise ValueError('Wrong complete format parser layout')
        row=rows[0];editions=[e for e in row['editions'] if (e['version'],e['name'])==(version,name)]
        if len(editions)!=1 or editions[0].get('size',size)!=size or editions[0].get('fields'):
            raise ValueError('Wrong format parser edition')
        calls={'FUNCTION_2E08D':250} if size==250 else {'FUNCTION_2E08C':-1}
        if editions[0]['calls']!=calls:raise ValueError('Wrong format parser call/shared-return declaration')
        mapping=MAP_LOAD_LAYOUT[version,name]
        expected=mapping[0]+mapping[3]-0x40c4+row['offset']+editions[0].get('offset_delta',0)
        if piece['offset']-data_at!=expected:raise ValueError('Format parser manifest/layout disagree')
        placements.append(piece['offset'])
    first,second=placements
    if second!=first+250 or blob[first:first+320]!=FORMAT_PARSER_MODULE_TEMPLATE:
        raise ValueError('Format parser module/shared RET differs')
    require_no_intersecting_fixups(pages,first-data_at,320)
    return dict(code_offset=first-data_at,size=320,procedure_offsets=[0,250],procedure_sizes=[250,70],shared_return_offset=249,internal_call_operand=16)


def qualify(reference, replacements):
    results = []
    for assembly, fragment in replacements.items():
        if REPLACEMENTS[assembly].get("le_object", 1) == 2:
            manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text(encoding="utf-8"))
            results.extend(qualify_data_object(reference, assembly, fragment, manifest))
            continue
        if REPLACEMENTS[assembly].get("le_object", 1) != 1:
            raise ValueError("Unsupported C leaf LE object")
        matches = [item for item in ENGINE_HELPER_LAYOUTS if item["source"] == Path(assembly).stem]
        if len(matches) != 1:
            raise ValueError(f"Expected one qualified helper layout for {assembly}")
        row = matches[0]
        if row['source'] in PORT_READER_SIZES:require_port_reader_editions(row)
        if row['source'] in CALLBACK_SETTER_SOURCES:require_callback_setter_editions(row)
        if row['source']=='fx_operation_10':require_fx10_editions(row)
        if row['source'] in ('voice_support_35c70','voice_support_35c94'):require_voice_config_editions(row)
        if row['source'] in ('available_stack_bytes','voice_operation_30140'):require_runtime_small_editions(row)
        if row['source'] in ('voice_support_35be8','voice_support_35bfb'):require_voice_critical_editions(row)
        if row['source']=='fx_operation_12':require_fx12_editions(row)
        if row['source']=='fx_operation_01':require_fx01_editions(row)
        if row['source']=='fx_operation_09':require_fx09_editions(row)
        if row['source']=='fx_operation_04':require_fx04_editions(row)
        if row['source']=='fx_operation_05':require_fx05_editions(row)
        if row['source']=='fx_operation_11':require_fx11_editions(row)
        if (row["fields"] and not isinstance(fragment, (Abs32Fragment, Mixed32Fragment))) or row["size"] not in (0, len(fragment)):
            raise ValueError("C leaf must cover a complete declared span without relocations")
        for edition in row["editions"]:
            if edition.get("size", row["size"]) == 0:
                # An absent release variant contributes no code or qualification.
                if edition.get("fields"):
                    raise ValueError("Absent C leaf variant cannot declare relocation fields")
                continue
            version, name = edition["version"], edition["name"]
            blob = (Path(reference) / version / name).read_bytes()
            if hashlib.sha256(blob).hexdigest() != TARGETS[version, name]:
                raise ValueError(f"Unpinned reference: {version}/{name}")
            _, pages, data_at = parse(blob)
            mapping = MAP_LOAD_LAYOUT[version, name]
            start = mapping[0] + mapping[3] - 0x40c4 + row["offset"] + edition.get("offset_delta", 0)
            defines = dict(edition["calls"], CODE_BASE=start)
            defines.update(edition.get("defines", {}))
            expected_fixups, absolute_targets, mixed_relative_targets = {}, [], []
            if row['source'] in CALLBACK_SETTER_SOURCES:qualify_callback_setter(fragment,row,edition,start,version,name,blob)
            if row['source'] in PORT_READER_SIZES:qualify_port_reader(fragment,row,edition,start,version,name,blob)
            if isinstance(fragment, Abs32Fragment):
                expected_fixups, absolute_targets = absolute_leaf_targets(
                    fragment, row, edition, mapping, start, version, name, defines, blob)
            elif isinstance(fragment, Mixed32Fragment):
                expected_fixups, absolute_targets, mixed_relative_targets = mixed_leaf_targets(
                    fragment, row, edition, mapping, start, version, name, defines, blob)
            code = bind_replacement(fragment, defines)
            if (edition.get("fields") and not isinstance(fragment, (Abs32Fragment, Mixed32Fragment))) or edition.get("size", row["size"]) != len(code):
                raise ValueError("Edition-specific C leaf layout is unsupported")
            if blob[data_at+start:data_at+start+len(code)] != code:
                raise ValueError(f"{version}/{name}: C code differs at {start:#x}")
            compare_fixups(pages, start, len(code), expected_fixups, f"{version}/{name} C leaf")
            if row['source'] in ('music_runtime_error_message','initialize_runtime_callbacks','shared_library_2dc8e','shared_library_2dc62','voice_support_35be8','voice_support_35bfb','available_stack_bytes','voice_operation_30140','voice_support_35c70','voice_support_35c94','fx_operation_01','set_voice_callback','set_voice_callback_alternate','read_port_byte','voice_support_35c58'):
                physical_fixups=require_canonical_page_fixups(pages,start,len(code),expected_fixups)
            else:
                require_expected_intersecting_fixups(pages, start, len(code), expected_fixups,
                                                     unique=isinstance(fragment, (Mixed32Fragment, Abs32Fragment)))
            relative_targets = mixed_relative_targets
            if isinstance(fragment, Rel32Fragment):
                for binding in fragment.bindings:
                    if row['source']=='scan_floating_argument':
                        manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
                        relative_targets.append(scan_float_relative_target(fragment,binding,row,defines,start,blob,manifest,version,name))
                        continue
                    targets = [item for item in ENGINE_HELPER_LAYOUTS
                               if item["source"] == Path(binding.target_source).stem]
                    if len(targets) != 1:
                        raise ValueError("Unknown or ambiguous C relative target")
                    target_row = targets[0]
                    if binding.target_source != f"src/game/{target_row['source']}.asm":
                        raise ValueError("Relative target must use its canonical assembly path")
                    target_edition = next(item for item in target_row["editions"]
                                          if (item["version"], item["name"]) == (version, name))
                    target = (mapping[0] + mapping[3] - 0x40c4 + target_row["offset"]
                              + target_edition.get("offset_delta", 0))
                    target_entry = REPLACEMENTS.get(binding.target_source)
                    if target_entry and (target_entry["symbol"] != binding.symbol or
                                         target_entry.get("kind", "code") != "code" or
                                         target_entry.get("le_object", 1) != 1):
                        raise ValueError("C symbol binding does not identify the declared CODE target")
                    actual = start + binding.offset+4 + int.from_bytes(
                        code[binding.offset:binding.offset+4], "little", signed=True)
                    if actual != target:
                        raise ValueError("Bound C relative branch selects a different routine")
                    relative_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                                 target_source=binding.target_source, code_offset=target))
            results.append(dict(source=assembly, version=version, program=name,
                                code_offset=start, file_offset=data_at+start,
                                size=len(code), kind=REPLACEMENTS[assembly].get("kind", "code"),
                                sha256=hashlib.sha256(code).hexdigest(),
                                omf_rel32_targets=relative_targets, omf_abs32_targets=absolute_targets,
                                le_fixups=[dict(offset=offset, target_object=target[0],
                                                target_offset=target[1], record_width=target[2])
                                           for offset, target in sorted(expected_fixups.items())]))
            if row['source'] in ('music_runtime_error_message','initialize_runtime_callbacks','shared_library_2dc8e','shared_library_2dc62','voice_support_35be8','voice_support_35bfb','available_stack_bytes','voice_operation_30140','voice_support_35c70','voice_support_35c94','fx_operation_01','set_voice_callback','set_voice_callback_alternate','read_port_byte','voice_support_35c58'):
                results[-1]['le_physical_fixup_records']=physical_fixups
            if row['source'] in CALLBACK_SETTER_SOURCES:
                results[-1]['inline_assembly_instruction_bytes']=7
                results[-1]['c_instruction_bytes']=33
            if row['source'] in PORT_READER_SIZES:
                results[-1]['inline_assembly_instruction_bytes']=len(code)-5
                results[-1]['c_instruction_bytes']=5
            if assembly in FORMAT_PARSER_SOURCES:
                manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
                results[-1]['full_module_context']=format_parser_module_context(blob,manifest,version,name)
            if row['source']=='close_runtime_streams_body':
                manifest=json.loads(Path(__file__).with_name('game_build_manifest.json').read_text())
                results[-1]['full_entry_context']=close_streams_entry_context(blob,manifest,version,name,mapping,start)
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("work", type=Path, help="fresh scratch directory retaining compiler evidence")
    parser.add_argument("--wcc386", type=Path, required=True)
    parser.add_argument("--wcc386-901", type=Path, help="pinned Watcom 9.01 compiler frontend for string leaves")
    parser.add_argument("--wcc386-95b", type=Path, help="optional pinned Watcom 9.5b profile compiler")
    parser.add_argument("--dosbox", type=Path, required=True)
    args = parser.parse_args()
    args.work.mkdir(parents=True, exist_ok=False)
    replacements = compile_replacements(args.wcc386, args.dosbox, args.work,
                                        wcc386_95b=args.wcc386_95b, wcc386_901=args.wcc386_901)
    results = qualify(args.reference, replacements)
    (args.work / "qualification.json").write_text(json.dumps(results, indent=2)+"\n",
                                                encoding="utf-8", newline="\n")
    for result in results:
        if result.get('inline_assembly_instruction_bytes'):
            print(f"{result['version']}/{result['program']}: {result['c_instruction_bytes']} C instruction bytes, "
                  f"{result['inline_assembly_instruction_bytes']} inline assembly bytes, {len(result['le_fixups'])} LE fixups")
        else:
            print(f"{result['version']}/{result['program']}: {result['size']} exact C "
                  f"{result['kind']} bytes, {len(result['le_fixups'])} LE fixups")


if __name__ == "__main__":
    main()
