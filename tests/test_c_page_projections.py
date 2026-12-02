"""A crossing dword needs exactly its two canonical adjacent-page projections."""
import copy,sys,unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from qualify_c import require_canonical_page_fixups

def fixture(address=4095):
    pages=[[],[],[]]
    for page in range(address//4096,(address+3)//4096+1):pages[page].append((address-page*4096,2,4200,2))
    return pages,{address-4080:(2,4200,2)}

class CanonicalPageProjectionTests(unittest.TestCase):
    def call(self,pages,expected):return require_canonical_page_fixups(pages,4080,32,expected)
    def test_all_four_boundary_offsets_and_exact_projection_counts(self):
        for address in range(4092,4096):
            pages,expected=fixture(address)
            self.assertEqual(self.call(pages,expected),1 if address==4092 else 2)
        self.assertEqual(self.call([[],[],[]],{}),0)
    def test_missing_primary_or_continuation_rejected(self):
        for page in (0,1):
            pages,expected=fixture();pages[page]=[]
            with self.assertRaises(ValueError):self.call(pages,expected)
    def test_duplicate_in_either_page_rejected(self):
        for page in (0,1):
            pages,expected=fixture();pages[page]*=2
            with self.assertRaises(ValueError):self.call(pages,expected)
    def test_mismatching_source_target_addend_or_record_width_rejected(self):
        for page in (0,1):
            for column in range(4):
                pages,expected=fixture();row=list(pages[page][0]);row[column]+=1;pages[page][0]=tuple(row)
                with self.assertRaises(ValueError):self.call(pages,expected)
    def test_noncanonical_page_projection_rejected(self):
        pages,expected=fixture();pages[2].append((-4097,2,4200,2))
        with self.assertRaises(ValueError):self.call(pages,expected)
        pages,expected=fixture(4092);pages[1].append((-4,2,4200,2))
        with self.assertRaises(ValueError):self.call(pages,expected)
    def test_partial_intersections_and_out_of_span_declarations_rejected(self):
        for address in (4077,4078,4079,4109,4110,4111):
            pages,expected=fixture();pages[address//4096].append((address%4096,2,4200,2))
            with self.assertRaises(ValueError):self.call(pages,expected)
        for offset in (-1,29):
            pages,expected=fixture();expected[offset]=(2,4200,2)
            with self.assertRaises(ValueError):self.call(pages,expected)
