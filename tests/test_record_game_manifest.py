from pathlib import Path
import sys
import unittest

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from record_game_build_manifest import SourceBytes,assemble_with_provenance,append_source_piece

PREFIX=bytes.fromhex('31c0eb05b805000000')
DEFINES=('-DFUNCTION_25284=-100','-DCODE_BASE=1000','-DSTANDARD_STREAMS=2000','-DSTREAM_LIST=3000')

class ManifestProvenanceTests(unittest.TestCase):
    def assemble(self,defines=DEFINES,prefix=PREFIX,body=b'B'*61,original=None):
        self.registered=[];self.invocations=[];ids={}
        def original_assemble(nasm,directory,name,*values):
            self.invocations.append((name,values))
            if name=='game/close_runtime_streams':return prefix+body if original is None else original
            if name=='game/close_runtime_streams_entries':return prefix
            if name=='game/close_runtime_streams_body':return body
            return b'ordinary'
        def register(name,values,code):
            key=name,values
            if key not in ids:ids[key]=len(ids);self.registered.append(key)
            return SourceBytes(code,[dict(assembly=ids[key],start=0,size=len(code))])
        return assemble_with_provenance(None,None,'game/close_runtime_streams',defines,original_assemble,register)
    def test_full_context_has_only_prefix_and_helper_provenance(self):
        result=self.assemble()
        self.assertEqual(result,PREFIX+b'B'*61)
        self.assertEqual(result.parts,[dict(assembly=0,start=0,size=9),dict(assembly=1,start=0,size=61)])
        self.assertEqual(self.registered,[('game/close_runtime_streams_entries',DEFINES),('game/close_runtime_streams_body',('-DFUNCTION_25284=-109','-DCODE_BASE=1009','-DSTANDARD_STREAMS=2000','-DSTREAM_LIST=3000'))])
        old_call=-100+1000;helper_call=-109+1009;self.assertEqual(old_call,helper_call)
    def test_bad_composition_cannot_be_recorded_as_original(self):
        for kwargs in ({'prefix':PREFIX[:-1]},{'body':b'B'*60},{'original':PREFIX+b'C'*61}):
            with self.subTest(kwargs=kwargs),self.assertRaises(ValueError):self.assemble(**kwargs)
    def test_shifted_call_and_entry_definitions_must_be_unique(self):
        for values in (DEFINES[1:],DEFINES[:1]+DEFINES[2:],DEFINES+('-DCODE_BASE=1000',),DEFINES+('-DFUNCTION_25284=-100',)):
            with self.assertRaises(ValueError):self.assemble(defines=values)
    def test_slicing_combined_context_retains_complete_body_provenance(self):
        result=self.assemble()
        self.assertEqual(result[9:].parts,[dict(assembly=1,start=0,size=61)])
        self.assertEqual(result[:9].parts,[dict(assembly=0,start=0,size=9)])
        self.assertEqual(result[8:11].parts,[dict(assembly=0,start=8,size=1),dict(assembly=1,start=0,size=2)])
    def test_repeated_comparison_deduplicates_exact_provenance_only(self):
        pieces=[];part=dict(assembly=1,start=0,size=61)
        append_source_piece(pieces,part,137);append_source_piece(pieces,part,137)
        self.assertEqual(pieces,[dict(part,offset=137)])
        append_source_piece(pieces,dict(assembly=2,start=0,size=61),137)
        append_source_piece(pieces,part,138)
        self.assertEqual(len(pieces),3)

if __name__=='__main__':unittest.main()
