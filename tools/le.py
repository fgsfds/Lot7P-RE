"""Parse and serialize the two-object, uncompressed LE layout used by Lot7P."""

from dataclasses import dataclass
from struct import pack, unpack_from

PAGE_SIZE = 4096
LE_OFFSET = 0x28B8
HEADER_SIZE = 0xC4


@dataclass(frozen=True)
class Layout:
    code_size: int
    code_pages: int
    data_size: int
    data_pages: int
    final_page_size: int
    entry: int
    module_name: bytes


def parse(blob):
    if blob[:2] != b"MZ" or unpack_from("<I", blob, 0x3C)[0] != LE_OFFSET:
        raise ValueError("Unexpected DOS header")
    if blob[LE_OFFSET:LE_OFFSET + 4] != b"LE\0\0":
        raise ValueError("Expected a little-endian LE executable")

    def field(offset):
        return unpack_from("<I", blob, LE_OFFSET + offset)[0]

    if field(0x44) != 2 or field(0x28) != PAGE_SIZE:
        raise ValueError("Expected two objects and 4 KiB pages")
    table = LE_OFFSET + field(0x40)
    code_size, _, _, _, code_pages, _ = unpack_from("<6I", blob, table)
    data_size, _, _, _, data_pages, _ = unpack_from("<6I", blob, table + 24)
    label = LE_OFFSET + field(0x58)
    layout = Layout(code_size, code_pages, data_size, data_pages,
                    field(0x2C), field(0x1C), blob[label + 1:label + 1 + blob[label]])
    pages = []
    offsets = LE_OFFSET + field(0x68)
    records = LE_OFFSET + field(0x6C)
    for index in range(field(0x14)):
        start, end = unpack_from("<II", blob, offsets + index * 4)
        cursor = records + start
        page = []
        while cursor < records + end:
            kind, flags, source, target = unpack_from("<BBhB", blob, cursor)
            if kind != 7 or flags not in (0, 16) or target not in (1, 2):
                raise ValueError(f"Unsupported fixup at file offset {cursor:#x}")
            width = 4 if flags else 2
            operand = int.from_bytes(blob[cursor + 5:cursor + 5 + width], "little")
            page.append((source, target, operand, width))
            cursor += 5 + width
        if cursor != records + end:
            raise ValueError(f"Misaligned fixup table at page {index + 1}")
        pages.append(page)
    return layout, pages, field(0x80)


def serialize_loader(layout, pages):
    """Emit the LE header through the final loader padding, excluding the DOS stub."""
    page_count = layout.code_pages + layout.data_pages
    if len(pages) != page_count:
        raise ValueError("Wrong number of relocation pages")
    objects = pack("<12I",
                   layout.code_size, 0x10000, 0x2005, 1, layout.code_pages, 0,
                   layout.data_size, 0x50000, 0x2003, layout.code_pages + 1,
                   layout.data_pages, 0)
    page_map = b"".join(pack(">I", index << 8) for index in range(1, page_count + 1))
    names = bytes((len(layout.module_name),)) + layout.module_name + bytes(4)
    names_at = HEADER_SIZE + len(objects) + len(page_map)
    pages_at = names_at + len(names)
    records = bytearray()
    offsets = [0]
    for page in pages:
        for source, target, operand, width in page:
            records.extend(pack("<BBhB", 7, 16 if width == 4 else 0, source, target))
            records.extend(operand.to_bytes(width, "little"))
        offsets.append(len(records))

    page_offsets = pack(f"<{len(offsets)}I", *offsets)
    records_at = pages_at + len(page_offsets)
    imports_at = records_at + len(records)
    end = imports_at + 1
    # WLINK aligns past the import-name terminator to a 512-byte boundary.
    data_at = (LE_OFFSET + end + 511) & ~511
    fields = {
        0: 0x454C, 8: 0x10002, 0x10: 0x200, 0x14: page_count,
        0x18: 1, 0x1C: layout.entry, 0x20: 2, 0x24: layout.data_size,
        0x28: PAGE_SIZE, 0x2C: layout.final_page_size, 0x30: end - pages_at,
        0x38: end - HEADER_SIZE, 0x40: HEADER_SIZE, 0x44: 2,
        0x48: HEADER_SIZE + len(objects), 0x50: names_at, 0x58: names_at,
        0x5C: pages_at - 1, 0x68: pages_at, 0x6C: records_at,
        0x70: imports_at, 0x78: imports_at, 0x80: data_at, 0x94: 2,
    }
    header = bytearray(HEADER_SIZE)
    for offset, value in fields.items():
        header[offset:offset + 4] = pack("<I", value)
    loader = bytes(header) + objects + page_map + names + page_offsets + records + b"\0"
    return loader + bytes(data_at - LE_OFFSET - len(loader))
