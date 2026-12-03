"""Strict OMF32 CODE/DATA leaves and qualified external binding forms."""

from dataclasses import dataclass

import re

DATA_LEAF_LIMIT = 1 << 20


@dataclass(frozen=True)
class Rel32Binding:
    offset: int
    symbol: str
    define: str
    target_source: str


def rel32_bindings(records):
    if not isinstance(records, list):
        raise ValueError("Relative declarations must be a list")
    result = []
    for record in records:
        if not isinstance(record, dict) or set(record) != {"offset", "symbol", "define", "target_source"}:
            raise ValueError("Unexpected rel32 declaration fields")
        binding = Rel32Binding(**record)
        if (type(binding.offset) is not int or binding.offset < 0 or
                not isinstance(binding.symbol, str) or not binding.symbol or
                not isinstance(binding.define, str) or
                not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", binding.define) or
                not isinstance(binding.target_source, str) or not binding.target_source):
            raise ValueError("Invalid rel32 declaration")
        result.append(binding)
    result.sort(key=lambda item: item.offset)
    if not result or any(a.offset+4 > b.offset for a, b in zip(result, result[1:])):
        raise ValueError("Missing or overlapping rel32 declarations")
    return tuple(result)


@dataclass(frozen=True)
class Rel32Fragment:
    data: bytes
    bindings: tuple

    def __len__(self):
        return len(self.data)

    def bind(self, defines):
        """NASM call definitions are target offsets relative to the fragment."""
        code = bytearray(self.data)
        for binding in self.bindings:
            if type(binding.offset) is not int or binding.offset < 0 or binding.offset+4 > len(code):
                raise ValueError("Relative operand lies outside the fragment")
            if isinstance(defines, dict):
                target = defines.get(binding.define)
                if type(target) is not int:
                    raise ValueError(f"Missing integer binding {binding.define}")
            else:
                prefix = "-D"+binding.define+"="
                values = [value[len(prefix):] for value in defines if value.startswith(prefix)]
                if len(values) != 1:
                    raise ValueError(f"Missing or ambiguous binding {binding.define}")
                target = int(values[0], 0)
            displacement = target - (binding.offset+4)
            if not -(1 << 31) <= displacement < (1 << 31):
                raise ValueError("Relative target is outside signed 32-bit reach")
            code[binding.offset:binding.offset+4] = displacement.to_bytes(4, "little", signed=True)
        return bytes(code)


@dataclass(frozen=True)
class Abs32Binding:
    offset: int
    symbol: str
    define: str
    target_source: str


def abs32_bindings(records):
    bindings = tuple(Abs32Binding(item.offset, item.symbol, item.define, item.target_source)
                     for item in rel32_bindings(records))
    if any(b.symbol in ('_lot7p_stack_bottom','_lot7p_voice_runtime_flag_1') or b.define in ('STACK_BOTTOM','VOICE_RUNTIME_FLAG_1') for b in bindings):
        if bindings not in (STACK_DISTANCE_BINDINGS,VOICE_FLAG_BINDINGS):raise ValueError('Wrong runtime small-leaf declarations')
        return bindings
    if any(b.symbol in ('_lot7p_voice_state','_lot7p_voice_critical_depth') or b.define in ('STATE_332C','VOICE_CRITICAL_DEPTH') for b in bindings):
        if bindings not in (VOICE_RESET_BINDINGS,VOICE_INCREMENT_BINDINGS):raise ValueError('Wrong voice critical-state declarations')
        return bindings
    if len(bindings)==6:
        if bindings!=EXIT_REGISTER_BINDINGS:raise ValueError("Wrong exit-registration declarations")
        return bindings
    if len(bindings)==4:
        if bindings!=RUNTIME_CALLBACK_INIT_BINDINGS:raise ValueError("Wrong runtime callback initializer declarations")
        return bindings
    if len(bindings)==3:
        if bindings not in (HEAP_TAIL_BINDINGS,EXIT_DISPATCH_BINDINGS):raise ValueError('Wrong canonical three-operand absolute declarations')
        return bindings
    if len(bindings)==1 and bindings[0].offset==1:
        if bindings!=(ERRNO_ADDRESS_BINDING,):raise ValueError('Wrong errno address declaration')
        return bindings
    if len(bindings) != 1 or bindings[0].offset not in (2, 36):
        raise ValueError("Only the observed fade-pointer and digit-table absolute operands are qualified")
    return bindings


@dataclass(frozen=True)
class Abs32Fragment:
    data: bytes
    bindings: tuple

    def __len__(self):
        return len(self.data)

    def bind(self, defines):
        code = bytearray(self.data)
        for binding in self.bindings:
            if type(binding.offset) is not int or binding.offset < 0 or binding.offset+4 > len(code):
                raise ValueError("Absolute operand lies outside the fragment")
            if isinstance(defines, dict):
                target = defines.get(binding.define)
                if type(target) is not int:
                    raise ValueError(f"Missing integer binding {binding.define}")
            else:
                prefix = "-D"+binding.define+"="
                values = [value[len(prefix):] for value in defines if value.startswith(prefix)]
                if len(values) != 1:
                    raise ValueError(f"Missing or ambiguous binding {binding.define}")
                target = int(values[0], 0)
            if not 0 <= target < (1 << 32):
                raise ValueError("Absolute target is outside unsigned 32-bit reach")
            code[binding.offset:binding.offset+4] = target.to_bytes(4, "little")
        return bytes(code)


@dataclass(frozen=True)
class Mixed32Binding:
    kind: str
    offset: int
    symbol: str
    define: str
    target_source: str
    symbol_addend: int = 0


def mixed32_bindings(records):
    required={'kind','offset','symbol','define','target_source'}
    if (isinstance(records,list) and len(records)==11 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records]==[b.offset for b in MUSIC_CONFIG2_BINDINGS]):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings!=MUSIC_CONFIG2_BINDINGS:raise ValueError('Wrong music callback installer declarations')
        return bindings
    if (isinstance(records,list) and len(records)==15 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records]==[b.offset for b in MUSIC_CONFIG1_BINDINGS]):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings!=MUSIC_CONFIG1_BINDINGS:raise ValueError('Wrong optional music installer declarations')
        return bindings
    if (isinstance(records,list) and len(records)==2 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records]==[10,15]):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings!=MUSIC_REGISTER_BINDINGS:raise ValueError('Wrong music callback registration declarations')
        return bindings
    if (isinstance(records,list) and len(records)==6 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records]==[b.offset for b in FX03_BINDINGS]):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings!=FX03_BINDINGS:raise ValueError('Wrong FX03 declarations')
        return bindings
    if (isinstance(records,list) and len(records)==5 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records]==[b.offset for b in FX10_BINDINGS]):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings!=FX10_BINDINGS:raise ValueError('Wrong FX10 declarations')
        return bindings
    if (isinstance(records,list) and len(records)==6 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records]==[b.offset for b in FX12_BINDINGS]):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings!=FX12_BINDINGS:raise ValueError('Wrong FX12 declarations')
        return bindings
    if (isinstance(records,list) and len(records)==10 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records]==[b.offset for b in FX11_BINDINGS]):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings!=FX11_BINDINGS:raise ValueError('Wrong FX11 declarations')
        return bindings
    if (isinstance(records,list) and len(records)==6 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records]==[b.offset for b in FX05_BINDINGS]):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings!=FX05_BINDINGS:raise ValueError('Wrong FX05 declarations')
        return bindings
    if (isinstance(records,list) and len(records)==8 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records]==[b.offset for b in FX04_BINDINGS]):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings!=FX04_BINDINGS:raise ValueError('Wrong FX04 declarations')
        return bindings
    if (isinstance(records,list) and len(records)==7 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records]==[b.offset for b in FX09_BINDINGS]):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings!=FX09_BINDINGS:raise ValueError('Wrong FX09 declarations')
        return bindings
    if (isinstance(records,list) and len(records)==2 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records] in ([6,22],[6,25])):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings not in (VOICE_CONFIG_FIRST_BINDINGS,VOICE_CONFIG_SECOND_BINDINGS):raise ValueError('Wrong voice configuration declarations')
        return bindings
    if (isinstance(records,list) and len(records)==7 and all(isinstance(item,dict) and set(item)==required for item in records)
            and [item['offset'] for item in records]==[b.offset for b in FX01_BINDINGS]):
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if any(type(item['offset']) is not int for item in records) or bindings!=FX01_BINDINGS:raise ValueError('Wrong FX01 declarations')
        return bindings
    installer_form=(isinstance(records,list) and len(records)==4 and
        all(isinstance(item,dict) and set(item)==required|{'symbol_addend'} and
            type(item['offset']) is int and type(item['symbol_addend']) is int for item in records))
    if installer_form:
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if bindings not in VOICE_INSTALLER_BINDINGS.values():raise ValueError('Wrong voice installer declarations')
        return bindings
    callback_form=(isinstance(records,list) and len(records)==2 and
        all(isinstance(item,dict) and set(item)==required|{'symbol_addend'} and
            type(item['offset']) is int and type(item['symbol_addend']) is int for item in records))
    if callback_form:
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if bindings not in VOICE_CALLBACK_WRAPPER_BINDINGS.values():raise ValueError('Wrong callback wrapper declarations')
        return bindings
    voice_form=(isinstance(records,list) and len(records)==13 and
        all(isinstance(item,dict) and set(item)==required|{'symbol_addend'} and
            type(item['offset']) is int and type(item['symbol_addend']) is int
            for item in records))
    if voice_form:
        bindings=tuple(Mixed32Binding(**item) for item in records)
        if bindings!=VOICE_INIT_BINDINGS:raise ValueError('Wrong voice initializer declarations')
        return bindings
    addend_form=(isinstance(records,list) and len(records)==1 and isinstance(records[0],dict)
        and set(records[0])==required|{'symbol_addend'} and records[0]['kind']=='abs32'
        and type(records[0]['offset']) is int and records[0]['offset']==18
        and type(records[0]['symbol_addend']) is int and records[0]['symbol_addend']==6)
    if not isinstance(records,list) or any(not isinstance(item,dict) or
            set(item)!=(required|{'symbol_addend'} if addend_form else required) for item in records):
        raise ValueError('Mixed bindings require explicit qualified external declaration fields')
    base=rel32_bindings([{key:value for key,value in item.items() if key not in ('kind','symbol_addend')}
                         for item in records])
    kinds={item['offset']:item['kind'] for item in records}
    bindings=tuple(Mixed32Binding(kinds[item.offset],item.offset,item.symbol,item.define,
                   item.target_source,6 if addend_form else 0) for item in base)
    if addend_form:
        return bindings
    operands = [(item.kind, item.offset) for item in bindings]
    if operands==[(b.kind,b.offset) for b in CLOSE_STREAMS_BODY_BINDINGS]:
        if bindings!=CLOSE_STREAMS_BODY_BINDINGS:raise ValueError("Wrong shared close-helper declarations")
        return bindings
    if operands==[(b.kind,b.offset) for b in STANDARD_INIT_BINDINGS]:
        if bindings!=STANDARD_INIT_BINDINGS:raise ValueError("Wrong standard-stream initializer declarations")
        return bindings
    if operands==[(b.kind,b.offset) for b in REOPEN_STREAM_BINDINGS]:
        if bindings!=REOPEN_STREAM_BINDINGS:raise ValueError("Wrong reopen-stream declarations")
        return bindings
    if operands==[(b.kind,b.offset) for b in ENVIRONMENT_BINDINGS]:
        if bindings!=ENVIRONMENT_BINDINGS:raise ValueError('Wrong environment declarations')
        return bindings
    if operands==[(b.kind,b.offset) for b in MUSIC_ERROR_BINDINGS]:
        if bindings!=MUSIC_ERROR_BINDINGS:raise ValueError('Wrong music error-message declarations')
        return bindings
    if operands==[(b.kind,b.offset) for b in DISPATCH_ERROR_BINDINGS]:
        if bindings!=DISPATCH_ERROR_BINDINGS:raise ValueError('Wrong dispatch-error declarations')
        return bindings
    if operands==[(b.kind,b.offset) for b in SELECT_MUSIC_BINDINGS]:
        if bindings!=SELECT_MUSIC_BINDINGS:raise ValueError('Wrong music selector declarations')
        return bindings
    if operands==[(b.kind,b.offset) for b in MUSIC_OPERATION04_BINDINGS]:
        if bindings!=MUSIC_OPERATION04_BINDINGS:raise ValueError('Wrong music-operation04 declarations')
        return bindings
    if operands==[(b.kind,b.offset) for b in DMA_ERROR_BINDINGS]:
        if bindings!=DMA_ERROR_BINDINGS:raise ValueError('Wrong DMA error-message declarations')
        return bindings
    if operands==[(b.kind,b.offset) for b in DMA_VALIDATE_BINDINGS]:
        if bindings!=DMA_VALIDATE_BINDINGS:raise ValueError("Wrong DMA validator declarations")
        return bindings
    if operands==[(b.kind,b.offset) for b in VOICE_STARTUP_BINDINGS]:
        if bindings!=VOICE_STARTUP_BINDINGS:raise ValueError("Wrong voice startup declarations")
        return bindings
    if operands==[(b.kind,b.offset) for b in PATCH_VALIDATOR_BINDINGS]:
        if bindings!=PATCH_VALIDATOR_BINDINGS:raise ValueError("Wrong validator declarations")
        return bindings
    if operands in ([("rel32",14),("abs32",20)],[("rel32",4),("abs32",10)]):
        if bindings not in PATCH_IO_BINDINGS.values():raise ValueError("Patch IO requires canonical service and error bindings")
        return bindings
    if operands == [('rel32',15),('rel32',36),('rel32',49)]:
        if bindings!=HANDLE_LENGTH_BINDINGS:
            raise ValueError('File length requires three canonical calls to the same seek service')
        return bindings
    if operands == [('abs32',34),('rel32',114),('rel32',170),('rel32',243)]:
        if bindings!=STRING_INTEGER_BINDINGS:
            raise ValueError('Integer parser requires its canonical table and repeated errno/radix calls')
        return bindings
    if operands == [('rel32',13),('rel32',20)]:
        if len({(b.symbol,b.define,b.target_source) for b in bindings})!=1:
            raise ValueError('Voice pair requires two identical runtime helper bindings')
        return bindings
    if operands == [('abs32',9),('rel32',24),('abs32',30),('abs32',58),
                    ('rel32',74),('abs32',97),('abs32',115),('abs32',121),
                    ('abs32',132),('abs32',147),('abs32',152),('rel32',157),
                    ('abs32',162),('abs32',172),('rel32',188)]:
        identities = [(b.symbol,b.define,b.target_source) for b in bindings]
        unique = (0,1,3,4,5,6,7,8,9,10,11,13,14)
        if (identities[0] != identities[2] or identities[0] != identities[12] or
                any(len({getattr(bindings[i],key) for i in unique}) != 13
                    for key in ('symbol','define'))):
            raise ValueError('Fade starter requires thirteen externals and exact task repetitions')
        return bindings
    if operands == [('abs32',8),('abs32',14),('abs32',22),('abs32',28),
                    ('abs32',37),('rel32',42),('rel32',49),('abs32',55),
                    ('abs32',63),('abs32',77),('abs32',86),('rel32',91)]:
        identities = [(b.symbol,b.define,b.target_source) for b in bindings]
        if (any(identities[a] != identities[b] for a,b in ((1,3),(2,9),(8,10),(5,11))) or
                any(len({getattr(bindings[i],key) for i in (0,1,2,4,5,6,7,8)}) != 8
                    for key in ('symbol','define'))):
            raise ValueError('Fade tick requires its eight distinct externals and exact repetitions')
        return bindings
    if operands == [('abs32', 4), ('rel32', 17), ('abs32', 23)]:
        identities = [(item.symbol, item.define, item.target_source) for item in bindings]
        if (identities[0] != identities[2] or
                any(getattr(bindings[0], key) == getattr(bindings[1], key)
                    for key in ('symbol', 'define', 'target_source'))):
            raise ValueError("Fade cancellation requires one repeated pointer and one task remover")
        return bindings
    if operands in ([('abs32', 12), ('abs32', 46)], [('abs32', 70), ('abs32', 108)]):
        if len({(item.symbol, item.define, item.target_source) for item in bindings}) != 1:
            raise ValueError("Parser requires two identical character-table bindings")
        return bindings
    if operands == [('abs32', 6), ('abs32', 24), ('rel32', 46), ('abs32', 55), ('abs32', 65)]:
        identities = [(item.symbol, item.define, item.target_source) for item in bindings]
        if (identities[1] != identities[3] or identities[1] != identities[4] or
                any(len({getattr(bindings[i], key) for i in (0, 1, 2)}) != 3
                    for key in ("symbol", "define")) or
                bindings[0].target_source != bindings[1].target_source or
                bindings[0].target_source == bindings[2].target_source):
            raise ValueError("Handle flags require count, one repeated table pointer, and terminal test")
        return bindings
    if operands == [('abs32', 3), ('rel32', 21), ('rel32', 30), ('abs32', 49),
                    ('abs32', 56), ('abs32', 76), ('rel32', 88), ('abs32', 111),
                    ('abs32', 118), ('rel32', 125)]:
        identities = [(item.symbol, item.define, item.target_source) for item in bindings]
        if (identities[1] != identities[6] or identities[2] != identities[9] or
                any(identities[i] != identities[3] for i in (4, 7, 8)) or
                any(len({getattr(bindings[i], key) for i in (0, 1, 2, 3, 5)}) != 5
                    for key in ("symbol", "define")) or
                len({bindings[i].target_source for i in (0, 3, 5)}) != 1 or
                len({bindings[i].target_source for i in (0, 1, 2)}) != 3):
            raise ValueError("Stream allocation requires array bounds, one repeated head, and allocation/errno helpers")
        return bindings
    if operands == [('rel32', site) for site in (10, 22, 65, 124, 154, 167, 189)]:
        identities = [(item.symbol, item.define, item.target_source) for item in bindings]
        unique = (0, 1, 2, 4, 5, 6)
        if (identities[2] != identities[3] or
                any(len({getattr(bindings[i], key) for i in unique}) != 6
                    for key in ("symbol", "define", "target_source"))):
            raise ValueError("Stream opening requires six distinct helpers and one repeated open call")
        return bindings
    if operands == [('rel32', site) for site in (9, 38, 62, 75)]:
        identities = [(item.symbol, item.define, item.target_source) for item in bindings]
        if (identities[1] != identities[2] or identities[1] != identities[3] or
                any(getattr(bindings[0], key) == getattr(bindings[1], key)
                    for key in ("symbol", "define", "target_source"))):
            raise ValueError("Temporary naming requires seed and three identical hex-digit calls")
        return bindings
    if operands == [('rel32', site) for site in (11, 44, 94, 138)]:
        identities = [(item.symbol, item.define, item.target_source) for item in bindings]
        if (identities[2] != identities[3] or
                any(len({getattr(bindings[i], key) for i in (0, 1, 2)}) != 3
                    for key in ("symbol", "define", "target_source"))):
            raise ValueError("Character writer requires errno/allocate and two identical flush calls")
        return bindings
    repeated_mode = operands == [('rel32', 18), ('rel32', 38), ('abs32', 83), ('abs32', 135)]
    if repeated_mode:
        identities = [(item.symbol, item.define, item.target_source) for item in bindings]
        if (identities[2] != identities[3] or
                any(len({getattr(bindings[i], key) for i in (0, 1, 2)}) != 3
                    for key in ("symbol", "define", "target_source"))):
            raise ValueError("Mode parser requires lowercase/errno and one repeated data global")
        return bindings
    repeated_seek = operands == [('rel32', site) for site in (38, 43, 72, 108, 133, 152, 195, 258, 275, 321, 367)]
    if repeated_seek:
        identities = [(item.symbol, item.define, item.target_source) for item in bindings]
        unique = (0, 1, 3, 4, 5, 6, 8)
        if (identities[0] != identities[2] or
                any(identities[i] != identities[3] for i in (7, 9, 10)) or
                any(len({getattr(bindings[i], key) for i in unique}) != 7
                    for key in ("symbol", "define", "target_source"))):
            raise ValueError("Stream seek requires its seven distinct helpers and exact repeated calls")
        return bindings
    repeated_item_write = operands == [('rel32', site) for site in (22, 66, 138, 147, 191, 221, 275, 309)]
    if repeated_item_write:
        identities = [(item.symbol, item.define, item.target_source) for item in bindings]
        unique = (0, 1, 2, 4, 5, 6)
        if (identities[0] != identities[3] or identities[5] != identities[7] or
                any(len({getattr(bindings[i], key) for i in unique}) != 6
                    for key in ("symbol", "define", "target_source"))):
            raise ValueError("Item writer requires errno/allocate/write/errno/copy/flush/text/flush")
        return bindings
    repeated_text_call = operands == [('rel32', 14), ('rel32', 51)]
    if repeated_text_call:
        if len({(item.symbol, item.define, item.target_source) for item in bindings}) != 1:
            raise ValueError("Text-byte calls must identify the same external")
        return bindings
    repeated_flush_call = operands == [('rel32', 15), ('rel32', 71), ('rel32', 81), ('rel32', 137)]
    if repeated_flush_call:
        identities = [(item.symbol, item.define, item.target_source) for item in bindings]
        if (identities[0] != identities[2] or
                len({bindings[i].symbol for i in (0, 1, 3)}) != 3 or
                len({bindings[i].define for i in (0, 1, 3)}) != 3):
            raise ValueError("Flush calls require errno/write/errno/seek")
        return bindings
    repeated_input_call = operands == [('rel32', 10), ('rel32', 41), ('rel32', 79)]
    if repeated_input_call:
        identities = [(item.symbol, item.define, item.target_source) for item in bindings]
        if (identities[1] != identities[2] or
                bindings[0].symbol == bindings[1].symbol or
                bindings[0].define == bindings[1].define):
            raise ValueError("Checked-reader calls require errno then two identical reads")
        return bindings
    if (operands not in ([('abs32',10),('abs32',18)], [('rel32',1)], [('rel32',2),('abs32',12)], [('abs32', 20),('rel32',27)], [('abs32',2),('rel32',9)], [('abs32', 20)], [('abs32', 9), ('abs32', 22), ('rel32', 27)],
                         [('abs32', 23), ('rel32', 33)],
                         [('abs32', 12), ('rel32', 26)],
                         [('rel32', 17), ('rel32', 61), ('rel32', 112), ('rel32', 171), ('rel32', 209), ('rel32', 231)],
                         [('rel32', 12), ('rel32', 34), ('rel32', 76), ('rel32', 120)],
                         [('abs32', 7), ('rel32', 31)],
                         [('abs32', 10), ('abs32', 24), ('abs32', 70), ('rel32', 89)],
                         [('abs32', 5), ('rel32', 29)], [('rel32', 7), ('rel32', 20)],
                         [('abs32', 13), ('rel32', 57), ('rel32', 66), ('rel32', 83), ('rel32', 91), ('rel32', 107), ('rel32', 133), ('rel32', 141)],
                         [('rel32', 4)], [('rel32', 8)], [('rel32', 13)], [('rel32', 16)], [('rel32', 55)], [('rel32', 4), ('rel32', 55)], [('rel32', 9), ('rel32', 18)],
                         [('rel32', 31), ('abs32', 57), ('rel32', 64), ('rel32', 85)]) or
            len({item.symbol for item in bindings}) != len(bindings) or
            len({item.define for item in bindings}) != len(bindings)):
        raise ValueError("Only observed mixed external operand groups are qualified")
    return bindings


@dataclass(frozen=True)
class Mixed32Fragment:
    data: bytes
    bindings: tuple

    def __len__(self):
        return len(self.data)

    def bind(self, defines):
        """Bind physical operand targets, already including any pinned symbol addend."""
        data = self.data
        for item in self.bindings:
            if item.kind == "abs32":
                binding = Abs32Binding(item.offset, item.symbol, item.define, item.target_source)
                data = Abs32Fragment(data, (binding,)).bind(defines)
            elif item.kind == "rel32":
                binding = Rel32Binding(item.offset, item.symbol, item.define, item.target_source)
                data = Rel32Fragment(data, (binding,)).bind(defines)
            else:
                raise ValueError("Unknown mixed external operand kind")
        return data


class SwitchTableFragment(Mixed32Fragment):
    """Bind a closed switch object's observed internal CODE targets."""

    def bind(self, defines):
        if isinstance(defines,dict):
            base=defines.get('CODE_BASE')
        else:
            values=[v[len('-DCODE_BASE='):] for v in defines if v.startswith('-DCODE_BASE=')]
            if len(values)!=1:raise ValueError('Missing or ambiguous switch CODE base')
            base=int(values[0],0)
        if type(base) is not int or not 0<=base<=(1<<32)-1-max(delta for _,delta in self.internal_targets):
            raise ValueError('Switch CODE base outside unsigned reach')
        code=bytearray(super().bind(defines))
        for site,delta in self.internal_targets:
            code[site:site+4]=(base+delta).to_bytes(4,'little')
        return bytes(code)


class Fx11Fragment(SwitchTableFragment):
    internal_targets=((0, 60), (4, 60), (8, 126), (12, 188), (16, 188), (20, 95), (24, 60), (28, 157), (56, 0))


class Fx05Fragment(SwitchTableFragment):
    internal_targets=((0, 57), (4, 57), (8, 88), (12, 119), (16, 119), (20, 135), (24, 57), (28, 135), (53, 0))


class Fx04Fragment(SwitchTableFragment):
    internal_targets=((0, 50), (12, 68), (16, 68), (28, 68), (46, 0))


class Fx09Fragment(SwitchTableFragment):
    internal_targets=((0, 57), (4, 57), (8, 97), (12, 134), (16, 134), (20, 87), (24, 57), (28, 150), (53, 0))


class Fx01Fragment(SwitchTableFragment):
    internal_targets=((0, 54), (4, 54), (8, 96), (12, 116), (16, 116), (20, 86), (24, 54), (28, 106), (50, 0))


class Fx12Fragment(SwitchTableFragment):
    internal_targets=((0, 52), (4, 52), (8, 118), (12, 108), (16, 108), (20, 80), (24, 52), (28, 118), (48, 0))


class Fx10Fragment(SwitchTableFragment):
    internal_targets=((0, 52), (4, 52), (8, 66), (12, 80), (16, 80), (20, 59), (24, 52), (28, 73), (48, 0))


class Fx03Fragment(SwitchTableFragment):
    internal_targets=((0, 53), (4, 71), (8, 80), (12, 96), (16, 96), (20, 89), (24, 71), (28, 96), (49, 0))


class DmaErrorFragment(SwitchTableFragment):
    internal_targets=((0,30),(4,49),(8,55),(12,61),(26,0),(45,0))


class DispatchErrorFragment(SwitchTableFragment):
    internal_targets=tuple((4*i,d) for i,d in enumerate((48,48,69,75,81,87,93,99)))+((44,0),(65,0))


class SelectMusicFragment(SwitchTableFragment):
    internal_targets=tuple((4*i,d) for i,d in enumerate((53,53,53,65,65,77,89,89)))+((49,0),)


class MusicOperation04Fragment(SwitchTableFragment):
    internal_targets=tuple((4*i,53 if i<6 else 87) for i in range(8))+((49,0),)


class MusicErrorFragment(SwitchTableFragment):
    internal_targets=tuple((4*i,delta) for i,delta in enumerate((106,97)+tuple(range(115,260,9))))+((93,0),)


def bind_replacement(fragment, defines):
    if isinstance(fragment, (Rel32Fragment, Abs32Fragment, Mixed32Fragment)):
        return fragment.bind(defines)
    if isinstance(fragment, bytes):
        return fragment
    raise TypeError("Unsupported compiled C fragment")


def template_bytes(fragment):
    return fragment.data if isinstance(fragment, (Rel32Fragment, Abs32Fragment, Mixed32Fragment)) else fragment



LIST_INSERT_PUBLIC='lot7p_list_insert_'
LIST_INSERT_TEMPLATE=bytes.fromhex('568b742408c70406000000008d34088b0a890e85c974078b7424088d1c31890389025ec204008bc0')

def list_insert_record_shape():
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('6929000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0xa1,bytes.fromhex('0100000000568b742408c70406000000008d34088b0a890e85c974078b7424088d1c31890389025ec204008bc0c3')),
        (0x91,bytes.fromhex('0201126c6f7437705f6c6973745f696e736572745f0000000000166c6f7437705f6c6973745f696e736572745f656e645f2800000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]


BINARY64_SPLIT_PUBLIC='lot7p_split_binary64_exponent_'
BINARY64_SPLIT_TEMPLATE=bytes.fromhex('50525589e583ec088b45108945f88b451431d28945fcd9eedc5d10dfe09e7421668b55fe6681e2f07f0fb7d2668165fe0f80c1fa0466814dfee03f81eafe0300008b45188910dd45f8c95a58c20c00')

def binary64_split_record_shape():
    # Native 9.01 emits two unused support externals; no FIXUPP is permitted.
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f70')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('294f000000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0xa1,bytes.fromhex('80010000000050525589e583ec088b45108945f88b451431d28945fcd9eedc5d10dfe09e7421668b55fe6681e2f07f0fb7d2668165fe0f80c1fa0466814dfee03f81eafe0300008b45188910dd45f8c95a58c20c00')),
        (0x91,bytes.fromhex('00011e6c6f7437705f73706c69745f62696e61727936345f6578706f6e656e745f0000000000')),
        (0x8c,bytes.fromhex('135f5f696e69745f3338375f656d756c61746f7200065f5f3830383700')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]


FORMAT_PARSER_PUBLICS=('lot7p_format_parse_specifier_','lot7p_format_parse_flags_')
FORMAT_PARSER_MODULE_TEMPLATE=bytes.fromhex('515689d631c9884b1789dac6431620e8e6000000894b0489c28038307222803839771d6b4b040a31d28a1083ea3001d140894b04803830722380383976e5eb1c80382a75178306048b168b52fc89530485d27d07f75b04804b140840c74308ffffffff80382e754340c743080000000080382a75198306048b168b52fc89530885d27d07c74308ffffffff40eb1d803830721880383977136b4b080a31d28a1083ea3001d140894b08ebe38a088d500180f94e7217763a80f96c7209761c80f9777417eb3280f9687417eb2b80f9467226761680f94c7419eb1d40804b1420eb1689d0804b1410eb0e89d0804b1480eb0689d0804b14405e59c3c642140080382d7506804a1408eb348038237506804a1401eb2980382b750a804a1404806214fdeb1a803820750cf6421404750f804a1402eb0980383075c0c642163040ebbe')

def format_parser_module_record_shape():
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f63')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('2940010000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0xa1,bytes.fromhex('800100000000515689d631c9884b1789dac6431620e8e6000000894b0489c28038307222803839771d6b4b040a31d28a1083ea3001d140894b04803830722380383976e5eb1c80382a75178306048b168b52fc89530485d27d07f75b04804b140840c74308ffffffff80382e754340c743080000000080382a75198306048b168b52fc89530885d27d07c74308ffffffff40eb1d803830721880383977136b4b080a31d28a1083ea3001d140894b08ebe3')),
        (0x91,bytes.fromhex('00011d6c6f7437705f666f726d61745f70617273655f7370656369666965725f0000000000')),
        (0xa1,bytes.fromhex('8001ab0000008a088d500180f94e7217763a80f96c7209761c80f9777417eb3280f9687417eb2b80f9467226761680f94c7419eb1d40804b1420eb1689d0804b1410eb0e89d0804b1480eb0689d0804b14405e59c3c642140080382d7506804a1408eb348038237506804a1401eb2980382b750a804a1404806214fdeb1a803820750cf6421404750f804a1402eb0980383075c0c642163040ebbe')),
        (0x91,bytes.fromhex('0001196c6f7437705f666f726d61745f70617273655f666c6167735ffa00000000')),
        (0x88,bytes.fromhex('809f6d6174683372')),
        (0x8a,bytes.fromhex('00')),
    ]



CALLBACK_STORE_PUBLICS=('lot7p_set_voice_callback_', 'lot7p_set_voice_callback_alternate_')
CALLBACK_STORE_TEMPLATE=bytes.fromhex('5589e55389c3833800740485d2750b669cfa8913669d31c0eb05b8010000008d65fc5b5dc38d4000')

def callback_store_record_shape(symbol):
    shapes={
        'lot7p_set_voice_callback_': [
            (0x80,bytes.fromhex('09433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80aa4f53323230')),
            (0x88,bytes.fromhex('809b33664f70')),
            (0x88,bytes.fromhex('80fe44010043')),
            (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80e9')),
            (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
            (0x96,bytes.fromhex('055f54455854')),
            (0x99,bytes.fromhex('6931000000070201')),
            (0x88,bytes.fromhex('80fe4f01')),
            (0x96,bytes.fromhex('05434f4e5354')),
            (0x99,bytes.fromhex('a900000000080301')),
            (0x96,bytes.fromhex('06434f4e535432')),
            (0x99,bytes.fromhex('a900000000090301')),
            (0x96,bytes.fromhex('055f44415441')),
            (0x99,bytes.fromhex('a9000000000a0301')),
            (0x96,bytes.fromhex('045f425353')),
            (0x99,bytes.fromhex('a9000000000b0401')),
            (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
            (0x9a,bytes.fromhex('05')),
            (0xa1,bytes.fromhex('01000000005589e55389c3833800740485d2750b669cfa8913669d31c0eb05b8010000008d65fc5b5dc38d40005589e531c089ec5dc3')),
            (0x91,bytes.fromhex('0201196c6f7437705f7365745f766f6963655f63616c6c6261636b5f0000000000196c6f7437705f63616c6c6261636b5f73746f72655f656e645f2800000000')),
            (0x88,bytes.fromhex('809f6d61746833383772')),
            (0x88,bytes.fromhex('809f656d75333837')),
            (0x8a,bytes.fromhex('00')),
        ],
        'lot7p_set_voice_callback_alternate_': [
            (0x80,bytes.fromhex('09433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80aa4f53323230')),
            (0x88,bytes.fromhex('809b33664f70')),
            (0x88,bytes.fromhex('80fe44010043')),
            (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80e9')),
            (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
            (0x96,bytes.fromhex('055f54455854')),
            (0x99,bytes.fromhex('6931000000070201')),
            (0x88,bytes.fromhex('80fe4f01')),
            (0x96,bytes.fromhex('05434f4e5354')),
            (0x99,bytes.fromhex('a900000000080301')),
            (0x96,bytes.fromhex('06434f4e535432')),
            (0x99,bytes.fromhex('a900000000090301')),
            (0x96,bytes.fromhex('055f44415441')),
            (0x99,bytes.fromhex('a9000000000a0301')),
            (0x96,bytes.fromhex('045f425353')),
            (0x99,bytes.fromhex('a9000000000b0401')),
            (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
            (0x9a,bytes.fromhex('05')),
            (0xa1,bytes.fromhex('01000000005589e55389c3833800740485d2750b669cfa8913669d31c0eb05b8010000008d65fc5b5dc38d40005589e531c089ec5dc3')),
            (0x91,bytes.fromhex('0201236c6f7437705f7365745f766f6963655f63616c6c6261636b5f616c7465726e6174655f0000000000196c6f7437705f63616c6c6261636b5f73746f72655f656e645f2800000000')),
            (0x88,bytes.fromhex('809f6d61746833383772')),
            (0x88,bytes.fromhex('809f656d75333837')),
            (0x8a,bytes.fromhex('00')),
        ],
    }
    if symbol not in shapes:raise ValueError('Wrong callback store public')
    return shapes[symbol]


PORT_READER_TEMPLATES={'lot7p_read_port_byte_': b'R\x89\xc2)\xc0\xecZ\xc3', 'lot7p_read_port_word_': b'R\x89\xc2)\xc0f\xedZ\xc3'}

def port_reader_record_shape(symbol):
    shapes={
        'lot7p_read_port_byte_': [
            (0x80,bytes.fromhex('09433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80aa4f53323230')),
            (0x88,bytes.fromhex('809b33664f70')),
            (0x88,bytes.fromhex('80fe44010043')),
            (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80e9')),
            (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
            (0x96,bytes.fromhex('055f54455854')),
            (0x99,bytes.fromhex('690b000000070201')),
            (0x88,bytes.fromhex('80fe4f01')),
            (0x96,bytes.fromhex('05434f4e5354')),
            (0x99,bytes.fromhex('a900000000080301')),
            (0x96,bytes.fromhex('06434f4e535432')),
            (0x99,bytes.fromhex('a900000000090301')),
            (0x96,bytes.fromhex('055f44415441')),
            (0x99,bytes.fromhex('a9000000000a0301')),
            (0x96,bytes.fromhex('045f425353')),
            (0x99,bytes.fromhex('a9000000000b0401')),
            (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
            (0x9a,bytes.fromhex('05')),
            (0xa1,bytes.fromhex('01000000005289c229c0ec5ac331c0c3')),
            (0x91,bytes.fromhex('0201156c6f7437705f726561645f706f72745f627974655f0000000000146c6f7437705f706f72745f726561645f656e645f0800000000')),
            (0x88,bytes.fromhex('809f6d61746833383772')),
            (0x88,bytes.fromhex('809f656d75333837')),
            (0x8a,bytes.fromhex('00')),
        ],
        'lot7p_read_port_word_': [
            (0x80,bytes.fromhex('09433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80aa4f53323230')),
            (0x88,bytes.fromhex('809b33664f70')),
            (0x88,bytes.fromhex('80fe44010043')),
            (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80e9')),
            (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
            (0x96,bytes.fromhex('055f54455854')),
            (0x99,bytes.fromhex('690f000000070201')),
            (0x88,bytes.fromhex('80fe4f01')),
            (0x96,bytes.fromhex('05434f4e5354')),
            (0x99,bytes.fromhex('a900000000080301')),
            (0x96,bytes.fromhex('06434f4e535432')),
            (0x99,bytes.fromhex('a900000000090301')),
            (0x96,bytes.fromhex('055f44415441')),
            (0x99,bytes.fromhex('a9000000000a0301')),
            (0x96,bytes.fromhex('045f425353')),
            (0x99,bytes.fromhex('a9000000000b0401')),
            (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
            (0x9a,bytes.fromhex('05')),
            (0xa1,bytes.fromhex('01000000005289c229c066ed5ac38d400031c0c3')),
            (0x91,bytes.fromhex('0201156c6f7437705f726561645f706f72745f776f72645f0000000000146c6f7437705f706f72745f726561645f656e645f0c00000000')),
            (0x88,bytes.fromhex('809f6d61746833383772')),
            (0x88,bytes.fromhex('809f656d75333837')),
            (0x8a,bytes.fromhex('00')),
        ],
    }
    if symbol not in shapes:raise ValueError('Wrong port reader public')
    return shapes[symbol]

def extract_leaf(blob, symbol):
    if symbol in PORT_READER_TEMPLATES:
        check_legacy_flat_records(blob,port_reader_record_shape(symbol))
        return PORT_READER_TEMPLATES[symbol]
    if symbol in CALLBACK_STORE_PUBLICS:
        check_legacy_flat_records(blob,callback_store_record_shape(symbol))
        return CALLBACK_STORE_TEMPLATE
    if symbol in FORMAT_PARSER_PUBLICS:
        check_legacy_flat_records(blob,format_parser_module_record_shape())
        return FORMAT_PARSER_MODULE_TEMPLATE[:250] if symbol==FORMAT_PARSER_PUBLICS[0] else FORMAT_PARSER_MODULE_TEMPLATE[250:]
    if symbol==BINARY64_SPLIT_PUBLIC:
        check_legacy_flat_records(blob,binary64_split_record_shape())
        return BINARY64_SPLIT_TEMPLATE
    if symbol==LIST_INSERT_PUBLIC:
        check_legacy_flat_records(blob,list_insert_record_shape())
        return LIST_INSERT_TEMPLATE
    if symbol == VOICE_ADDRESS_HALF_PUBLIC:
        check_legacy_flat_records(blob,voice_address_half_record_shape())
        return VOICE_ADDRESS_HALF_TEMPLATE
    return _read_leaf(blob, symbol, None)


def extract_data_leaf(blob, symbol, *, expected_size=None):
    """Extract one fully initialized writable _DATA/DATA public, without fixups."""
    return _read_leaf(blob, symbol, None, ("_DATA", "DATA"), expected_size)


NATIVE_FPU_WRAPPERS = {
    'exp': dict(public='lot7p_exponential_stack_', template=bytes.fromhex('dd442404e800000000c20800'),
        binding=Rel32Binding(**{'offset': 5, 'symbol': 'lot7p_exponential_native_', 'define': 'FLOATING_EXPONENTIAL', 'target_source': 'src/game/floating_exponential.asm'}), records=[
            (0x80,bytes.fromhex('09433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80aa4f53323230')),
            (0x88,bytes.fromhex('809b33664f70')),
            (0x88,bytes.fromhex('80fe44010043')),
            (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80e9')),
            (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
            (0x96,bytes.fromhex('055f54455854')),
            (0x99,bytes.fromhex('690c000000070201')),
            (0x88,bytes.fromhex('80fe4f01')),
            (0x96,bytes.fromhex('05434f4e5354')),
            (0x99,bytes.fromhex('a900000000080301')),
            (0x96,bytes.fromhex('06434f4e535432')),
            (0x99,bytes.fromhex('a900000000090301')),
            (0x96,bytes.fromhex('055f44415441')),
            (0x99,bytes.fromhex('a9000000000a0301')),
            (0x96,bytes.fromhex('045f425353')),
            (0x99,bytes.fromhex('69000000000b0401')),
            (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
            (0x9a,bytes.fromhex('05')),
            (0x8c,bytes.fromhex('196c6f7437705f6578706f6e656e7469616c5f6e61746976655f00')),
            (0xa1,bytes.fromhex('0100000000dd442404e800000000c20800')),
            (0x9d,bytes.fromhex('a405160201')),
            (0x91,bytes.fromhex('0201186c6f7437705f6578706f6e656e7469616c5f737461636b5f0000000000')),
            (0x8c,bytes.fromhex('095f666c74757365645f00135f5f696e69745f3338375f656d756c61746f7200065f5f3830383700')),
            (0x88,bytes.fromhex('809f6d61746833383772')),
            (0x88,bytes.fromhex('809f656d75333837')),
            (0x8a,bytes.fromhex('00')),
        ]),
    'power': dict(public='lot7p_power_stack_', template=bytes.fromhex('dd44240cdd442404e800000000c21000'),
        binding=Rel32Binding(**{'offset': 9, 'symbol': 'lot7p_power_native_', 'define': 'FLOATING_POWER', 'target_source': 'src/game/floating_power.asm'}), records=[
            (0x80,bytes.fromhex('09433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80aa4f53323230')),
            (0x88,bytes.fromhex('809b33664f70')),
            (0x88,bytes.fromhex('80fe44010043')),
            (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80e9')),
            (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
            (0x96,bytes.fromhex('055f54455854')),
            (0x99,bytes.fromhex('6910000000070201')),
            (0x88,bytes.fromhex('80fe4f01')),
            (0x96,bytes.fromhex('05434f4e5354')),
            (0x99,bytes.fromhex('a900000000080301')),
            (0x96,bytes.fromhex('06434f4e535432')),
            (0x99,bytes.fromhex('a900000000090301')),
            (0x96,bytes.fromhex('055f44415441')),
            (0x99,bytes.fromhex('a9000000000a0301')),
            (0x96,bytes.fromhex('045f425353')),
            (0x99,bytes.fromhex('69000000000b0401')),
            (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
            (0x9a,bytes.fromhex('05')),
            (0x8c,bytes.fromhex('136c6f7437705f706f7765725f6e61746976655f00')),
            (0xa1,bytes.fromhex('0100000000dd44240cdd442404e800000000c21000')),
            (0x9d,bytes.fromhex('a409160201')),
            (0x91,bytes.fromhex('0201126c6f7437705f706f7765725f737461636b5f0000000000')),
            (0x8c,bytes.fromhex('095f666c74757365645f00135f5f696e69745f3338375f656d756c61746f7200065f5f3830383700')),
            (0x88,bytes.fromhex('809f6d61746833383772')),
            (0x88,bytes.fromhex('809f656d75333837')),
            (0x8a,bytes.fromhex('00')),
        ]),
}

def native_fpu_wrapper_record_shape(role):
    return list(NATIVE_FPU_WRAPPERS[role]["records"])


STACK_POINTER_HELPERS = {
    'allocate': dict(public='lot7p_allocate_pointer_',template=bytes.fromhex('6808000000e8000000005389c389d0e80000000085c07507b8ffffffff5bc3890331c05bc3'),
        bindings=tuple(Rel32Binding(**b) for b in [{'offset': 6, 'symbol': '__CHK', 'define': 'CHECK_STACK', 'target_source': 'src/game/stack_probe.asm'}, {'offset': 16, 'symbol': 'lot7p_allocate_memory_', 'define': 'ALLOCATE_MEMORY', 'target_source': 'src/game/allocate_memory.asm'}]),records=[
            (0x80,bytes.fromhex('09433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80aa4f53323230')),
            (0x88,bytes.fromhex('809b33664f70')),
            (0x88,bytes.fromhex('80fe44010043')),
            (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80e9')),
            (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
            (0x96,bytes.fromhex('055f54455854')),
            (0x99,bytes.fromhex('6925000000070201')),
            (0x88,bytes.fromhex('80fe4f01')),
            (0x96,bytes.fromhex('05434f4e5354')),
            (0x99,bytes.fromhex('a900000000080301')),
            (0x96,bytes.fromhex('06434f4e535432')),
            (0x99,bytes.fromhex('a900000000090301')),
            (0x96,bytes.fromhex('055f44415441')),
            (0x99,bytes.fromhex('a9000000000a0301')),
            (0x96,bytes.fromhex('045f425353')),
            (0x99,bytes.fromhex('a9000000000b0401')),
            (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
            (0x9a,bytes.fromhex('05')),
            (0x8c,bytes.fromhex('055f5f43484b00166c6f7437705f616c6c6f636174655f6d656d6f72795f00')),
            (0xa1,bytes.fromhex('01000000006808000000e8000000005389c389d0e80000000085c07507b8ffffffff5bc3890331c05bc3')),
            (0x9d,bytes.fromhex('a406160201a410160202')),
            (0x91,bytes.fromhex('0201176c6f7437705f616c6c6f636174655f706f696e7465725f0000000000')),
            (0x88,bytes.fromhex('809f6d61746833383772')),
            (0x88,bytes.fromhex('809f656d75333837')),
            (0x8a,bytes.fromhex('00')),
        ]),
    'release': dict(public='lot7p_release_pointer_',template=bytes.fromhex('680c000000e800000000535289c28b1885db7508b8ffffffff5a5bc389d8e800000000c7020000000031c05a5bc3'),
        bindings=tuple(Rel32Binding(**b) for b in [{'offset': 6, 'symbol': '__CHK', 'define': 'CHECK_STACK', 'target_source': 'src/game/stack_probe.asm'}, {'offset': 31, 'symbol': 'lot7p_release_memory_', 'define': 'FREE_MEMORY', 'target_source': 'src/game/release_memory.asm'}]),records=[
            (0x80,bytes.fromhex('09433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80aa4f53323230')),
            (0x88,bytes.fromhex('809b33664f70')),
            (0x88,bytes.fromhex('80fe44010043')),
            (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
            (0x88,bytes.fromhex('80e9')),
            (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
            (0x96,bytes.fromhex('055f54455854')),
            (0x99,bytes.fromhex('692e000000070201')),
            (0x88,bytes.fromhex('80fe4f01')),
            (0x96,bytes.fromhex('05434f4e5354')),
            (0x99,bytes.fromhex('a900000000080301')),
            (0x96,bytes.fromhex('06434f4e535432')),
            (0x99,bytes.fromhex('a900000000090301')),
            (0x96,bytes.fromhex('055f44415441')),
            (0x99,bytes.fromhex('a9000000000a0301')),
            (0x96,bytes.fromhex('045f425353')),
            (0x99,bytes.fromhex('a9000000000b0401')),
            (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
            (0x9a,bytes.fromhex('05')),
            (0x8c,bytes.fromhex('055f5f43484b00156c6f7437705f72656c656173655f6d656d6f72795f00')),
            (0xa1,bytes.fromhex('0100000000680c000000e800000000535289c28b1885db7508b8ffffffff5a5bc389d8e800000000c7020000000031c05a5bc3')),
            (0x9d,bytes.fromhex('a406160201a41f160202')),
            (0x91,bytes.fromhex('0201166c6f7437705f72656c656173655f706f696e7465725f0000000000')),
            (0x88,bytes.fromhex('809f6d61746833383772')),
            (0x88,bytes.fromhex('809f656d75333837')),
            (0x8a,bytes.fromhex('00')),
        ]),
}

def stack_pointer_record_shape(role):
    return list(STACK_POINTER_HELPERS[role]["records"])


VECTOR_GET_PUBLIC='lot7p_runtime_vector_get_'
VECTOR_GET_TEMPLATE=bytes.fromhex('5589e5e80000000089ec5dc3')
VECTOR_GET_BINDING=Rel32Binding(**{'offset': 4, 'symbol': 'lot7p_get_interrupt_vector_', 'define': 'GET_INTERRUPT_VECTOR', 'target_source': 'src/game/get_interrupt_vector.asm'})

def vector_get_record_shape():
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('690c000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('69000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('1b6c6f7437705f6765745f696e746572727570745f766563746f725f00')),
        (0xa1,bytes.fromhex('01000000005589e5e80000000089ec5dc3')),
        (0x9d,bytes.fromhex('a404160201')),
        (0x91,bytes.fromhex('0201196c6f7437705f72756e74696d655f766563746f725f6765745f0000000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]


def extract_relocatable_leaf(blob, symbol, declarations):
    bindings = rel32_bindings(declarations)
    if symbol==VECTOR_GET_PUBLIC or bindings==(VECTOR_GET_BINDING,):
        if symbol!=VECTOR_GET_PUBLIC or bindings!=(VECTOR_GET_BINDING,):raise ValueError("Wrong canonical vector-get binding")
        check_legacy_flat_records(blob,vector_get_record_shape())
        return Rel32Fragment(VECTOR_GET_TEMPLATE,bindings)
    for role,entry in STACK_POINTER_HELPERS.items():
        if symbol==entry["public"] or bindings==entry["bindings"]:
            if symbol!=entry["public"] or bindings!=entry["bindings"]:
                raise ValueError("Wrong canonical stack-checked pointer bindings")
            check_legacy_flat_records(blob,stack_pointer_record_shape(role))
            return Rel32Fragment(entry["template"],bindings)
    for role,entry in NATIVE_FPU_WRAPPERS.items():
        if symbol==entry["public"] or bindings==(entry["binding"],):
            if symbol!=entry["public"] or bindings!=(entry["binding"],):
                raise ValueError("Wrong canonical native-FPU wrapper bindings")
            check_legacy_flat_records(blob,native_fpu_wrapper_record_shape(role))
            return Rel32Fragment(entry["template"],bindings)
    if symbol==SCAN_FLOAT_PUBLIC or bindings==(SCAN_FLOAT_BINDING,):
        if symbol!=SCAN_FLOAT_PUBLIC or bindings!=(SCAN_FLOAT_BINDING,):
            raise ValueError("Wrong canonical floating-input parser call")
        check_legacy_flat_records(blob,scan_float_record_shape())
        return Rel32Fragment(SCAN_FLOAT_TEMPLATE,bindings)
    if symbol==ERRNO_INVALID_PUBLIC:
        if bindings!=(ERRNO_INVALID_BINDING,):raise ValueError('Wrong errno failure call')
        check_legacy_flat_records(blob,errno_invalid_record_shape())
        return Rel32Fragment(ERRNO_INVALID_TEMPLATE,bindings)
    if symbol==PATCH_SEEK_PUBLIC:
        if bindings!=(PATCH_SEEK_BINDING,):
            raise ValueError('Patch seek requires its canonical DOS seek binding')
        check_legacy_flat_records(blob,patch_seek_record_shape())
        return Rel32Fragment(PATCH_SEEK_TEMPLATE,bindings)
    if symbol==INTEGER_WRAPPER_PUBLIC:
        if bindings!=(INTEGER_WRAPPER_BINDING,):
            raise ValueError('Integer wrappers require their canonical shared parser call')
        check_legacy_flat_records(blob,integer_wrapper_record_shape())
        return Rel32Fragment(INTEGER_WRAPPER_TEMPLATE,bindings)
    if len(bindings)==1 and bindings[0].offset==25:
        if symbol!=RADIX_DIGIT_PUBLIC or bindings!=(RADIX_DIGIT_BINDING,):
            raise ValueError('Radix digit leaf requires its canonical lowercase call')
        check_legacy_flat_records(blob,radix_digit_record_shape())
        return Rel32Fragment(RADIX_DIGIT_TEMPLATE,bindings)
    if len(bindings) != 1 or bindings[0].offset not in (1, 2, 4, 8, 13, 15, 17, 19, 24, 34):
        raise ValueError("Only one observed relative operand is qualified")
    data = _read_leaf(blob, symbol, bindings, target_relative=bindings[0].offset in (8, 13, 15, 17, 19, 24, 34))
    shapes = {17: bytes.fromhex("5156575589e55253bb100000008b7dfce800000000068cd88ec029c94931c0f2aef7d149078b7dfc8b5dfc8b55fc8b45f889ce4801ca01c3eb084a4e8a0a48880b4b39fa75f48b55fc01c285c07c0748c602304aebf58b45fc0345f8c6000089ec5d5f5e59c3"),
              13: bytes.fromhex("5289c2803a00740e31c08a02e800000000880242ebed5ac3"),
              34: bytes.fromhex("51565589e583ec045089d68b530c83e23080630ccf8955fc89c24e85f67e1689d8e80000000089c183f8ff7408880a4280f90a75e583f9ff75143b55f87406f6430c207409c745f800000000eb03c602008b55fc8b45f809530c89ec5d5e59c3"),
              1: b"\xe9"+bytes(4),
              15: bytes.fromhex("83f8307c0983f8397f0483e830c3e80000000083f8617c0983f8667f0483e857c3b810000000c3"),
              2: bytes.fromhex("52e80000000085c0741869106d4ec64181c239300000891089d0c1e81025ff7f00005ac3"),
              4: bytes.fromhex("5289c2e80000000085c0740289105ac3"),
              8: bytes.fromhex("5389c389d08b13e800000000ff43105bc3"),
              24: bytes.fromhex("53525589e583ec048b45108d5d18895dfc8b55148d5dfce80000000089ec5d5a5bc3"),
              19: bytes.fromhex("5189d183fb0a750a85c07d06f7d8c6022d42e80000000089c859c3")}
    if data != shapes[bindings[0].offset]:
        raise ValueError("Only observed zero-addend relative instruction templates are qualified")
    return Rel32Fragment(data, bindings)



HEAP_TAIL_PUBLIC='lot7p_heap_tail_size_'
HEAP_TAIL_TEMPLATE=bytes.fromhex('52833d00000000007418a1000000008b1001c283c2083b150000000075048b00eb0231c05ac3')
HEAP_TAIL_BINDINGS=(
    Abs32Binding(**{'offset': 3, 'symbol': '_lot7p_heap_block_head', 'define': 'HEAP_BLOCK_HEAD', 'target_source': 'src/game/engine_data.asm'}),
    Abs32Binding(**{'offset': 11, 'symbol': '_lot7p_heap_last_free_block', 'define': 'HEAP_LAST_REGION', 'target_source': 'src/game/runtime_initialized_state.asm'}),
    Abs32Binding(**{'offset': 24, 'symbol': '_lot7p_program_break', 'define': 'PROGRAM_BREAK', 'target_source': 'src/game/sound_driver_data.asm'}),
)

def heap_tail_record_shape():
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f63')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('2926000000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0x8c,bytes.fromhex('165f6c6f7437705f686561705f626c6f636b5f68656164001b5f6c6f7437705f686561705f6c6173745f667265655f626c6f636b00145f6c6f7437705f70726f6772616d5f627265616b00')),
        (0xa1,bytes.fromhex('80010000000052833d00000000007418a1000000008b1001c283c2083b150000000075048b00eb0231c05ac3')),
        (0x9d,bytes.fromhex('e4035601e40b5602e4185603')),
        (0x91,bytes.fromhex('0001156c6f7437705f686561705f7461696c5f73697a655f0000000000')),
        (0x88,bytes.fromhex('809f6d6174683372')),
        (0x8a,bytes.fromhex('00')),
    ]



SCAN_FLOAT_PUBLIC='lot7p_scan_floating_argument_'
SCAN_FLOAT_TEMPLATE=bytes.fromhex('5389d331d2e800000000dd1b5bc3')
SCAN_FLOAT_BINDING=Rel32Binding(**{'offset': 6, 'symbol': 'lot7p_parse_floating_text_', 'define': 'FUNCTION_3B1B2', 'target_source': 'src/game/runtime_float_3af65.asm'})

def scan_float_record_shape():
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('690e000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('1a6c6f7437705f70617273655f666c6f6174696e675f746578745f00')),
        (0xa1,bytes.fromhex('01000000005389d331d2e800000000dd1b5bc3')),
        (0x9d,bytes.fromhex('a406160201')),
        (0x91,bytes.fromhex('02011d6c6f7437705f7363616e5f666c6f6174696e675f617267756d656e745f0000000000')),
        (0x8c,bytes.fromhex('095f666c74757365645f00135f5f696e69745f3338375f656d756c61746f7200065f5f3830383700')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]



REOPEN_STREAM_PUBLIC='lot7p_reopen_stream_'
REOPEN_STREAM_TEMPLATE=bytes.fromhex('515689c689d9a10000000085c0750fe800000000c7000400000031c0eb263b480474048b00ebe4f6410c03740789c8e80000000089f031db81610c00400000e8000000005e59c3')
REOPEN_STREAM_BINDINGS=(
    Mixed32Binding(**{'kind': 'abs32', 'offset': 7, 'symbol': '_lot7p_stream_list', 'define': 'STREAM_LIST', 'target_source': 'src/game/runtime_initialized_state.asm'}),
    Mixed32Binding(**{'kind': 'rel32', 'offset': 16, 'symbol': 'lot7p_errno_address_', 'define': 'ERRNO_ADDRESS', 'target_source': 'src/game/errno_address.asm'}),
    Mixed32Binding(**{'kind': 'rel32', 'offset': 48, 'symbol': 'lot7p_close_stream_internal_', 'define': 'CLOSE_STREAM_INTERNAL', 'target_source': 'src/game/close_stream_internal.asm'}),
    Mixed32Binding(**{'kind': 'rel32', 'offset': 64, 'symbol': 'lot7p_open_stream_handle_', 'define': 'OPEN_STREAM_HANDLE', 'target_source': 'src/game/open_stream_handle.asm'}),
)

def reopen_stream_record_shape():
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f63')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('2947000000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0x8c,bytes.fromhex('125f6c6f7437705f73747265616d5f6c69737400146c6f7437705f6572726e6f5f616464726573735f001c6c6f7437705f636c6f73655f73747265616d5f696e7465726e616c5f00196c6f7437705f6f70656e5f73747265616d5f68616e646c655f00')),
        (0xa1,bytes.fromhex('800100000000515689c689d9a10000000085c0750fe800000000c7000400000031c0eb263b480474048b00ebe4f6410c03740789c8e80000000089f031db81610c00400000e8000000005e59c3')),
        (0x9d,bytes.fromhex('e4075601a4105602a4305603a4405604')),
        (0x91,bytes.fromhex('0001146c6f7437705f72656f70656e5f73747265616d5f0000000000')),
        (0x88,bytes.fromhex('809f6d6174683372')),
        (0x8a,bytes.fromhex('00')),
    ]



STANDARD_INIT_PUBLIC='lot7p_initialize_standard_streams_'
STANDARD_INIT_TEMPLATE=bytes.fromhex('5352ba00000000eb1db808000000e8000000008950048b1d00000000891883c21aa300000000837a0c0075dd802500000000f8800d00000000045a5bc3')
STANDARD_INIT_BINDINGS=(
    Mixed32Binding(**{'kind': 'abs32', 'offset': 3, 'symbol': '_lot7p_standard_streams', 'define': 'STANDARD_STREAMS', 'target_source': 'src/game/runtime_initialized_state.asm'}),
    Mixed32Binding(**{'kind': 'rel32', 'offset': 15, 'symbol': 'lot7p_allocate_memory_', 'define': 'FUNCTION_23658', 'target_source': 'src/game/allocate_memory.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 24, 'symbol': '_lot7p_stream_list', 'define': 'STREAM_LIST', 'target_source': 'src/game/runtime_initialized_state.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 34, 'symbol': '_lot7p_stream_list', 'define': 'STREAM_LIST', 'target_source': 'src/game/runtime_initialized_state.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 46, 'symbol': '_lot7p_stderr_buffer_flags', 'define': 'STANDARD_STREAM_BUFFER_FLAGS', 'target_source': 'src/game/runtime_initialized_state.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 53, 'symbol': '_lot7p_stderr_buffer_flags', 'define': 'STANDARD_STREAM_BUFFER_FLAGS', 'target_source': 'src/game/runtime_initialized_state.asm'}),
)

def standard_init_record_shape():
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f63')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('293d000000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0x8c,bytes.fromhex('175f6c6f7437705f7374616e646172645f73747265616d7300166c6f7437705f616c6c6f636174655f6d656d6f72795f00125f6c6f7437705f73747265616d5f6c697374001a5f6c6f7437705f7374646572725f6275666665725f666c61677300')),
        (0xa1,bytes.fromhex('8001000000005352ba00000000eb1db808000000e8000000008950048b1d00000000891883c21aa300000000837a0c0075dd802500000000f8800d00000000045a5bc3')),
        (0x9d,bytes.fromhex('e4035601a40f5602e4185603e4225603e42e5604e4355604')),
        (0x91,bytes.fromhex('0001226c6f7437705f696e697469616c697a655f7374616e646172645f73747265616d735f0000000000')),
        (0x88,bytes.fromhex('809f6d6174683372')),
        (0x8a,bytes.fromhex('00')),
    ]



CLOSE_STREAMS_BODY_PUBLIC='lot7p_close_runtime_streams_from_'
CLOSE_STREAMS_BODY_TEMPLATE=bytes.fromhex('5351526bc01ab90000000031d201c1a100000000eb1d8b188b4004f6400d40750439c8720cf6400c037406e8000000004289d885c075df89d05a595bc3')
CLOSE_STREAMS_BODY_BINDINGS=(
    Mixed32Binding(**{'kind': 'abs32', 'offset': 7, 'symbol': '_lot7p_standard_streams', 'define': 'STANDARD_STREAMS', 'target_source': 'src/game/runtime_initialized_state.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 16, 'symbol': '_lot7p_stream_list', 'define': 'STREAM_LIST', 'target_source': 'src/game/runtime_initialized_state.asm'}),
    Mixed32Binding(**{'kind': 'rel32', 'offset': 44, 'symbol': 'lot7p_close_stream_', 'define': 'FUNCTION_25284', 'target_source': 'src/game/close_stream.asm'}),
)

def close_streams_body_record_shape():
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f63')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('293d000000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0x8c,bytes.fromhex('175f6c6f7437705f7374616e646172645f73747265616d7300125f6c6f7437705f73747265616d5f6c69737400136c6f7437705f636c6f73655f73747265616d5f00')),
        (0xa1,bytes.fromhex('8001000000005351526bc01ab90000000031d201c1a100000000eb1d8b188b4004f6400d40750439c8720cf6400c037406e8000000004289d885c075df89d05a595bc3')),
        (0x9d,bytes.fromhex('e4075601e4105602a42c5603')),
        (0x91,bytes.fromhex('0001216c6f7437705f636c6f73655f72756e74696d655f73747265616d735f66726f6d5f0000000000')),
        (0x88,bytes.fromhex('809f6d6174683372')),
        (0x8a,bytes.fromhex('00')),
    ]


UNSIGNED_TEXT_TEMPLATE = bytes.fromhex(
    "5156575589e583ec2889c18955fc89dfc645d800bb0100000089d689c831d2f7f7"
    "2e8a920000000089c888541dd831d2f7f74389c185c075e24b8a541dd8881646"
    "84d275f48b45fc89ec5d5f5e59c3")



RUNTIME_CALLBACK_INIT_PUBLIC='lot7p_initialize_runtime_callbacks_'
RUNTIME_CALLBACK_INIT_TEMPLATE=bytes.fromhex('c7050000000000000000c7050000000000000000c3')
RUNTIME_CALLBACK_INIT_BINDINGS=(
    Abs32Binding(**{'offset': 2, 'symbol': '_lot7p_float_output_callback', 'define': 'FLOAT_OUTPUT_CALLBACK', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm'}),
    Abs32Binding(**{'offset': 6, 'symbol': 'lot7p_format_floating_argument_', 'define': 'FLOAT_OUTPUT_HANDLER', 'target_source': 'src/game/format_floating_argument.asm'}),
    Abs32Binding(**{'offset': 12, 'symbol': '_lot7p_float_input_callback', 'define': 'FLOAT_INPUT_CALLBACK', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm'}),
    Abs32Binding(**{'offset': 16, 'symbol': 'lot7p_scan_floating_argument_', 'define': 'FLOAT_INPUT_HANDLER', 'target_source': 'src/game/scan_floating_argument.asm'}),
)

def runtime_callback_init_record_shape():
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f63')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('2915000000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0x8c,bytes.fromhex('1c5f6c6f7437705f666c6f61745f6f75747075745f63616c6c6261636b001f6c6f7437705f666f726d61745f666c6f6174696e675f617267756d656e745f001b5f6c6f7437705f666c6f61745f696e7075745f63616c6c6261636b001d6c6f7437705f7363616e5f666c6f6174696e675f617267756d656e745f00')),
        (0xa1,bytes.fromhex('800100000000c7050000000000000000c7050000000000000000c3')),
        (0x9d,bytes.fromhex('e4025601e4065602e40c5603e4105604')),
        (0x91,bytes.fromhex('0001236c6f7437705f696e697469616c697a655f72756e74696d655f63616c6c6261636b735f0000000000')),
        (0x88,bytes.fromhex('809f6d6174683372')),
        (0x8a,bytes.fromhex('00')),
    ]



EXIT_REGISTER_PUBLIC='lot7p_register_exit_callback_'
EXIT_REGISTER_TEMPLATE=bytes.fromhex('52c7050000000000000000833d00000000207d178b1500000000ff05000000008904950000000031c0eb05b8ffffffff5ac3')
EXIT_REGISTER_BINDINGS=(
    Abs32Binding(**{'offset': 3, 'symbol': '_lot7p_exit_dispatch', 'define': 'STATE_1C30', 'target_source': 'src/game/runtime_initialized_state.asm'}),
    Abs32Binding(**{'offset': 7, 'symbol': 'lot7p_run_exit_callbacks_', 'define': 'CODE_2DC62', 'target_source': 'src/game/shared_library_2dc62.asm'}),
    Abs32Binding(**{'offset': 13, 'symbol': '_lot7p_exit_callback_count', 'define': 'STATE_F349C', 'target_source': 'src/game/shared_library_2dc62.asm'}),
    Abs32Binding(**{'offset': 22, 'symbol': '_lot7p_exit_callback_count', 'define': 'STATE_F349C', 'target_source': 'src/game/shared_library_2dc62.asm'}),
    Abs32Binding(**{'offset': 28, 'symbol': '_lot7p_exit_callback_count', 'define': 'STATE_F349C', 'target_source': 'src/game/shared_library_2dc62.asm'}),
    Abs32Binding(**{'offset': 35, 'symbol': '_lot7p_exit_callbacks', 'define': 'STATE_F34A0', 'target_source': 'src/game/shared_library_2dc62.asm'}),
)

def exit_register_record_shape():
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f63')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('2932000000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0x8c,bytes.fromhex('145f6c6f7437705f657869745f646973706174636800196c6f7437705f72756e5f657869745f63616c6c6261636b735f001a5f6c6f7437705f657869745f63616c6c6261636b5f636f756e7400155f6c6f7437705f657869745f63616c6c6261636b7300')),
        (0xa1,bytes.fromhex('80010000000052c7050000000000000000833d00000000207d178b1500000000ff05000000008904950000000031c0eb05b8ffffffff5ac3')),
        (0x9d,bytes.fromhex('e4035601e4075602e40d5603e4165603e41c5603e4235604')),
        (0x91,bytes.fromhex('00011d6c6f7437705f72656769737465725f657869745f63616c6c6261636b5f0000000000')),
        (0x88,bytes.fromhex('809f6d6174683372')),
        (0x8a,bytes.fromhex('00')),
    ]



EXIT_DISPATCH_PUBLIC='lot7p_run_exit_callbacks_'
EXIT_DISPATCH_C_TEMPLATE=bytes.fromhex('53528b1d0000000089dac7050000000020000000c1e20285d2740e83ea048b82000000004bffd0ebee5a5bc3')
EXIT_DISPATCH_BINDINGS=(
    Abs32Binding(**{'offset': 4, 'symbol': '_lot7p_exit_callback_count', 'define': 'STATE_F349C', 'target_source': 'src/game/shared_library_2dc8e.asm'}),
    Abs32Binding(**{'offset': 12, 'symbol': '_lot7p_exit_callback_count', 'define': 'STATE_F349C', 'target_source': 'src/game/shared_library_2dc8e.asm'}),
    Abs32Binding(**{'offset': 32, 'symbol': '_lot7p_exit_callbacks', 'define': 'STATE_F34A0', 'target_source': 'src/game/shared_library_2dc8e.asm'}),
)

def exit_dispatch_record_shape():
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f63')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('292c000000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0x8c,bytes.fromhex('1a5f6c6f7437705f657869745f63616c6c6261636b5f636f756e7400155f6c6f7437705f657869745f63616c6c6261636b7300')),
        (0xa1,bytes.fromhex('80010000000053528b1d0000000089dac7050000000020000000c1e20285d2740e83ea048b82000000004bffd0ebee5a5bc3')),
        (0x9d,bytes.fromhex('e4045601e40c5601e4205602')),
        (0x91,bytes.fromhex('0001196c6f7437705f72756e5f657869745f63616c6c6261636b735f0000000000')),
        (0x88,bytes.fromhex('809f6d6174683372')),
        (0x8a,bytes.fromhex('00')),
    ]


def extract_absolute_leaf(blob, symbol, declarations):
    bindings = abs32_bindings(declarations)
    if symbol in RUNTIME_SMALL_PUBLICS or bindings in (STACK_DISTANCE_BINDINGS,VOICE_FLAG_BINDINGS):
        stem=RUNTIME_SMALL_PUBLICS.get(symbol)
        if stem is None:raise ValueError('Wrong runtime small-leaf public')
        expected,data,cls,shape=(STACK_DISTANCE_BINDINGS,STACK_DISTANCE_TEMPLATE,StackDistanceFragment,stack_distance_record_shape) if stem=='available_stack_bytes' else (VOICE_FLAG_BINDINGS,VOICE_FLAG_TEMPLATE,VoiceFlagFragment,voice_flag_record_shape)
        if bindings!=expected:raise ValueError('Wrong runtime small-leaf public/bindings')
        check_legacy_flat_records(blob,shape())
        return cls(data,bindings)
    if symbol in VOICE_CRITICAL_PUBLICS or bindings in (VOICE_RESET_BINDINGS,VOICE_INCREMENT_BINDINGS):
        role=VOICE_CRITICAL_PUBLICS.get(symbol)
        if role is None:raise ValueError('Wrong voice critical-state public')
        expected,data,cls=(VOICE_RESET_BINDINGS,VOICE_RESET_TEMPLATE,VoiceResetFragment) if role=='reset' else (VOICE_INCREMENT_BINDINGS,VOICE_INCREMENT_TEMPLATE,VoiceIncrementFragment)
        if bindings!=expected:raise ValueError('Wrong voice critical-state public/bindings')
        check_legacy_flat_records(blob,voice_critical_record_shape())
        return cls(data,bindings)
    if symbol==HEAP_GROWTH_PUBLIC or bindings==(HEAP_GROWTH_BINDING,):
        if symbol!=HEAP_GROWTH_PUBLIC or bindings!=(HEAP_GROWTH_BINDING,):raise ValueError('Wrong heap-growth declaration')
        check_legacy_flat_records(blob,heap_growth_record_shape())
        return Abs32Fragment(HEAP_GROWTH_TEMPLATE,bindings)
    if symbol==EXIT_DISPATCH_PUBLIC or bindings==EXIT_DISPATCH_BINDINGS:
        if symbol!=EXIT_DISPATCH_PUBLIC or bindings!=EXIT_DISPATCH_BINDINGS:raise ValueError("Wrong canonical exit-dispatch bindings")
        check_legacy_flat_records(blob,exit_dispatch_record_shape())
        return Abs32Fragment(EXIT_DISPATCH_C_TEMPLATE,bindings)
    if symbol==EXIT_REGISTER_PUBLIC or bindings==EXIT_REGISTER_BINDINGS:
        if symbol!=EXIT_REGISTER_PUBLIC or bindings!=EXIT_REGISTER_BINDINGS:raise ValueError("Wrong canonical exit-registration bindings")
        check_legacy_flat_records(blob,exit_register_record_shape())
        return Abs32Fragment(EXIT_REGISTER_TEMPLATE,bindings)
    if symbol==RUNTIME_CALLBACK_INIT_PUBLIC or bindings==RUNTIME_CALLBACK_INIT_BINDINGS:
        if symbol!=RUNTIME_CALLBACK_INIT_PUBLIC or bindings!=RUNTIME_CALLBACK_INIT_BINDINGS:
            raise ValueError("Wrong canonical runtime callback initializer bindings")
        check_legacy_flat_records(blob,runtime_callback_init_record_shape())
        return Abs32Fragment(RUNTIME_CALLBACK_INIT_TEMPLATE,bindings)
    if symbol==HEAP_TAIL_PUBLIC or bindings==HEAP_TAIL_BINDINGS:
        if symbol!=HEAP_TAIL_PUBLIC or bindings!=HEAP_TAIL_BINDINGS:
            raise ValueError("Wrong canonical heap-tail absolute bindings")
        check_legacy_flat_records(blob,heap_tail_record_shape())
        return Abs32Fragment(HEAP_TAIL_TEMPLATE,bindings)
    if bindings==(ERRNO_ADDRESS_BINDING,):
        if symbol!=ERRNO_ADDRESS_PUBLIC:raise ValueError('Wrong errno address public')
        check_legacy_flat_records(blob,errno_address_record_shape())
        return Abs32Fragment(ERRNO_ADDRESS_TEMPLATE,bindings)
    if bindings[0].offset == 2:
        return extract_fade_predicate(blob, symbol, bindings)
    data = _read_leaf(blob, symbol, bindings, absolute=True)
    if data != UNSIGNED_TEXT_TEMPLATE:
        raise ValueError("Only the observed zero-addend CS digit lookup leaf is qualified")
    return Abs32Fragment(data, bindings)


FADE_PREDICATE_TEMPLATE = bytes.fromhex("833d00000000000f95c025ff000000c3")


def fade_record_shape(symbol, external):
    """Observed 9.5b flat-model module; only the DOS file time is variable."""
    def named(value):
        raw = value.encode("ascii")
        if not 1 <= len(raw) <= 255:
            raise ValueError("Invalid fade leaf symbol")
        return bytes([len(raw)]) + raw
    return [(0x80, bytes.fromhex("09433a5c4c4541462e43")),
            (0x88, bytes.fromhex("80aa4f53323230")),
            (0x88, bytes.fromhex("809b33664f70")),
            (0x88, bytes.fromhex("80fe44010043")),
            (0x88, bytes.fromhex("80e90000000009433a5c4c4541462e43")),
            (0x88, bytes.fromhex("80e9")),
            (0x96, bytes.fromhex("0004434f444504444154410342535304464c4154064447524f5550")),
            (0x96, bytes.fromhex("055f54455854")),
            (0x99, bytes.fromhex("6910000000070201")),
            (0x88, bytes.fromhex("80fe4f01")),
            (0x96, bytes.fromhex("05434f4e5354")),
            (0x99, bytes.fromhex("a900000000080301")),
            (0x96, bytes.fromhex("06434f4e535432")),
            (0x99, bytes.fromhex("a900000000090301")),
            (0x96, bytes.fromhex("055f44415441")),
            (0x99, bytes.fromhex("a9000000000a0301")),
            (0x96, bytes.fromhex("045f425353")),
            (0x99, bytes.fromhex("a9000000000b0401")),
            (0x9a, bytes.fromhex("06ff02ff03ff04ff05")),
            (0x9a, bytes.fromhex("05")),
            (0x8c, named(external)+b"\0"),
            (0xa1, b"\1"+bytes(4)+FADE_PREDICATE_TEMPLATE),
            (0x9d, bytes.fromhex("e402160201")),
            (0x91, b"\2\1"+named(symbol)+bytes(5)),
            (0x88, bytes.fromhex("809f6d61746833383772")),
            (0x88, bytes.fromhex("809f656d75333837")),
            (0x8a, b"\0")]


def extract_fade_predicate(blob, symbol, bindings):
    if len(bindings) != 1 or type(bindings[0].offset) is not int or bindings[0].offset != 2:
        raise ValueError("Fade predicate requires one absolute operand at two")
    expected = fade_record_shape(symbol, bindings[0].symbol)
    check_legacy_flat_records(blob, expected)
    return Abs32Fragment(FADE_PREDICATE_TEMPLATE, bindings)


def check_legacy_flat_records(blob, expected, timestamp_sources=(b'C:\\LEAF.C',)):
    actual, cursor = [], 0
    while cursor < len(blob):
        if cursor+3 > len(blob):
            raise ValueError("Truncated fade OMF record")
        tag = blob[cursor]
        size = int.from_bytes(blob[cursor+1:cursor+3], "little")
        end = cursor+3+size
        if size < 1 or end > len(blob) or sum(blob[cursor:end]) & 255:
            raise ValueError("Invalid fade OMF record length/checksum")
        data = blob[cursor+3:end-1]
        if tag == 0x88 and data[:2] == b"\x80\xe9" and len(data) > 2:
            if data[6:] not in tuple(bytes([len(name)])+name for name in timestamp_sources):
                raise ValueError("Invalid fade source timestamp record")
            data = data[:2]+bytes(4)+data[6:]
        actual.append((tag, data))
        cursor = end
    if actual != expected:
        raise ValueError("Unexpected fade predicate module shape")


CANCEL_FADE_TEMPLATE = bytes.fromhex("53528b150000000085d2740f89d031dbe800000000891d000000005a5bc3")
FADE_TICK_TEMPLATE = bytes.fromhex("535152565789c2a1000000008b1d0000000001c38b0d00000000891d0000000085c97519a100000000e80000000089d0e800000000890d00000000eb228b3d0000000089d88d71ffc1e80789350000000039f8740aa300000000e8000000005f5e5a595bc38d4000")
START_FADE_TEMPLATE = bytes.fromhex("535156575589c38b0d0000000085c97411740f89c831ffe800000000893d0000000085db7d0431c0eb0289d83dff0000007e05b8ff0000008b2d0000000089c183fdff750431dbeb07e80000000089c3be1900000089d0c1fa1ff7fe89ca29daa300000000c1e20789c689d0c1fa1ff7fe891d00000000890d00000000c1e30731c9891d00000000bb01000000ba28000000a300000000b800000000e800000000a30000000085c07511c7050000000004000000b8feffffffeb07e80000000031c05d5f5e595bc3")
FADE_TICK_END_PUBLIC = 'lot7p_fade_tick_code_end_'
FADE_TICK_END_CODE = bytes.fromhex('31c0c3')


def tick_module_record_shape(symbol, bindings):
    """Pin the complete 107-byte object before excluding the unplaced companion."""
    def named(value):
        raw = value.encode('ascii')
        if not 1 <= len(raw) <= 255:
            raise ValueError('Invalid tick module symbol')
        return bytes([len(raw)])+raw
    externals = list(dict.fromkeys(b.symbol for b in bindings))
    shape = fade_record_shape(symbol,externals[0])
    shape[8] = (0x99,bytes.fromhex('696b000000070201'))
    shape[20] = (0x8c,b''.join(named(name)+b'\0' for name in externals))
    shape[21] = (0xa1,b'\1'+bytes(4)+FADE_TICK_TEMPLATE+FADE_TICK_END_CODE)
    shape[22] = (0x9d,b''.join(bytes((0xe4 if b.kind=='abs32' else 0xa4,
                    b.offset,0x16,2,externals.index(b.symbol)+1)) for b in bindings))
    shape[23] = (0x91,b'\2\1'+named(symbol)+bytes(5)+named(FADE_TICK_END_PUBLIC)+
                         (104).to_bytes(4,'little')+b'\0')
    return shape


def start_fade_record_shape(symbol, bindings):
    """Pin both LEDATA fragments and their external/fixup contexts in full."""
    def named(value):
        raw=value.encode('ascii')
        if not 1<=len(raw)<=255:
            raise ValueError('Invalid starter symbol')
        return bytes([len(raw)])+raw
    externals=list(dict.fromkeys(b.symbol for b in bindings))
    shape=fade_record_shape(symbol,externals[0])
    shape[8]=(0x99,bytes.fromhex('69c8000000070201'))
    def fixups(group,base):
        return (0x9d,b''.join(bytes((0xe4 if b.kind=='abs32' else 0xa4,
            b.offset-base,0x16,2,externals.index(b.symbol)+1)) for b in group))
    shape[20:23]=[
        (0x8c,b''.join(named(n)+b'\0' for n in externals[:9])),
        (0xa1,b'\1'+bytes(4)+START_FADE_TEMPLATE[:151]),fixups(bindings[:10],0),
        (0x8c,b''.join(named(n)+b'\0' for n in externals[9:])),
        (0xa1,b'\1'+(151).to_bytes(4,'little')+START_FADE_TEMPLATE[151:]),
        fixups(bindings[10:],151)]
    return shape


MUSIC_SET_TEMPLATE=bytes.fromhex('85c07d0231c03dff0000007c05b8ff000000833d00000000ff0f8500000000c3')
MUSIC_GET_TEMPLATE=bytes.fromhex('833d00000000ff0f850000000031c0c3')


def music_control_record_shape(symbol, bindings):
    """Observed complete flat 9.5b wrapper with two external operands."""
    setter=tuple(b.offset for b in bindings)==(20,27)
    code=MUSIC_SET_TEMPLATE if setter else MUSIC_GET_TEMPLATE
    shape=fade_record_shape(symbol,bindings[0].symbol)
    shape[8]=(0x99,b'\x69'+len(code).to_bytes(4,'little')+bytes.fromhex('070201'))
    raw=bindings[1].symbol.encode('ascii')
    if not 1<=len(raw)<=255:
        raise ValueError('Invalid music backend symbol')
    shape[20]=(0x8c,shape[20][1]+bytes([len(raw)])+raw+b'\0')
    shape[21]=(0xa1,b'\1'+bytes(4)+code)
    shape[22]=(0x9d,bytes((0xe4,bindings[0].offset,0x16,2,1,0xa4,bindings[1].offset,0x16,2,2)))
    return shape


RESET_MUSIC_TEMPLATE=bytes.fromhex('52e80000000031d231c08915000000005ac38bc0')
RESET_MUSIC_END_PUBLIC='lot7p_music_reset_code_end_'


def reset_music_record_shape(symbol, bindings):
    """Pin all 23 compiler bytes before returning the complete 20-byte reset."""
    shape=fade_record_shape(symbol,bindings[0].symbol)
    shape[8]=(0x99,bytes.fromhex('6917000000070201'))
    def named(value):
        raw=value.encode('ascii')
        if not 1<=len(raw)<=255:
            raise ValueError('Invalid reset module symbol')
        return bytes([len(raw)])+raw
    shape[20]=(0x8c,b''.join(named(b.symbol)+b'\0' for b in bindings))
    shape[21]=(0xa1,b'\1'+bytes(4)+RESET_MUSIC_TEMPLATE+bytes.fromhex('31c0c3'))
    shape[22]=(0x9d,bytes.fromhex('a402160201e40c160202'))
    shape[23]=(0x91,b'\2\1'+named(symbol)+bytes(5)+named(RESET_MUSIC_END_PUBLIC)+(20).to_bytes(4,'little')+b'\0')
    return shape


MUSIC_TAIL_TEMPLATE=bytes.fromhex('e9000000008d4000')
MUSIC_TAIL_END_PUBLIC='lot7p_music_tail_code_end_'


def music_tail_record_shape(symbol, external):
    """Validate the complete 11-byte tail module and its unplaced companion."""
    shape=fade_record_shape(symbol,external)
    shape[8]=(0x99,bytes.fromhex('690b000000070201'))
    shape[21]=(0xa1,b'\1'+bytes(4)+MUSIC_TAIL_TEMPLATE+bytes.fromhex('31c0c3'))
    shape[22]=(0x9d,bytes.fromhex('a401160201'))
    raw=MUSIC_TAIL_END_PUBLIC.encode('ascii')
    shape[23]=(0x91,shape[23][1]+bytes([len(raw)])+raw+(8).to_bytes(4,'little')+b'\0')
    return shape


VOICE_FRAME_CALL_TEMPLATE=bytes.fromhex('5589e5e80000000089ec5dc3')
VOICE_FRAME_CALL_PUBLIC='lot7p_music_operation_320a8_'
VOICE_FRAME_CALL_PUBLICS=(VOICE_FRAME_CALL_PUBLIC,'lot7p_runtime_vector_set_')


def voice_frame_call_record_shape(symbol, external):
    """Observed complete flat module for the framed runtime-call entry."""
    shape=fade_record_shape(symbol,external)
    shape[8]=(0x99,bytes.fromhex('690c000000070201'))
    shape[21]=(0xa1,b'\1'+bytes(4)+VOICE_FRAME_CALL_TEMPLATE)
    shape[22]=(0x9d,bytes.fromhex('a404160201'))
    shape[18]=(0x9a,bytes.fromhex('06ff02ff03ff04'))
    del shape[16:18]  # This module emits no _BSS name or segment.
    return shape


VOICE_PAIR_TEMPLATE=bytes.fromhex('5589e55389c389d039d37405e80000000089d8e8000000008d65fc5b5dc38bc0')
VOICE_PAIR_END_PUBLIC='lot7p_voice_pair_code_end_'
VOICE_PAIR_END_CODE=bytes.fromhex('5589e531c089ec5dc3')


def voice_pair_record_shape(symbol, external):
    """Pin the complete 41-byte module before excluding its framed companion."""
    shape=fade_record_shape(symbol,external)
    shape[8]=(0x99,bytes.fromhex('6929000000070201'))
    shape[21]=(0xa1,b'\1'+bytes(4)+VOICE_PAIR_TEMPLATE+VOICE_PAIR_END_CODE)
    shape[22]=(0x9d,bytes.fromhex('a40d160201a414160201'))
    raw=VOICE_PAIR_END_PUBLIC.encode('ascii')
    shape[23]=(0x91,shape[23][1]+bytes([len(raw)])+raw+(32).to_bytes(4,'little')+b'\0')
    return shape


RUNTIME_ERROR_STRING_TEMPLATE=bytes.fromhex('85c07c0583f80f7e06b800000000c38b048500000000c3')


def runtime_error_string_record_shape(symbol, bindings):
    shape=fade_record_shape(symbol,bindings[0].symbol)
    shape[8]=(0x99,bytes.fromhex('6917000000070201'))
    raw=bindings[1].symbol.encode('ascii')
    if not 1<=len(raw)<=255:
        raise ValueError('Invalid runtime error table symbol')
    shape[20]=(0x8c,shape[20][1]+bytes([len(raw)])+raw+b'\0')
    shape[21]=(0xa1,b'\1'+bytes(4)+RUNTIME_ERROR_STRING_TEMPLATE)
    shape[22]=(0x9d,bytes.fromhex('e40a160201e412160202'))
    return shape


NOTE_FIELD_TEMPLATE=bytes.fromhex('5589e55389c38d04d50000000001d0891c45000000008d65fc5b5dc3')

RADIX_DIGIT_PUBLIC='lot7p_runtime_platform_37530_'
RADIX_DIGIT_BINDING=Rel32Binding(25,'lot7p_ascii_lowercase_','FUNCTION_2DCC0','src/game/shared_library_2dcc0.asm')
RADIX_DIGIT_TEMPLATE=bytes.fromhex('5288c23c30720d3c39770931c088d083e830eb3a31c088d0e80000000088c23c6172093c6977050fb6c0eb0e80fa6a720e80fa72770931c088d083e857eb0f80fa73720580fa7a76edb8250000005ac3')

INTEGER_WRAPPER_PUBLIC='lot7p_strtoul_'
INTEGER_WRAPPER_SIGNED_PUBLIC='lot7p_strtol_'
INTEGER_WRAPPER_BINDING=Rel32Binding(4,'lot7p_runtime_platform_373f0_','FUNCTION_373F0','src/game/runtime_platform_373f0.asm')
INTEGER_WRAPPER_TEMPLATE=bytes.fromhex('5131c9e80000000059c351b901000000ebf1')

PATCH_VALIDATOR_PUBLIC='lot7p_validate_patch_file_'
PATCH_VALIDATOR_TEMPLATE=bytes.fromhex('5589e553515689d6e80000000089c185c07d12f7d866a300000000b810000000e9b900000083f8ff750db8110000008d65f45e595b5dc3bb81000000e800000000663d8100741489c8e800000000b80e0000008d65f45e595b5dc3bb08000000ba0000000089f0e80000000085c0741489c8e800000000b80e0000008d65f45e595b5dc3ba000000008d4608e80000000085c07d1489c8e800000000b80f0000008d65f45e595b5dc3bb3f0000008d968100000089c8e800000000663d3f00741489c8e800000000b80e0000008d65f45e595b5dc389c8e80000000031c08d65f45e595b5dc38bc0')
PATCH_VALIDATOR_BINDINGS=(
    Mixed32Binding('rel32',9,'lot7p_patch_file_open_','PATCH_FILE_OPEN','src/game/patch_file_open.asm'),
    Mixed32Binding('abs32',23,'_lot7p_patch_file_error','PATCH_FILE_ERROR','src/game/validate_patch_file.asm'),
    Mixed32Binding('rel32',61,'lot7p_patch_file_read_','PATCH_FILE_READ','src/game/patch_file_read.asm'),
    Mixed32Binding('rel32',74,'lot7p_patch_file_close_','PATCH_FILE_CLOSE','src/game/patch_file_close.asm'),
    Mixed32Binding('abs32',97,'_lot7p_patch_signature','PATCH_FILE_SIGNATURE','src/game/shared_data.asm'),
    Mixed32Binding('rel32',104,'lot7p_compare_patch_signature_','COMPARE_STRING_LIMIT','src/game/runtime_strings.asm'),
    Mixed32Binding('rel32',115,'lot7p_patch_file_close_','PATCH_FILE_CLOSE','src/game/patch_file_close.asm'),
    Mixed32Binding('abs32',133,'_lot7p_patch_version','PATCH_FILE_VERSION','src/game/shared_data.asm'),
    Mixed32Binding('rel32',141,'lot7p_compare_patch_version_','COMPARE_PATCH_VERSION','src/game/compare_strings_words.asm'),
    Mixed32Binding('rel32',152,'lot7p_patch_file_close_','PATCH_FILE_CLOSE','src/game/patch_file_close.asm'),
    Mixed32Binding('rel32',183,'lot7p_patch_file_read_','PATCH_FILE_READ','src/game/patch_file_read.asm'),
    Mixed32Binding('rel32',196,'lot7p_patch_file_close_','PATCH_FILE_CLOSE','src/game/patch_file_close.asm'),
    Mixed32Binding('rel32',216,'lot7p_patch_file_close_','PATCH_FILE_CLOSE','src/game/patch_file_close.asm'),
)






MUSIC_ERROR_PUBLIC='lot7p_music_error_message_'
MUSIC_ERROR_BINDINGS=(
    Mixed32Binding(**{'kind': 'abs32', 'offset': 98, 'symbol': '_lot7p_music_error_ok', 'define': 'STATE_FFC', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 107, 'symbol': '_lot7p_music_error_voices_unavailable', 'define': 'STATE_1000', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 116, 'symbol': '_lot7p_music_error_base_port', 'define': 'STATE_101C', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 125, 'symbol': '_lot7p_music_error_irq', 'define': 'STATE_1030', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 134, 'symbol': '_lot7p_music_error_dma', 'define': 'STATE_104C', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 143, 'symbol': '_lot7p_music_error_os_loaded', 'define': 'STATE_1068', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 152, 'symbol': '_lot7p_music_error_os_not_loaded', 'define': 'STATE_107C', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 161, 'symbol': '_lot7p_music_error_card_memory', 'define': 'STATE_109C', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 170, 'symbol': '_lot7p_music_error_dma_busy', 'define': 'STATE_10C8', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 179, 'symbol': '_lot7p_music_error_interrupt_handlers', 'define': 'STATE_10E8', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 188, 'symbol': '_lot7p_music_error_dma_response', 'define': 'STATE_1104', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 197, 'symbol': '_lot7p_music_error_card_not_found', 'define': 'STATE_1124', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 206, 'symbol': '_lot7p_music_error_card_in_use', 'define': 'STATE_1140', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 215, 'symbol': '_lot7p_music_error_multiplex_interrupts', 'define': 'STATE_1170', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 224, 'symbol': '_lot7p_music_error_timer', 'define': 'STATE_1194', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 233, 'symbol': '_lot7p_music_error_patch_format', 'define': 'STATE_11B0', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 242, 'symbol': '_lot7p_music_error_patch_version', 'define': 'STATE_11CC', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 251, 'symbol': '_lot7p_music_error_dos', 'define': 'STATE_11EC', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 260, 'symbol': '_lot7p_music_error_file_not_found', 'define': 'STATE_11F8', 'target_source': 'src/game/shared_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 269, 'symbol': '_lot7p_music_error_unknown', 'define': 'STATE_1208', 'target_source': 'src/game/shared_data.asm'}),
)
MUSIC_ERROR_TEMPLATE=bytes.fromhex('000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000005589e54083f8120f87b30000002eff248500000000b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3b80000000089ec5dc3')

ENVIRONMENT_PUBLIC='lot7p_find_environment_value_'
ENVIRONMENT_TEMPLATE=bytes.fromhex('53515256575589e5508b3d0000000085ff743585c07431e80000000089c6eb228b55fc89c889f3e80000000085c0750f8d043180383d75078d460101c8eb0b83c7048b0f85c975d831c0c95f5e5a595bc3')
ENVIRONMENT_BINDINGS=(
    Mixed32Binding(**{'kind': 'abs32', 'offset': 11, 'symbol': '_lot7p_environment_vector', 'define': 'ENVIRONMENT_VECTOR', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm'}),
    Mixed32Binding(**{'kind': 'rel32', 'offset': 24, 'symbol': 'lot7p_environment_string_length_', 'define': 'STRING_LENGTH', 'target_source': 'src/game/runtime_strings.asm'}),
    Mixed32Binding(**{'kind': 'rel32', 'offset': 40, 'symbol': 'lot7p_compare_string_prefix_ignore_case_', 'define': 'COMPARE_STRING_PREFIX', 'target_source': 'src/game/compare_string_prefix_ignore_case.asm'}),
)

def environment_record_shape():
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f63')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('2951000000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0x8c,bytes.fromhex('195f6c6f7437705f656e7669726f6e6d656e745f766563746f7200206c6f7437705f656e7669726f6e6d656e745f737472696e675f6c656e6774685f00286c6f7437705f636f6d706172655f737472696e675f7072656669785f69676e6f72655f636173655f00')),
        (0xa1,bytes.fromhex('80010000000053515256575589e5508b3d0000000085ff743585c07431e80000000089c6eb228b55fc89c889f3e80000000085c0750f8d043180383d75078d460101c8eb0b83c7048b0f85c975d831c0c95f5e5a595bc3')),
        (0x9d,bytes.fromhex('e40b5601a4185602a4285603')),
        (0x91,bytes.fromhex('00011d6c6f7437705f66696e645f656e7669726f6e6d656e745f76616c75655f0000000000')),
        (0x88,bytes.fromhex('809f6d6174683372')),
        (0x8a,bytes.fromhex('00')),
    ]

ERRNO_ADDRESS_PUBLIC='lot7p_errno_address_'
ERRNO_ADDRESS_TEMPLATE=bytes.fromhex('b800000000c3')
ERRNO_ADDRESS_BINDING=Abs32Binding(1,'_lot7p_errno_value','ERRNO_VALUE','src/game/runtime_entry.asm')
ERRNO_INVALID_PUBLIC='lot7p_invalid_argument_error_'
ERRNO_INVALID_TEMPLATE=bytes.fromhex('e800000000c70009000000b8ffffffffc3')
ERRNO_INVALID_BINDING=Rel32Binding(1,'lot7p_errno_address_','ERRNO_ADDRESS','src/game/errno_address.asm')

def errno_address_record_shape():
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550055f54455854')),
        (0x99,bytes.fromhex('2906000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('125f6c6f7437705f6572726e6f5f76616c756500')),
        (0xa1,bytes.fromhex('0100000000b800000000c3')),
        (0x9d,bytes.fromhex('e401160201')),
        (0x91,bytes.fromhex('0201146c6f7437705f6572726e6f5f616464726573735f0000000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

def errno_invalid_record_shape():
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f63')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('2911000000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0x8c,bytes.fromhex('146c6f7437705f6572726e6f5f616464726573735f00')),
        (0xa1,bytes.fromhex('800100000000e800000000c70009000000b8ffffffffc3')),
        (0x9d,bytes.fromhex('a4015601')),
        (0x91,bytes.fromhex('00011d6c6f7437705f696e76616c69645f617267756d656e745f6572726f725f0000000000')),
        (0x88,bytes.fromhex('809f6d6174683372')),
        (0x8a,bytes.fromhex('00')),
    ]









FX11_PUBLIC='lot7p_fx_operation_11_'
FX11_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 39, 'symbol': '_lot7p_fx_device', 'define': 'FX_DEVICE', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 61, 'symbol': 'lot7p_fx11_backend0_', 'define': 'FUNCTION_29977', 'target_source': 'src/game/audio_backend_dispatch_29795.asm'}, {'kind': 'abs32', 'offset': 85, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 96, 'symbol': 'lot7p_fx11_backend5_', 'define': 'FUNCTION_2A9AC', 'target_source': 'src/game/audio_backend_dispatch_29ebd.asm'}, {'kind': 'abs32', 'offset': 116, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 127, 'symbol': 'lot7p_fx11_backend2_', 'define': 'FUNCTION_288D8', 'target_source': 'src/game/audio_backend_query_28820.asm'}, {'kind': 'abs32', 'offset': 147, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 158, 'symbol': 'lot7p_fx11_backend7_', 'define': 'FUNCTION_2B224', 'target_source': 'src/game/audio_backend_query_2b1d0.asm'}, {'kind': 'abs32', 'offset': 178, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'abs32', 'offset': 190, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}])
FX11_TEMPLATE=bytes.fromhex('000000000000000000000000000000000000000000000000000000000000000053515256578b150000000083fa070f87880000002eff249500000000e80000000085c00f847d000000bf03000000b8feffffff893d000000005f5e5a595bc3e80000000085c0745eb901000000b8feffffff890d000000005f5e5a595bc3e80000000085c0743fbe01000000b8feffffff8935000000005f5e5a595bc3e80000000085c07420bb01000000b8feffffff891d000000005f5e5a595bc3c705000000000200000031c05f5e5a595bc38bc0')

def fx11_record_shape():
    """Pin all 211 compiler bytes, both publics and 19 fixup roles."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('69d3000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('105f6c6f7437705f66785f64657669636500146c6f7437705f667831315f6261636b656e64305f000f5f6c6f7437705f66785f6572726f7200146c6f7437705f667831315f6261636b656e64355f00146c6f7437705f667831315f6261636b656e64325f00146c6f7437705f667831315f6261636b656e64375f00')),
        (0xa1,bytes.fromhex('01000000003c0000003c0000007e000000bc000000bc0000005f0000003c0000009d00000053515256578b150000000083fa070f87880000002eff249500000000e80000000085c00f847d000000bf03000000b8feffffff893d000000005f5e5a595bc3e80000000085c0745eb901000000b8feffffff890d000000005f5e5a595bc3e80000000085c0743fbe01000000b8feffffff8935000000005f5e5a595bc3e80000000085c07420bb01000000b8feffffff')),
        (0x9d,bytes.fromhex('e400140201e404140201e408140201e40c140201e410140201e414140201e418140201e41c140201e427160201e438140201a43d160202e455160203a460160204e474160203a47f160205e493160203a49e160206')),
        (0xa1,bytes.fromhex('01b0000000891d000000005f5e5a595bc3c705000000000200000031c05f5e5a595bc38bc031c0c3')),
        (0x9d,bytes.fromhex('e402160203e40e160203')),
        (0x91,bytes.fromhex('0201166c6f7437705f66785f6f7065726174696f6e5f31315f20000000000f6c6f7437705f667831315f656e645fd000000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]


FX05_PUBLIC='lot7p_fx_operation_05_'
FX05_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 38, 'symbol': '_lot7p_fx_device', 'define': 'FX_DEVICE', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 60, 'symbol': 'lot7p_fx05_backend0_', 'define': 'FUNCTION_29B90', 'target_source': 'src/game/audio_backend_dispatch_29795.asm'}, {'kind': 'abs32', 'offset': 81, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 91, 'symbol': 'lot7p_fx05_backend2_', 'define': 'FUNCTION_289A8', 'target_source': 'src/game/audio_backend_query_28820.asm'}, {'kind': 'abs32', 'offset': 112, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'abs32', 'offset': 131, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}])
FX05_TEMPLATE=bytes.fromhex('0000000000000000000000000000000000000000000000000000000000000000565789c68b3d0000000031c083ff0777462eff24bd0000000089f0e80000000083f8ff7542b903000000b8feffffff890d000000005f5ec389f0e80000000083f8ff7523bb03000000b8feffffff891d000000005f5ec3ba02000000b8ffffffff8915000000005f5ec38bc0')

def fx05_record_shape():
    """Pin all 143 compiler bytes, both publics and 15 fixup roles."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('698f000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('105f6c6f7437705f66785f64657669636500146c6f7437705f667830355f6261636b656e64305f000f5f6c6f7437705f66785f6572726f7200146c6f7437705f667830355f6261636b656e64325f00')),
        (0xa1,bytes.fromhex('01000000003900000039000000580000007700000077000000870000003900000087000000565789c68b3d0000000031c083ff0777462eff24bd0000000089f0e80000000083f8ff7542b903000000b8feffffff890d000000005f5ec389f0e80000000083f8ff7523bb03000000b8feffffff891d000000005f5ec3ba02000000b8ffffffff8915000000005f5ec38bc031c0c3')),
        (0x9d,bytes.fromhex('e400140201e404140201e408140201e40c140201e410140201e414140201e418140201e41c140201e426160201e435140201a43c160202e451160203a45b160204e470160203e483160203')),
        (0x91,bytes.fromhex('0201166c6f7437705f66785f6f7065726174696f6e5f30355f20000000000f6c6f7437705f667830355f656e645f8c00000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]


FX04_PUBLIC='lot7p_fx_operation_04_'
FX04_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 4, 'symbol': 'lot7p_fx04_standard_backend_', 'define': 'TABLE_TARGET_1', 'target_source': 'src/game/audio_backend_dispatch_29ebd.asm'}, {'kind': 'abs32', 'offset': 8, 'symbol': 'lot7p_fx04_backend2_', 'define': 'TABLE_TARGET_2', 'target_source': 'src/game/audio_backend_query_28820.asm'}, {'kind': 'abs32', 'offset': 20, 'symbol': 'lot7p_fx04_backend5_', 'define': 'TABLE_TARGET_5', 'target_source': 'src/game/audio_backend_dispatch_29ebd.asm'}, {'kind': 'abs32', 'offset': 24, 'symbol': 'lot7p_fx04_standard_backend_', 'define': 'TABLE_TARGET_6', 'target_source': 'src/game/audio_backend_dispatch_29ebd.asm'}, {'kind': 'abs32', 'offset': 33, 'symbol': '_lot7p_fx_device', 'define': 'FX_DEVICE', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 51, 'symbol': 'lot7p_probe_optional_fx_', 'define': 'FUNCTION_27374', 'target_source': 'src/game/audio_backend_26954.asm'}, {'kind': 'rel32', 'offset': 59, 'symbol': 'lot7p_fx04_standard_backend_', 'define': 'FUNCTION_2A4FE', 'target_source': 'src/game/audio_backend_dispatch_29ebd.asm'}, {'kind': 'rel32', 'offset': 64, 'symbol': 'lot7p_fx04_optional_backend_', 'define': 'FUNCTION_270D4', 'target_source': 'src/game/audio_backend_26954.asm'}])
FX04_TEMPLATE=bytes.fromhex('0000000000000000000000000000000000000000000000000000000000000000a10000000083f80777202eff248500000000e80000000085c00f8400000000e900000000b8ff000000c331c0c38d4000')

def fx04_record_shape():
    """Pin all 86 compiler bytes, both publics and 13 fixup roles."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('6956000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('1c6c6f7437705f667830345f7374616e646172645f6261636b656e645f00146c6f7437705f667830345f6261636b656e64325f00146c6f7437705f667830345f6261636b656e64355f00105f6c6f7437705f66785f64657669636500186c6f7437705f70726f62655f6f7074696f6e616c5f66785f001c6c6f7437705f667830345f6f7074696f6e616c5f6261636b656e645f00')),
        (0xa1,bytes.fromhex('01000000003200000000000000000000004400000044000000000000000000000044000000a10000000083f80777202eff248500000000e80000000085c00f8400000000e900000000b8ff000000c331c0c38d4000b801000000c3')),
        (0x9d,bytes.fromhex('e400140201e404160201e408160202e40c140201e410140201e414160203e418160201e41c140201e421160204e42e140201a433160205a43b160201a440160206')),
        (0x91,bytes.fromhex('0201166c6f7437705f66785f6f7065726174696f6e5f30345f20000000000f6c6f7437705f667830345f656e645f5000000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]





class VoiceConfigFirstFragment(Mixed32Fragment):pass
class VoiceConfigSecondFragment(Mixed32Fragment):pass

VOICE_CONFIG_PUBLICS={'lot7p_voice_configure_first_': 'voice_support_35c70', 'lot7p_voice_configure_second_': 'voice_support_35c94'}
VOICE_CONFIG_FIRST_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 6, 'symbol': '_lot7p_voice_index_bytes', 'define': 'STATE_32EE', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm'}, {'kind': 'rel32', 'offset': 22, 'symbol': 'lot7p_configure_voice_channel_', 'define': 'FUNCTION_36B20', 'target_source': 'src/game/runtime_platform_36b20.asm'}])
VOICE_CONFIG_FIRST_TEMPLATE=bytes.fromhex('5589e55280b800000000007504b003eb0b89c231c0e80000000030c08d65fc5a5dc38bc0')

def voice_config_first_record_shape():
    """Pin both publics, the byte lookup, native call and unplaced framed companion."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('692d000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('185f6c6f7437705f766f6963655f696e6465785f6279746573001e6c6f7437705f636f6e6669677572655f766f6963655f6368616e6e656c5f00')),
        (0xa1,bytes.fromhex('01000000005589e55280b800000000007504b003eb0b89c231c0e80000000030c08d65fc5a5dc38bc05589e531c089ec5dc3')),
        (0x9d,bytes.fromhex('e406160201a416160202')),
        (0x91,bytes.fromhex('02011c6c6f7437705f766f6963655f636f6e6669677572655f66697273745f00000000001a6c6f7437705f766f6963655f636f6e6669677572655f656e645f2400000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

VOICE_CONFIG_SECOND_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 6, 'symbol': '_lot7p_voice_index_bytes', 'define': 'STATE_32EE', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm'}, {'kind': 'rel32', 'offset': 25, 'symbol': 'lot7p_configure_voice_channel_', 'define': 'FUNCTION_36B20', 'target_source': 'src/game/runtime_platform_36b20.asm'}])
VOICE_CONFIG_SECOND_TEMPLATE=bytes.fromhex('5589e55280b800000000007504b003eb0e89c2b801000000e80000000030c08d65fc5a5dc38d4000')

def voice_config_second_record_shape():
    """Pin both publics, the byte lookup, native call and unplaced framed companion."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('6931000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('185f6c6f7437705f766f6963655f696e6465785f6279746573001e6c6f7437705f636f6e6669677572655f766f6963655f6368616e6e656c5f00')),
        (0xa1,bytes.fromhex('01000000005589e55280b800000000007504b003eb0e89c2b801000000e80000000030c08d65fc5a5dc38d40005589e531c089ec5dc3')),
        (0x9d,bytes.fromhex('e406160201a419160202')),
        (0x91,bytes.fromhex('02011d6c6f7437705f766f6963655f636f6e6669677572655f7365636f6e645f00000000001a6c6f7437705f766f6963655f636f6e6669677572655f656e645f2800000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

class StackDistanceFragment(Abs32Fragment):pass
class VoiceFlagFragment(Abs32Fragment):pass

RUNTIME_SMALL_PUBLICS={'lot7p_available_stack_bytes_': 'available_stack_bytes', 'lot7p_set_voice_runtime_flag_1_': 'voice_operation_30140'}
STACK_DISTANCE_BINDINGS=tuple(Abs32Binding(**b) for b in [{'offset': 4, 'symbol': '_lot7p_stack_bottom', 'define': 'STACK_BOTTOM', 'target_source': 'src/game/sound_driver_data.asm'}])
STACK_DISTANCE_TEMPLATE=bytes.fromhex('89e02b0500000000c3')

def stack_distance_record_shape():
    """Pin both publics, the complete compiler object and unplaced padding."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('690f000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('135f6c6f7437705f737461636b5f626f74746f6d00')),
        (0xa1,bytes.fromhex('010000000089e02b0500000000c38d400031c0c3')),
        (0x9d,bytes.fromhex('e404160201')),
        (0x91,bytes.fromhex('02011c6c6f7437705f617661696c61626c655f737461636b5f62797465735f0000000000196c6f7437705f737461636b5f64697374616e63655f656e645f0c00000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

VOICE_FLAG_BINDINGS=tuple(Abs32Binding(**b) for b in [{'offset': 6, 'symbol': '_lot7p_voice_runtime_flag_1', 'define': 'VOICE_RUNTIME_FLAG_1', 'target_source': 'src/game/initialize_voice_runtime.asm'}])
VOICE_FLAG_TEMPLATE=bytes.fromhex('5589e52418a20000000089ec5dc38bc0')

def voice_flag_record_shape():
    """Pin both publics, the complete compiler object and unplaced padding."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('6919000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('1b5f6c6f7437705f766f6963655f72756e74696d655f666c61675f3100')),
        (0xa1,bytes.fromhex('01000000005589e52418a20000000089ec5dc38bc05589e531c089ec5dc3')),
        (0x9d,bytes.fromhex('e406160201')),
        (0x91,bytes.fromhex('02011f6c6f7437705f7365745f766f6963655f72756e74696d655f666c61675f315f0000000000156c6f7437705f766f6963655f666c61675f656e645f1000000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

class VoiceResetFragment(Abs32Fragment):pass
class VoiceIncrementFragment(Abs32Fragment):pass

VOICE_CRITICAL_PUBLICS={'lot7p_reset_voice_critical_state_': 'reset', 'lot7p_increment_voice_critical_depth_': 'increment'}
VOICE_RESET_BINDINGS=tuple(Abs32Binding(**b) for b in [{'offset': 3, 'symbol': '_lot7p_voice_state', 'define': 'STATE_332C', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm'}, {'offset': 12, 'symbol': '_lot7p_voice_critical_depth', 'define': 'VOICE_CRITICAL_DEPTH', 'target_source': 'src/game/voice_support_35c03.asm'}])
VOICE_RESET_TEMPLATE=bytes.fromhex('66c70500000000000066c705000000000000c3')
VOICE_INCREMENT_BINDINGS=tuple(Abs32Binding(**b) for b in [{'offset': 3, 'symbol': '_lot7p_voice_critical_depth', 'define': 'VOICE_CRITICAL_DEPTH', 'target_source': 'src/game/voice_support_35c03.asm'}])
VOICE_INCREMENT_TEMPLATE=bytes.fromhex('66ff0500000000c3')

def voice_critical_record_shape():
    """Pin both procedures, their three operands and the unplaced alignment byte."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('691c000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('125f6c6f7437705f766f6963655f7374617465001b5f6c6f7437705f766f6963655f637269746963616c5f646570746800')),
        (0xa1,bytes.fromhex('010000000066c70500000000000066c705000000000000c39066ff0500000000c3')),
        (0x9d,bytes.fromhex('e403160201e40c160202e417160202')),
        (0x91,bytes.fromhex('0201216c6f7437705f72657365745f766f6963655f637269746963616c5f73746174655f0000000000256c6f7437705f696e6372656d656e745f766f6963655f637269746963616c5f64657074685f1400000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

FX09_PUBLIC='lot7p_fx_operation_09_'
FX09_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 38, 'symbol': '_lot7p_fx_device', 'define': 'FX_DEVICE', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 60, 'symbol': 'lot7p_fx09_backend0_', 'define': 'FUNCTION_29C68', 'target_source': 'src/game/audio_backend_dispatch_29795.asm'}, {'kind': 'abs32', 'offset': 80, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 90, 'symbol': 'lot7p_fx09_backend5_', 'define': 'FUNCTION_2AB24', 'target_source': 'src/game/audio_backend_dispatch_29ebd.asm'}, {'kind': 'rel32', 'offset': 107, 'symbol': 'lot7p_fx09_backend2_', 'define': 'FUNCTION_289A8', 'target_source': 'src/game/audio_backend_query_28820.asm'}, {'kind': 'abs32', 'offset': 127, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'abs32', 'offset': 146, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}])
FX09_TEMPLATE=bytes.fromhex('0000000000000000000000000000000000000000000000000000000000000000515689c18b350000000031c083fe0777552eff24b50000000089c8e80000000085c07452b903000000b8feffffff890d000000005e59c389c8e8000000005e59c3baff00000089c829dae80000000085c07423bb03000000b8feffffff891d000000005e59c3ba02000000b8ffffffff8915000000005e59c38d4000')

def fx09_record_shape():
    """Pin all 159 compiler bytes, both publics and 16 fixup roles."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('699f000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('105f6c6f7437705f66785f64657669636500146c6f7437705f667830395f6261636b656e64305f000f5f6c6f7437705f66785f6572726f7200146c6f7437705f667830395f6261636b656e64355f00146c6f7437705f667830395f6261636b656e64325f00')),
        (0xa1,bytes.fromhex('01000000003900000039000000610000008600000086000000570000003900000096000000515689c18b350000000031c083fe0777552eff24b50000000089c8e80000000085c07452b903000000b8feffffff890d000000005e59c389c8e8000000005e59c3baff00000089c829dae80000000085c07423bb03000000b8feffffff891d000000005e59c3ba02000000b8ffffffff8915000000005e59c38d400031c0c3')),
        (0x9d,bytes.fromhex('e400140201e404140201e408140201e40c140201e410140201e414140201e418140201e41c140201e426160201e435140201a43c160202e450160203a45a160204a46b160205e47f160203e492160203')),
        (0x91,bytes.fromhex('0201166c6f7437705f66785f6f7065726174696f6e5f30395f20000000000f6c6f7437705f667830395f656e645f9c00000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]


FX01_PUBLIC='lot7p_fx_operation_01_'
FX01_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 35, 'symbol': '_lot7p_fx_device', 'define': 'FX_DEVICE', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 55, 'symbol': 'lot7p_fx01_backend0_', 'define': 'FUNCTION_2A770', 'target_source': 'src/game/audio_backend_dispatch_29ebd.asm'}, {'kind': 'abs32', 'offset': 77, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 87, 'symbol': 'lot7p_fx01_backend5_', 'define': 'FUNCTION_2B1B0', 'target_source': 'src/game/audio_backend_dispatch_2ad20.asm'}, {'kind': 'rel32', 'offset': 97, 'symbol': 'lot7p_fx01_backend2_', 'define': 'FUNCTION_28CF0', 'target_source': 'src/game/audio_backend_query_28820.asm'}, {'kind': 'rel32', 'offset': 107, 'symbol': 'lot7p_fx01_backend7_', 'define': 'FUNCTION_2B4DC', 'target_source': 'src/game/audio_backend_query_2b1d0.asm'}, {'kind': 'abs32', 'offset': 118, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}])
FX01_TEMPLATE=bytes.fromhex('00000000000000000000000000000000000000000000000000000000000000005352a10000000031d283f80777462eff248500000000e80000000089c285c07442bb03000000baffffffff891d0000000089d05a5bc3e80000000089d05a5bc3e80000000089d05a5bc3e80000000089d05a5bc3c7050000000002000000baffffffff89d05a5bc3')

def fx01_record_shape():
    """Pin all 139 compiler bytes, both publics and 16 fixup roles."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('698b000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('105f6c6f7437705f66785f64657669636500146c6f7437705f667830315f6261636b656e64305f000f5f6c6f7437705f66785f6572726f7200146c6f7437705f667830315f6261636b656e64355f00146c6f7437705f667830315f6261636b656e64325f00146c6f7437705f667830315f6261636b656e64375f00')),
        (0xa1,bytes.fromhex('0100000000360000003600000060000000740000007400000056000000360000006a0000005352a10000000031d283f80777462eff248500000000e80000000089c285c07442bb03000000baffffffff891d0000000089d05a5bc3e80000000089d05a5bc3e80000000089d05a5bc3e80000000089d05a5bc3c7050000000002000000baffffffff89d05a5bc331c0c3')),
        (0x9d,bytes.fromhex('e400140201e404140201e408140201e40c140201e410140201e414140201e418140201e41c140201e423160201e432140201a437160202e44d160203a457160204a461160205a46b160206e476160203')),
        (0x91,bytes.fromhex('0201166c6f7437705f66785f6f7065726174696f6e5f30315f20000000000f6c6f7437705f667830315f656e645f8800000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

FX12_PUBLIC='lot7p_fx_operation_12_'
FX12_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 35, 'symbol': '_lot7p_fx_device', 'define': 'FX_DEVICE', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 53, 'symbol': 'lot7p_fx12_backend0_', 'define': 'FUNCTION_29940', 'target_source': 'src/game/audio_backend_dispatch_29795.asm'}, {'kind': 'abs32', 'offset': 73, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 81, 'symbol': 'lot7p_fx12_backend5_', 'define': 'FUNCTION_2A9E8', 'target_source': 'src/game/audio_backend_dispatch_29ebd.asm'}, {'kind': 'abs32', 'offset': 101, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'abs32', 'offset': 110, 'symbol': '_lot7p_fx_error', 'define': 'FX_ERROR', 'target_source': 'src/game/runtime_initialized_state.asm'}])
FX12_TEMPLATE=bytes.fromhex('00000000000000000000000000000000000000000000000000000000000000005351a10000000083f80777402eff248500000000e80000000085c07439b903000000b8feffffff890d00000000595bc3e80000000085c0741dbb01000000b8feffffff891d00000000595bc3c705000000000200000031c0595bc3')

def fx12_record_shape():
    """Pin all 127 compiler bytes, both publics, unplaced padding and fifteen fixups."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('697f000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('105f6c6f7437705f66785f64657669636500146c6f7437705f667831325f6261636b656e64305f000f5f6c6f7437705f66785f6572726f7200146c6f7437705f667831325f6261636b656e64355f00')),
        (0xa1,bytes.fromhex('01000000003400000034000000760000006c0000006c0000005000000034000000760000005351a10000000083f80777402eff248500000000e80000000085c07439b903000000b8feffffff890d00000000595bc3e80000000085c0741dbb01000000b8feffffff891d00000000595bc3c705000000000200000031c0595bc39031c0c3')),
        (0x9d,bytes.fromhex('e400140201e404140201e408140201e40c140201e410140201e414140201e418140201e41c140201e423160201e430140201a435160202e449160203a451160204e465160203e46e160203')),
        (0x91,bytes.fromhex('0201166c6f7437705f66785f6f7065726174696f6e5f31325f20000000000f6c6f7437705f667831325f656e645f7c00000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

FX10_PUBLIC='lot7p_fx_operation_10_'
FX10_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 35, 'symbol': '_lot7p_fx_device', 'define': 'FX_DEVICE', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 53, 'symbol': 'lot7p_fx10_backend0_', 'define': 'FUNCTION_29917', 'target_source': 'src/game/audio_backend_dispatch_29795.asm'}, {'kind': 'rel32', 'offset': 60, 'symbol': 'lot7p_fx10_backend5_', 'define': 'FUNCTION_2A974', 'target_source': 'src/game/audio_backend_dispatch_29ebd.asm'}, {'kind': 'rel32', 'offset': 67, 'symbol': 'lot7p_fx10_backend2_', 'define': 'FUNCTION_28C34', 'target_source': 'src/game/audio_backend_query_28820.asm'}, {'kind': 'rel32', 'offset': 74, 'symbol': 'lot7p_fx10_backend7_', 'define': 'FUNCTION_2B41C', 'target_source': 'src/game/audio_backend_query_2b1d0.asm'}])
FX10_TEMPLATE=bytes.fromhex('0000000000000000000000000000000000000000000000000000000000000000528b150000000083fa0777242eff249500000000e8000000005ac3e8000000005ac3e8000000005ac3e8000000005ac331c05ac3')

def fx10_record_shape():
    """Pin all 87 compiler bytes, both publics and all fourteen fixup roles."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('6957000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('105f6c6f7437705f66785f64657669636500146c6f7437705f667831305f6261636b656e64305f00146c6f7437705f667831305f6261636b656e64355f00146c6f7437705f667831305f6261636b656e64325f00146c6f7437705f667831305f6261636b656e64375f00')),
        (0xa1,bytes.fromhex('010000000034000000340000004200000050000000500000003b0000003400000049000000528b150000000083fa0777242eff249500000000e8000000005ac3e8000000005ac3e8000000005ac3e8000000005ac331c05ac331c0c3')),
        (0x9d,bytes.fromhex('e400140201e404140201e408140201e40c140201e410140201e414140201e418140201e41c140201e423160201e430140201a435160202a43c160203a443160204a44a160205')),
        (0x91,bytes.fromhex('0201166c6f7437705f66785f6f7065726174696f6e5f31305f20000000000f6c6f7437705f667831305f656e645f5400000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

FX03_PUBLIC='lot7p_fx_operation_03_'
FX03_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 36, 'symbol': '_lot7p_fx_device', 'define': 'FX_DEVICE', 'target_source': 'src/game/runtime_initialized_state.asm'}, {'kind': 'rel32', 'offset': 54, 'symbol': 'lot7p_probe_optional_fx_', 'define': 'FUNCTION_27374', 'target_source': 'src/game/audio_backend_26954.asm'}, {'kind': 'rel32', 'offset': 65, 'symbol': 'lot7p_fx03_backend0_', 'define': 'FUNCTION_27178', 'target_source': 'src/game/audio_backend_26954.asm'}, {'kind': 'rel32', 'offset': 74, 'symbol': 'lot7p_fx03_backend1_', 'define': 'FUNCTION_2A4C8', 'target_source': 'src/game/audio_backend_dispatch_29ebd.asm'}, {'kind': 'rel32', 'offset': 83, 'symbol': 'lot7p_fx03_backend2_', 'define': 'FUNCTION_28A68', 'target_source': 'src/game/audio_backend_query_28820.asm'}, {'kind': 'rel32', 'offset': 92, 'symbol': 'lot7p_fx03_backend5_', 'define': 'FUNCTION_2ABD0', 'target_source': 'src/game/audio_backend_dispatch_29ebd.asm'}])
FX03_TEMPLATE=bytes.fromhex('00000000000000000000000000000000000000000000000000000000000000005289c2a10000000083f80777332eff248500000000e80000000085c0740989d0e8000000005ac389d0e8000000005ac389d0e8000000005ac389d0e8000000005ac38bc0')

def fx03_record_shape():
    """Pin all 103 compiler bytes, both publics and all fifteen fixup roles."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('6967000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('105f6c6f7437705f66785f64657669636500186c6f7437705f70726f62655f6f7074696f6e616c5f66785f00146c6f7437705f667830335f6261636b656e64305f00146c6f7437705f667830335f6261636b656e64315f00146c6f7437705f667830335f6261636b656e64325f00146c6f7437705f667830335f6261636b656e64355f00')),
        (0xa1,bytes.fromhex('010000000035000000470000005000000060000000600000005900000047000000600000005289c2a10000000083f80777332eff248500000000e80000000085c0740989d0e8000000005ac389d0e8000000005ac389d0e8000000005ac389d0e8000000005ac38bc031c0c3')),
        (0x9d,bytes.fromhex('e400140201e404140201e408140201e40c140201e410140201e414140201e418140201e41c140201e424160201e431140201a436160202a441160203a44a160204a453160205a45c160206')),
        (0x91,bytes.fromhex('0201166c6f7437705f66785f6f7065726174696f6e5f30335f20000000000f6c6f7437705f667830335f656e645f6400000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

HEAP_GROWTH_PUBLIC='lot7p_initialize_heap_growth_'
HEAP_GROWTH_BINDING=Abs32Binding(**{'offset': 2, 'symbol': '_lot7p_heap_grow_size', 'define': 'HEAP_GROW_SIZE', 'target_source': 'src/game/runtime_file_and_opl_data.asm'})
HEAP_GROWTH_TEMPLATE=bytes.fromhex('c7050000000000800000c3')

def heap_growth_record_shape():
    """Pin the complete eleven-byte initializer module and its sole DATA operand."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('690b000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('155f6c6f7437705f686561705f67726f775f73697a6500')),
        (0xa1,bytes.fromhex('0100000000c7050000000000800000c3')),
        (0x9d,bytes.fromhex('e402160201')),
        (0x91,bytes.fromhex('02011d6c6f7437705f696e697469616c697a655f686561705f67726f7774685f0000000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

MUSIC_REGISTER_PUBLIC='lot7p_register_music_callback_'
MUSIC_REGISTER_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 10, 'symbol': 'lot7p_music_callback_31f4c_', 'define': 'CODE_31F4C', 'target_source': 'src/game/music_operation_31f4c.asm'}, {'kind': 'rel32', 'offset': 15, 'symbol': 'lot7p_native_music_37184_', 'define': 'FUNCTION_37184', 'target_source': 'src/game/runtime_platform_37184.asm'}])
MUSIC_REGISTER_TEMPLATE=bytes.fromhex('5589e552babb000000b800000000e8000000008d65fc5a5dc38d4000')

def music_register_record_shape():
    """Pin the complete framed module, including its nine-byte companion."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('6925000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('1b6c6f7437705f6d757369635f63616c6c6261636b5f33316634635f00196c6f7437705f6e61746976655f6d757369635f33373138345f00')),
        (0xa1,bytes.fromhex('01000000005589e552babb000000b800000000e8000000008d65fc5a5dc38d40005589e531c089ec5dc3')),
        (0x9d,bytes.fromhex('e40a160201a40f160202')),
        (0x91,bytes.fromhex('02011e6c6f7437705f72656769737465725f6d757369635f63616c6c6261636b5f0000000000196c6f7437705f6d757369635f72656769737465725f656e645f1c00000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

MUSIC_CONFIG1_PUBLIC='lot7p_configure_music_callbacks_1_'
MUSIC_CONFIG1_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'rel32', 'offset': 6, 'symbol': 'lot7p_probe_music_backend_1_', 'define': 'FUNCTION_2DAE8', 'target_source': 'src/game/audio_library_2da30.asm'}, {'kind': 'abs32', 'offset': 28, 'symbol': '_lot7p_music_error', 'define': 'MUSIC_ERROR', 'target_source': 'src/game/start_music_fade.asm'}, {'kind': 'abs32', 'offset': 36, 'symbol': 'lot7p_music1_slot0_', 'define': 'CODE_2DB28', 'target_source': 'src/game/audio_library_2da30.asm'}, {'kind': 'abs32', 'offset': 43, 'symbol': 'lot7p_music1_slot1_', 'define': 'CODE_2DB40', 'target_source': 'src/game/audio_library_2da30.asm'}, {'kind': 'abs32', 'offset': 50, 'symbol': 'lot7p_music1_slot2_', 'define': 'CODE_2DB54', 'target_source': 'src/game/audio_library_2da30.asm'}, {'kind': 'abs32', 'offset': 57, 'symbol': 'lot7p_music1_slot3_', 'define': 'CODE_2DB68', 'target_source': 'src/game/audio_library_2da30.asm'}, {'kind': 'abs32', 'offset': 64, 'symbol': 'lot7p_music1_slot4_', 'define': 'CODE_2DB7C', 'target_source': 'src/game/audio_library_2da30.asm'}, {'kind': 'abs32', 'offset': 71, 'symbol': 'lot7p_music1_slot5_', 'define': 'CODE_2DB88', 'target_source': 'src/game/audio_library_2da30.asm'}, {'kind': 'abs32', 'offset': 78, 'symbol': 'lot7p_music1_slot6_', 'define': 'CODE_2DB94', 'target_source': 'src/game/audio_library_2da30.asm'}, {'kind': 'rel32', 'offset': 100, 'symbol': 'lot7p_probe_optional_music_', 'define': 'FUNCTION_27374', 'target_source': 'src/game/audio_backend_26954.asm'}, {'kind': 'rel32', 'offset': 109, 'symbol': 'lot7p_initialize_optional_music_', 'define': 'FUNCTION_274DC', 'target_source': 'src/game/audio_backend_26954.asm'}, {'kind': 'abs32', 'offset': 116, 'symbol': 'lot7p_music_optional_slot9_', 'define': 'CODE_272C8', 'target_source': 'src/game/audio_backend_26954.asm'}, {'kind': 'abs32', 'offset': 123, 'symbol': 'lot7p_music_optional_slot10_', 'define': 'CODE_27224', 'target_source': 'src/game/audio_backend_26954.asm'}, {'kind': 'rel32', 'offset': 130, 'symbol': 'lot7p_install_music_configuration_', 'define': 'FUNCTION_2BB58', 'target_source': 'src/game/audio_backend_dispatch_2b608.asm'}, {'kind': 'abs32', 'offset': 150, 'symbol': '_lot7p_music_error', 'define': 'MUSIC_ERROR', 'target_source': 'src/game/start_music_fade.asm'}])
MUSIC_CONFIG1_TEMPLATE=bytes.fromhex('5189c189d8e80000000031db85c07412bb01000000b8ffffffff891d0000000059c3c70200000000c7420400000000c7420800000000c7420c00000000c7421000000000c7421400000000c7421800000000895a1c895a20895a24895a2883f904751ce80000000085c07413e800000000c7422400000000c742280000000089d0e80000000085c07410ba01000000bbffffffff89150000000089d859c38bc0')

def music_config1_record_shape():
    """Pin the optional installer module, two publics and unplaced companion."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e9000000000d433a5c6d757369636366672e68')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('69a3000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('1c6c6f7437705f70726f62655f6d757369635f6261636b656e645f315f00125f6c6f7437705f6d757369635f6572726f7200136c6f7437705f6d75736963315f736c6f74305f00136c6f7437705f6d75736963315f736c6f74315f00136c6f7437705f6d75736963315f736c6f74325f00136c6f7437705f6d75736963315f736c6f74335f00136c6f7437705f6d75736963315f736c6f74345f00136c6f7437705f6d75736963315f736c6f74355f00136c6f7437705f6d75736963315f736c6f74365f00')),
        (0xa1,bytes.fromhex('01000000005189c189d8e80000000031db85c07412bb01000000b8ffffffff891d0000000059c3c70200000000c7420400000000c7420800000000c7420c00000000c7421000000000c7421400000000c7421800000000')),
        (0x9d,bytes.fromhex('a406160201e41c160202e424160203e42b160204e432160205e439160206e440160207e447160208e44e160209')),
        (0x8c,bytes.fromhex('1b6c6f7437705f70726f62655f6f7074696f6e616c5f6d757369635f00206c6f7437705f696e697469616c697a655f6f7074696f6e616c5f6d757369635f001b6c6f7437705f6d757369635f6f7074696f6e616c5f736c6f74395f001c6c6f7437705f6d757369635f6f7074696f6e616c5f736c6f7431305f00226c6f7437705f696e7374616c6c5f6d757369635f636f6e66696775726174696f6e5f00')),
        (0xa1,bytes.fromhex('0152000000895a1c895a20895a24895a2883f904751ce80000000085c07413e800000000c7422400000000c742280000000089d0e80000000085c07410ba01000000bbffffffff89150000000089d859c38bc031c0c3')),
        (0x9d,bytes.fromhex('a41216020aa41b16020be42216020ce42916020da43016020ee444160202')),
        (0x91,bytes.fromhex('0201226c6f7437705f636f6e6669677572655f6d757369635f63616c6c6261636b735f315f0000000000186c6f7437705f6d757369635f636f6e666967315f656e645fa000000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

MUSIC_CONFIG2_PUBLIC='lot7p_configure_music_callbacks_2_'
MUSIC_CONFIG2_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'rel32', 'offset': 5, 'symbol': 'lot7p_probe_music_backend_2_', 'define': 'FUNCTION_2D8E4', 'target_source': 'src/game/audio_backend_query_2d180.asm'}, {'kind': 'abs32', 'offset': 27, 'symbol': '_lot7p_music_error', 'define': 'MUSIC_ERROR', 'target_source': 'src/game/start_music_fade.asm'}, {'kind': 'abs32', 'offset': 36, 'symbol': 'lot7p_music2_slot0_', 'define': 'CODE_2D76C', 'target_source': 'src/game/audio_backend_query_2d180.asm'}, {'kind': 'abs32', 'offset': 43, 'symbol': 'lot7p_music2_slot1_', 'define': 'CODE_2D710', 'target_source': 'src/game/audio_backend_query_2d180.asm'}, {'kind': 'abs32', 'offset': 50, 'symbol': 'lot7p_music2_slot3_', 'define': 'CODE_2D77C', 'target_source': 'src/game/audio_backend_query_2d180.asm'}, {'kind': 'abs32', 'offset': 57, 'symbol': 'lot7p_music2_slot4_', 'define': 'CODE_2D6D4', 'target_source': 'src/game/audio_backend_query_2d180.asm'}, {'kind': 'abs32', 'offset': 64, 'symbol': 'lot7p_music2_slot6_', 'define': 'CODE_2D784', 'target_source': 'src/game/audio_backend_query_2d180.asm'}, {'kind': 'abs32', 'offset': 71, 'symbol': 'lot7p_music2_slot9_', 'define': 'CODE_2D7A4', 'target_source': 'src/game/audio_backend_query_2d180.asm'}, {'kind': 'abs32', 'offset': 78, 'symbol': 'lot7p_music2_slot10_', 'define': 'CODE_2D7CC', 'target_source': 'src/game/audio_backend_query_2d180.asm'}, {'kind': 'rel32', 'offset': 97, 'symbol': 'lot7p_install_music_configuration_', 'define': 'FUNCTION_2BB58', 'target_source': 'src/game/audio_backend_dispatch_2b608.asm'}, {'kind': 'abs32', 'offset': 117, 'symbol': '_lot7p_music_error', 'define': 'MUSIC_ERROR', 'target_source': 'src/game/start_music_fade.asm'}])
MUSIC_CONFIG2_TEMPLATE=bytes.fromhex('535289c2e80000000031db85c07413bb01000000b8ffffffff891d000000005a5bc3c70200000000c7420400000000c7420c00000000c7421000000000c7421800000000c7422400000000c7422800000000895a08895a14895a1c89d0895a20e80000000085c07410ba01000000bbffffffff89150000000089d85a5bc38bc0')

def music_config2_record_shape():
    """Pin both LEDATA chunks, both publics, all eleven fixups and companion."""
    return [
        (0x80,bytes.fromhex('09433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80aa4f53323230')),
        (0x88,bytes.fromhex('809b33664f70')),
        (0x88,bytes.fromhex('80fe44010043')),
        (0x88,bytes.fromhex('80e9000000000d433a5c6d757369636366672e68')),
        (0x88,bytes.fromhex('80e90000000009433a5c4c4541462e43')),
        (0x88,bytes.fromhex('80e9')),
        (0x96,bytes.fromhex('0004434f444504444154410342535304464c4154064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('6983000000070201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a9000000000a0301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000b0401')),
        (0x9a,bytes.fromhex('06ff02ff03ff04ff05')),
        (0x9a,bytes.fromhex('05')),
        (0x8c,bytes.fromhex('1c6c6f7437705f70726f62655f6d757369635f6261636b656e645f325f00125f6c6f7437705f6d757369635f6572726f7200136c6f7437705f6d75736963325f736c6f74305f00136c6f7437705f6d75736963325f736c6f74315f00136c6f7437705f6d75736963325f736c6f74335f00136c6f7437705f6d75736963325f736c6f74345f00136c6f7437705f6d75736963325f736c6f74365f00136c6f7437705f6d75736963325f736c6f74395f00146c6f7437705f6d75736963325f736c6f7431305f00')),
        (0xa1,bytes.fromhex('0100000000535289c2e80000000031db85c07413bb01000000b8ffffffff891d000000005a5bc3c70200000000c7420400000000c7420c00000000c7421000000000c7421800000000c7422400000000c7422800000000')),
        (0x9d,bytes.fromhex('a405160201e41b160202e424160203e42b160204e432160205e439160206e440160207e447160208e44e160209')),
        (0x8c,bytes.fromhex('226c6f7437705f696e7374616c6c5f6d757369635f636f6e66696775726174696f6e5f00')),
        (0xa1,bytes.fromhex('0152000000895a08895a14895a1c89d0895a20e80000000085c07410ba01000000bbffffffff89150000000089d85a5bc38bc031c0c3')),
        (0x9d,bytes.fromhex('a40f16020ae423160202')),
        (0x91,bytes.fromhex('0201226c6f7437705f636f6e6669677572655f6d757369635f63616c6c6261636b735f325f0000000000186c6f7437705f6d757369635f636f6e666967325f656e645f8000000000')),
        (0x88,bytes.fromhex('809f6d61746833383772')),
        (0x88,bytes.fromhex('809f656d75333837')),
        (0x8a,bytes.fromhex('00')),
    ]

DISPATCH_ERROR_PUBLIC='lot7p_music_dispatch_error_message_'
DISPATCH_ERROR_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 49, 'symbol': '_lot7p_music_error', 'define': 'MUSIC_ERROR', 'target_source': 'src/game/start_music_fade.asm'}, {'kind': 'abs32', 'offset': 70, 'symbol': '_lot7p_dispatch_error_ok', 'define': 'MUSIC_OK_MESSAGE', 'target_source': 'src/game/shared_data.asm'}, {'kind': 'abs32', 'offset': 76, 'symbol': '_lot7p_dispatch_error_driver', 'define': 'MUSIC_DRIVER_ERROR_MESSAGE', 'target_source': 'src/game/shared_data.asm'}, {'kind': 'abs32', 'offset': 82, 'symbol': '_lot7p_dispatch_error_device', 'define': 'INVALID_MUSIC_DEVICE_MESSAGE', 'target_source': 'src/game/shared_data.asm'}, {'kind': 'abs32', 'offset': 88, 'symbol': '_lot7p_dispatch_error_file', 'define': 'INVALID_MUSIC_FILE_MESSAGE', 'target_source': 'src/game/shared_data.asm'}, {'kind': 'abs32', 'offset': 94, 'symbol': '_lot7p_dispatch_error_4', 'define': 'MUSIC_ERROR_MESSAGE_4', 'target_source': 'src/game/shared_data.asm'}, {'kind': 'abs32', 'offset': 100, 'symbol': '_lot7p_dispatch_error_5', 'define': 'MUSIC_ERROR_MESSAGE_5', 'target_source': 'src/game/shared_data.asm'}, {'kind': 'abs32', 'offset': 106, 'symbol': '_lot7p_dispatch_error_unknown', 'define': 'UNKNOWN_MUSIC_ERROR_MESSAGE', 'target_source': 'src/game/shared_data.asm'}])
DISPATCH_ERROR_OBJECT_CODE=bytes.fromhex('3000000030000000450000004b00000051000000570000005d0000006300000083c00283f80777412eff248500000000a10000000083c00283f807772c2eff248500000000b800000000c3b800000000c3b800000000c3b800000000c3b800000000c3b800000000c3b800000000c39031c0c3')
DISPATCH_ERROR_TEMPLATE=bytes.fromhex('000000000000000000000000000000000000000000000000000000000000000083c00283f80777412eff248500000000a10000000083c00283f807772c2eff248500000000b800000000c3b800000000c3b800000000c3b800000000c3b800000000c3b800000000c3b800000000c390')

def dispatch_error_record_shape():
    """Pin both CODE chunks, both publics and all eighteen relocation roles."""
    shape=fade_record_shape(DISPATCH_ERROR_PUBLIC,DISPATCH_ERROR_BINDINGS[0].symbol)
    shape[8]=(0x99,bytes.fromhex('6973000000070201'))
    shape[20]=(0x8c,b''.join(bytes([len(b.symbol)])+b.symbol.encode('ascii')+b'\0' for b in DISPATCH_ERROR_BINDINGS))
    shape[21]=(0xa1,b'\1'+bytes(4)+DISPATCH_ERROR_OBJECT_CODE[:110])
    shape[22]=(0x9d,bytes.fromhex('e400140201e404140201e408140201e40c140201e410140201e414140201e418140201e41c140201e42c140201e431160201e441140201e446160202e44c160203e452160204e458160205e45e160206e464160207e46a160208'))
    public=DISPATCH_ERROR_PUBLIC.encode('ascii');end=b'lot7p_dispatch_error_end_'
    shape[23]=(0x91,b'\2\1'+bytes([len(public)])+public+(32).to_bytes(4,'little')+b'\0'+bytes([len(end)])+end+(112).to_bytes(4,'little')+b'\0')
    shape.insert(23,(0xa1,b'\1'+(110).to_bytes(4,'little')+DISPATCH_ERROR_OBJECT_CODE[110:]))
    return shape


SELECT_MUSIC_PUBLIC='lot7p_select_music_device_'
SELECT_MUSIC_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 36, 'symbol': '_lot7p_music_device', 'define': 'MUSIC_DEVICE', 'target_source': 'src/game/set_music_control.asm'}, {'kind': 'abs32', 'offset': 54, 'symbol': '_lot7p_music_configuration', 'define': 'MUSIC_CONFIGURATION', 'target_source': 'src/game/start_music_fade.asm'}, {'kind': 'rel32', 'offset': 59, 'symbol': 'lot7p_configure_music_callbacks_0_', 'define': 'FUNCTION_247BC', 'target_source': 'src/game/configure_music_callbacks_0.asm'}, {'kind': 'abs32', 'offset': 66, 'symbol': '_lot7p_music_configuration', 'define': 'MUSIC_CONFIGURATION', 'target_source': 'src/game/start_music_fade.asm'}, {'kind': 'rel32', 'offset': 71, 'symbol': 'lot7p_configure_music_callbacks_1_', 'define': 'FUNCTION_24870', 'target_source': 'src/game/configure_music_callbacks_1.asm'}, {'kind': 'abs32', 'offset': 78, 'symbol': '_lot7p_music_configuration', 'define': 'MUSIC_CONFIGURATION', 'target_source': 'src/game/start_music_fade.asm'}, {'kind': 'rel32', 'offset': 83, 'symbol': 'lot7p_configure_music_callbacks_2_', 'define': 'FUNCTION_24910', 'target_source': 'src/game/configure_music_callbacks_2.asm'}, {'kind': 'abs32', 'offset': 101, 'symbol': '_lot7p_music_error', 'define': 'MUSIC_ERROR', 'target_source': 'src/game/start_music_fade.asm'}])
SELECT_MUSIC_OBJECT_CODE=bytes.fromhex('35000000350000003500000041000000410000004d00000059000000590000005389d3a30000000083f807772c2eff248500000000ba00000000e8000000005bc3ba00000000e8000000005bc3b800000000e8000000005bc3ba02000000b8ffffffff8915000000005bc39031c0c3')
SELECT_MUSIC_TEMPLATE=bytes.fromhex('00000000000000000000000000000000000000000000000000000000000000005389d3a30000000083f807772c2eff248500000000ba00000000e8000000005bc3ba00000000e8000000005bc3b800000000e8000000005bc3ba02000000b8ffffffff8915000000005bc390')

def select_music_record_shape():
    """Close 111 compiler bytes, both publics and seventeen fixup roles."""
    shape=fade_record_shape(SELECT_MUSIC_PUBLIC,SELECT_MUSIC_BINDINGS[0].symbol)
    shape[8]=(0x99,bytes.fromhex('696f000000070201'))
    externals=[SELECT_MUSIC_BINDINGS[i].symbol for i in (0,1,2,4,6,7)]
    shape[20]=(0x8c,b''.join(bytes([len(s)])+s.encode('ascii')+b'\0' for s in externals))
    shape[21]=(0xa1,b'\1'+bytes(4)+SELECT_MUSIC_OBJECT_CODE)
    shape[22]=(0x9d,bytes.fromhex('e400140201e404140201e408140201e40c140201e410140201e414140201e418140201e41c140201e424160201e431140201e436160202a43b160203e442160202a447160204e44e160202a453160205e465160206'))
    public=SELECT_MUSIC_PUBLIC.encode('ascii');end=b'lot7p_select_music_end_'
    shape[23]=(0x91,b'\2\1'+bytes([len(public)])+public+(32).to_bytes(4,'little')+b'\0'+bytes([len(end)])+end+(108).to_bytes(4,'little')+b'\0')
    shape.insert(4,(0x88,bytes.fromhex('80e9000000000d433a5c6d757369636366672e68')))
    return shape


MUSIC_OPERATION04_PUBLIC='lot7p_music_operation_04_'
MUSIC_OPERATION04_BINDINGS=tuple(Mixed32Binding(**b) for b in [{'kind': 'abs32', 'offset': 36, 'symbol': '_lot7p_music_device', 'define': 'MUSIC_DEVICE', 'target_source': 'src/game/set_music_control.asm'}, {'kind': 'rel32', 'offset': 54, 'symbol': 'lot7p_backend_stop_loop_state_', 'define': 'FUNCTION_2BB60', 'target_source': 'src/game/audio_backend_dispatch_2b608.asm'}, {'kind': 'rel32', 'offset': 61, 'symbol': 'lot7p_backend_music_operation_04_', 'define': 'FUNCTION_2BBB8', 'target_source': 'src/game/audio_backend_dispatch_2b608.asm'}, {'kind': 'abs32', 'offset': 81, 'symbol': '_lot7p_music_error', 'define': 'MUSIC_ERROR', 'target_source': 'src/game/start_music_fade.asm'}, {'kind': 'abs32', 'offset': 99, 'symbol': '_lot7p_music_error', 'define': 'MUSIC_ERROR', 'target_source': 'src/game/start_music_fade.asm'}])
MUSIC_OPERATION04_OBJECT_CODE=bytes.fromhex('35000000350000003500000035000000350000003500000057000000570000005389c3a10000000083f807772a2eff248500000000e80000000089d8e80000000085c07422bb03000000b8feffffff891d000000005bc3ba02000000b8feffffff8915000000005bc38d400031c0c3')
MUSIC_OPERATION04_TEMPLATE=bytes.fromhex('00000000000000000000000000000000000000000000000000000000000000005389c3a10000000083f807772a2eff248500000000e80000000089d8e80000000085c07422bb03000000b8feffffff891d000000005bc3ba02000000b8feffffff8915000000005bc38d4000')

def music_operation04_record_shape():
    """Pin all 111 compiler bytes, both publics and all fourteen fixup roles."""
    shape=fade_record_shape(MUSIC_OPERATION04_PUBLIC,MUSIC_OPERATION04_BINDINGS[0].symbol)
    shape[8]=(0x99,bytes.fromhex('696f000000070201'))
    externals=(MUSIC_OPERATION04_BINDINGS[0].symbol,MUSIC_OPERATION04_BINDINGS[1].symbol,
               MUSIC_OPERATION04_BINDINGS[2].symbol,MUSIC_OPERATION04_BINDINGS[3].symbol)
    shape[20]=(0x8c,b''.join(bytes([len(s)])+s.encode('ascii')+b'\0' for s in externals))
    shape[21]=(0xa1,b'\1'+bytes(4)+MUSIC_OPERATION04_OBJECT_CODE)
    shape[22]=(0x9d,bytes.fromhex('e400140201e404140201e408140201e40c140201e410140201e414140201e418140201e41c140201e424160201e431140201a436160202a43d160203e451160204e463160204'))
    public=MUSIC_OPERATION04_PUBLIC.encode('ascii');end=b'lot7p_music_dispatch_end_'
    shape[23]=(0x91,b'\2\1'+bytes([len(public)])+public+(32).to_bytes(4,'little')+b'\0'+bytes([len(end)])+end+(108).to_bytes(4,'little')+b'\0')
    return shape


DMA_ERROR_PUBLIC='lot7p_dma_error_message_'
DMA_ERROR_BINDINGS=tuple(Mixed32Binding('abs32',site,symbol,define,source) for site,symbol,define,source in (
    (31,'_lot7p_dma_error','DMA_ERROR','src/game/runtime_file_and_opl_data.asm'),
    (50,'_lot7p_dma_ok_message','DMA_OK_MESSAGE','src/game/shared_data.asm'),
    (56,'_lot7p_dma_invalid_channel_message','DMA_INVALID_CHANNEL_MESSAGE','src/game/shared_data.asm'),
    (62,'_lot7p_dma_reserved_channel_message','DMA_RESERVED_CHANNEL_MESSAGE','src/game/shared_data.asm'),
    (68,'_lot7p_dma_unknown_error_message','DMA_UNKNOWN_ERROR_MESSAGE','src/game/shared_data.asm'),
))
DMA_ERROR_OBJECT_CODE=bytes.fromhex('1e00000031000000370000003d0000004083f803772d2eff248500000000a1000000004083f803771a2eff248500000000b800000000c3b800000000c3b800000000c3b800000000c38d400031c0c3')
_dma_error_template=bytearray(DMA_ERROR_OBJECT_CODE[:76])
for _site,_delta in DmaErrorFragment.internal_targets:_dma_error_template[_site:_site+4]=bytes(4)
DMA_ERROR_TEMPLATE=bytes(_dma_error_template)
del _dma_error_template,_site,_delta

def music_error_record_shape():
    shape=fade_record_shape(MUSIC_ERROR_PUBLIC,MUSIC_ERROR_BINDINGS[0].symbol)
    shape[8]=(0x99,bytes.fromhex('6921010000070201'))
    code=bytearray(MUSIC_ERROR_TEMPLATE)
    for site,delta in MusicErrorFragment.internal_targets:code[site:site+4]=delta.to_bytes(4,'little')
    code+=bytes.fromhex('8d40005589e531c089ec5dc3')
    records=shape[:20]
    groups=((0,156,0,7),(156,54,7,13),(210,54,13,19),(264,25,19,20))
    for start,size,first,last in groups:
        records.append((0x8c,b''.join(bytes([len(b.symbol)])+b.symbol.encode('ascii')+b'\0' for b in MUSIC_ERROR_BINDINGS[first:last])))
        records.append((0xa1,b'\1'+start.to_bytes(4,'little')+code[start:start+size]))
        fixes=b''.join(bytes([0xe4,site-start,0x14,2,1]) for site,_ in MusicErrorFragment.internal_targets if start<=site<start+size)
        fixes+=b''.join(bytes([0xe4,b.offset-start,0x16,2,i+1]) for i,b in enumerate(MUSIC_ERROR_BINDINGS) if start<=b.offset<start+size)
        records.append((0x9d,fixes))
    name=MUSIC_ERROR_PUBLIC.encode('ascii');end=b'lot7p_music_error_end_'
    records.append((0x91,b'\2\1'+bytes([len(name)])+name+(76).to_bytes(4,'little')+b'\0'+bytes([len(end)])+end+(280).to_bytes(4,'little')+b'\0'))
    return records+shape[24:]


def dma_error_record_shape():
    shape=fade_record_shape(DMA_ERROR_PUBLIC,DMA_ERROR_BINDINGS[0].symbol)
    shape[8]=(0x99,bytes.fromhex('694f000000070201'))
    shape[20]=(0x8c,b''.join(bytes([len(b.symbol)])+b.symbol.encode('ascii')+b'\0' for b in DMA_ERROR_BINDINGS))
    shape[21]=(0xa1,b'\1'+bytes(4)+DMA_ERROR_OBJECT_CODE)
    shape[22]=(0x9d,bytes.fromhex('e400140201e404140201e408140201e40c140201e41a140201e41f160201e42d140201e432160202e438160203e43e160204e444160205'))
    name=b'lot7p_dma_error_end_'
    raw=DMA_ERROR_PUBLIC.encode('ascii')
    shape[23]=(0x91,b'\2\1'+bytes([len(raw)])+raw+(16).to_bytes(4,'little')+b'\0'+bytes([len(name)])+name+(76).to_bytes(4,'little')+b'\0')
    return shape

DMA_VALIDATE_PUBLIC='lot7p_dma_validate_channel_'
DMA_VALIDATE_TEMPLATE=bytes.fromhex('535231d231db85c07c0583f8077e07bb01000000eb11c1e00583b80000000000750abb02000000baffffffff891d0000000089d05a5bc390')
DMA_VALIDATE_BINDINGS=(
    Mixed32Binding(**{'kind': 'abs32', 'offset': 27, 'symbol': '_lot7p_dma_channels', 'define': 'DMA_CHANNELS', 'target_source': 'src/game/dma_channel_descriptors.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 46, 'symbol': '_lot7p_dma_error', 'define': 'DMA_ERROR', 'target_source': 'src/game/runtime_file_and_opl_data.asm'}),
)

def dma_validate_record_shape():
    shape=fade_record_shape(DMA_VALIDATE_PUBLIC,DMA_VALIDATE_BINDINGS[0].symbol)
    shape[8]=(0x99,bytes.fromhex('693b000000070201'))
    shape[20]=(0x8c,b''.join(bytes([len(b.symbol)])+b.symbol.encode('ascii')+b'\0' for b in DMA_VALIDATE_BINDINGS))
    shape[21]=(0xa1,b'\1'+bytes(4)+DMA_VALIDATE_TEMPLATE+bytes.fromhex('31c0c3'))
    shape[22]=(0x9d,bytes.fromhex('e41b160201e42e160202'))
    name=b'lot7p_dma_validate_end_'
    shape[23]=(0x91,shape[23][1]+bytes([len(name)])+name+(56).to_bytes(4,'little')+b'\0')
    return shape

VOICE_STARTUP_PUBLIC='lot7p_voice_support_35cbc_'
VOICE_STARTUP_TEMPLATE=bytes.fromhex('5589e5c605000000000131c0a000000000e80000000084c0740925ff00000089ec5dc331c0a000000000e80000000084c0740925ff00000089ec5dc3b800000000e80000000085c07409b80800000089ec5dc3a30000000089ec5dc3')
VOICE_STARTUP_BINDINGS=(
    Mixed32Binding(**{'kind': 'abs32', 'offset': 5, 'symbol': '_lot7p_voice_startup_active', 'define': 'STATE_36EC', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 13, 'symbol': '_lot7p_voice_selector_first', 'define': 'STATE_F5DA9', 'target_source': 'src/game/music_operation_316d0.asm'}),
    Mixed32Binding(**{'kind': 'rel32', 'offset': 18, 'symbol': 'lot7p_voice_configure_first_', 'define': 'FUNCTION_35C70', 'target_source': 'src/game/voice_support_35c70.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 38, 'symbol': '_lot7p_voice_selector_second', 'define': 'STATE_F5DAA', 'target_source': 'src/game/music_operation_316d0.asm'}),
    Mixed32Binding(**{'kind': 'rel32', 'offset': 43, 'symbol': 'lot7p_voice_configure_second_', 'define': 'FUNCTION_35C94', 'target_source': 'src/game/voice_support_35c94.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 61, 'symbol': 'lot7p_voice_startup_callback_', 'define': 'CODE_35EE4', 'target_source': 'src/game/voice_support_35ee4.asm'}),
    Mixed32Binding(**{'kind': 'rel32', 'offset': 66, 'symbol': 'lot7p_voice_support_355dc_', 'define': 'FUNCTION_355DC', 'target_source': 'src/game/voice_support_355dc.asm'}),
    Mixed32Binding(**{'kind': 'abs32', 'offset': 84, 'symbol': '_lot7p_voice_startup_state', 'define': 'STATE_336C', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm'}),
)

def voice_startup_record_shape():
    shape=fade_record_shape(VOICE_STARTUP_PUBLIC,VOICE_STARTUP_BINDINGS[0].symbol)
    shape[8]=(0x99,bytes.fromhex('6969000000070201'))
    symbols=[b.symbol for b in VOICE_STARTUP_BINDINGS]
    shape[20]=(0x8c,b''.join(bytes([len(x)])+x.encode('ascii')+b'\0' for x in symbols[:7]))
    def fixes(group,base):return (0x9d,b''.join(bytes([0xe4 if b.kind=='abs32' else 0xa4,b.offset-base,0x16,2,symbols.index(b.symbol)+1]) for b in group))
    shape[21]=(0xa1,b'\1'+bytes(4)+VOICE_STARTUP_TEMPLATE[:70]);shape[22]=fixes(VOICE_STARTUP_BINDINGS[:7],0)
    shape[23:23]=[(0x8c,bytes([len(symbols[7])])+symbols[7].encode('ascii')+b'\0'),(0xa1,b'\1'+(70).to_bytes(4,'little')+VOICE_STARTUP_TEMPLATE[70:]+bytes.fromhex('8d442000')+VOICE_PAIR_END_CODE),fixes(VOICE_STARTUP_BINDINGS[7:],70)]
    name=b'lot7p_voice_startup_end_'
    shape[26]=(0x91,shape[26][1]+bytes([len(name)])+name+(96).to_bytes(4,'little')+b'\0')
    return shape

VOICE_INSTALLER_TEMPLATES={
    '355dc':bytes.fromhex('5589e5535289c389c2b800000000e80000000085c07417b80000000089dae80000000085c07407b808000000eb0231c08d65f85a5b5dc390'),
    '35614':bytes.fromhex('5589e5535289c389c2b800000000e80000000085c07417b80000000089dae80000000085c07407b808000000eb0231c08d65f85a5b5dc390'),
    '3564c':bytes.fromhex('5589e5535289c389c2b800000000e80000000085c07417b80000000089dae80000000085c07407b808000000eb0231c08d65f85a5b5dc390'),
    '35684':bytes.fromhex('5589e583f8017517b800000000e80000000085c0742ab80800000089ec5dc383f8027517b800000000e80000000085c0740eb80800000089ec5dc3b80d00000089ec5dc3'),
}
VOICE_INSTALLER_BINDINGS={
    '355dc':(Mixed32Binding(**{'kind': 'abs32', 'offset': 10, 'symbol': '_lot7p_voice_callback_words', 'define': 'VOICE_CALLBACK_SLOT_0', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm', 'symbol_addend': 4}),Mixed32Binding(**{'kind': 'rel32', 'offset': 15, 'symbol': 'lot7p_set_voice_callback_', 'define': 'SET_VOICE_CALLBACK', 'target_source': 'src/game/set_voice_callback.asm', 'symbol_addend': 0}),Mixed32Binding(**{'kind': 'abs32', 'offset': 24, 'symbol': '_lot7p_voice_callback_words', 'define': 'VOICE_CALLBACK_SLOT_1', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm', 'symbol_addend': 8}),Mixed32Binding(**{'kind': 'rel32', 'offset': 31, 'symbol': 'lot7p_set_voice_callback_', 'define': 'SET_VOICE_CALLBACK', 'target_source': 'src/game/set_voice_callback.asm', 'symbol_addend': 0})),
    '35614':(Mixed32Binding(**{'kind': 'abs32', 'offset': 10, 'symbol': '_lot7p_voice_callback_words', 'define': 'VOICE_CALLBACK_SLOT_2', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm', 'symbol_addend': 12}),Mixed32Binding(**{'kind': 'rel32', 'offset': 15, 'symbol': 'lot7p_set_voice_callback_', 'define': 'SET_VOICE_CALLBACK', 'target_source': 'src/game/set_voice_callback.asm', 'symbol_addend': 0}),Mixed32Binding(**{'kind': 'abs32', 'offset': 24, 'symbol': '_lot7p_voice_callback_words', 'define': 'VOICE_CALLBACK_SLOT_3', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm', 'symbol_addend': 16}),Mixed32Binding(**{'kind': 'rel32', 'offset': 31, 'symbol': 'lot7p_set_voice_callback_', 'define': 'SET_VOICE_CALLBACK', 'target_source': 'src/game/set_voice_callback.asm', 'symbol_addend': 0})),
    '3564c':(Mixed32Binding(**{'kind': 'abs32', 'offset': 10, 'symbol': '_lot7p_voice_callback_words', 'define': 'STATE_3310', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm', 'symbol_addend': 20}),Mixed32Binding(**{'kind': 'rel32', 'offset': 15, 'symbol': 'lot7p_set_voice_callback_', 'define': 'SET_VOICE_CALLBACK', 'target_source': 'src/game/set_voice_callback.asm', 'symbol_addend': 0}),Mixed32Binding(**{'kind': 'abs32', 'offset': 24, 'symbol': '_lot7p_voice_callback_words', 'define': 'STATE_3314', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm', 'symbol_addend': 24}),Mixed32Binding(**{'kind': 'rel32', 'offset': 31, 'symbol': 'lot7p_set_voice_callback_', 'define': 'SET_VOICE_CALLBACK', 'target_source': 'src/game/set_voice_callback.asm', 'symbol_addend': 0})),
    '35684':(Mixed32Binding(**{'kind': 'abs32', 'offset': 9, 'symbol': '_lot7p_voice_callback_words', 'define': 'STATE_3318', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm', 'symbol_addend': 28}),Mixed32Binding(**{'kind': 'rel32', 'offset': 14, 'symbol': 'lot7p_set_voice_callback_alternate_', 'define': 'SET_VOICE_CALLBACK_ALTERNATE', 'target_source': 'src/game/set_voice_callback_alternate.asm', 'symbol_addend': 0}),Mixed32Binding(**{'kind': 'abs32', 'offset': 37, 'symbol': '_lot7p_voice_callback_words', 'define': 'STATE_331C', 'target_source': 'src/game/runtime_voice_music_fpu_data.asm', 'symbol_addend': 32}),Mixed32Binding(**{'kind': 'rel32', 'offset': 42, 'symbol': 'lot7p_set_voice_callback_alternate_', 'define': 'SET_VOICE_CALLBACK_ALTERNATE', 'target_source': 'src/game/set_voice_callback_alternate.asm', 'symbol_addend': 0})),
}

def voice_installer_record_shape(role):
    bindings=VOICE_INSTALLER_BINDINGS[role];code=VOICE_INSTALLER_TEMPLATES[role]
    shape=fade_record_shape('lot7p_voice_support_'+role+'_',bindings[0].symbol)
    shape[8]=(0x99,b'i'+(len(code)+9).to_bytes(4,'little')+bytes.fromhex('070201'))
    symbols=list(dict.fromkeys(b.symbol for b in bindings))
    shape[20]=(0x8c,b''.join(bytes([len(x)])+x.encode('ascii')+b'\0' for x in symbols))
    raw=bytearray(code)
    for b in bindings:raw[b.offset:b.offset+4]=b.symbol_addend.to_bytes(4,'little')
    shape[21]=(0xa1,b'\1'+bytes(4)+raw+VOICE_PAIR_END_CODE)
    shape[22]=(0x9d,b''.join(bytes([0xe4 if b.kind=='abs32' else 0xa4,b.offset,0x16,2,symbols.index(b.symbol)+1]) for b in bindings))
    name=('lot7p_voice_selector_end_' if role=='35684' else 'lot7p_voice_pair_installer_end_').encode('ascii')
    shape[23]=(0x91,shape[23][1]+bytes([len(name)])+name+len(code).to_bytes(4,'little')+b'\0')
    return shape

VOICE_CALLBACK_WRAPPER_TEMPLATE=bytes.fromhex('5589e55289c2b800000000e80000000085c07405b8080000008d65fc5a5dc390')
VOICE_CALLBACK_WRAPPER_BINDINGS={
    '356c8':(Mixed32Binding('abs32',7,'_lot7p_voice_callback_words','STATE_3324','src/game/runtime_voice_music_fpu_data.asm',40),Mixed32Binding('rel32',12,'lot7p_set_voice_callback_alternate_','SET_VOICE_CALLBACK_ALTERNATE','src/game/set_voice_callback_alternate.asm',0)),
    '356e8':(Mixed32Binding('abs32',7,'_lot7p_voice_callback_words','STATE_3320','src/game/runtime_voice_music_fpu_data.asm',36),Mixed32Binding('rel32',12,'lot7p_set_voice_callback_alternate_','SET_VOICE_CALLBACK_ALTERNATE','src/game/set_voice_callback_alternate.asm',0)),
    '35708':(Mixed32Binding('abs32',7,'_lot7p_voice_callback_words','STATE_32FC','src/game/runtime_voice_music_fpu_data.asm',0),Mixed32Binding('rel32',12,'lot7p_set_voice_callback_alternate_','SET_VOICE_CALLBACK_ALTERNATE','src/game/set_voice_callback_alternate.asm',0)),
}

def voice_callback_wrapper_record_shape(role):
    bindings=VOICE_CALLBACK_WRAPPER_BINDINGS[role]
    public='lot7p_voice_support_'+role+'_'
    shape=fade_record_shape(public,bindings[0].symbol)
    shape[8]=(0x99,bytes.fromhex('6929000000070201'))
    symbols=[b.symbol for b in bindings]
    shape[20]=(0x8c,b''.join(bytes([len(x)])+x.encode('ascii')+b'\0' for x in symbols))
    raw=bytearray(VOICE_CALLBACK_WRAPPER_TEMPLATE);raw[7:11]=bindings[0].symbol_addend.to_bytes(4,'little')
    shape[21]=(0xa1,b'\1'+bytes(4)+raw+VOICE_PAIR_END_CODE)
    shape[22]=(0x9d,bytes.fromhex('e407160201a40c160202'))
    name=b'lot7p_voice_callback_wrapper_end_'
    shape[23]=(0x91,shape[23][1]+bytes([len(name)])+name+(32).to_bytes(4,'little')+b'\0')
    return shape

VOICE_INIT_PUBLIC='lot7p_initialize_voice_callbacks_'
VOICE_INIT_TEMPLATE=bytes.fromhex('5589e55231d28915000000008915000000008915000000008915000000008915000000008915000000008915000000008915000000008915000000008915000000008915000000008915000000008915000000008d65fc5a5dc38bc0')
VOICE_INIT_BINDINGS=(
    Mixed32Binding('abs32',8,'_lot7p_voice_callback_words','STATE_32FC','src/game/runtime_voice_music_fpu_data.asm',0),
    Mixed32Binding('abs32',14,'_lot7p_voice_callback_words','STATE_3300','src/game/runtime_voice_music_fpu_data.asm',4),
    Mixed32Binding('abs32',20,'_lot7p_voice_callback_words','STATE_3304','src/game/runtime_voice_music_fpu_data.asm',8),
    Mixed32Binding('abs32',26,'_lot7p_voice_callback_words','STATE_3308','src/game/runtime_voice_music_fpu_data.asm',12),
    Mixed32Binding('abs32',32,'_lot7p_voice_callback_words','STATE_330C','src/game/runtime_voice_music_fpu_data.asm',16),
    Mixed32Binding('abs32',38,'_lot7p_voice_callback_words','STATE_3310','src/game/runtime_voice_music_fpu_data.asm',20),
    Mixed32Binding('abs32',44,'_lot7p_voice_callback_words','STATE_3314','src/game/runtime_voice_music_fpu_data.asm',24),
    Mixed32Binding('abs32',50,'_lot7p_voice_callback_words','STATE_3318','src/game/runtime_voice_music_fpu_data.asm',28),
    Mixed32Binding('abs32',56,'_lot7p_voice_callback_words','STATE_331C','src/game/runtime_voice_music_fpu_data.asm',32),
    Mixed32Binding('abs32',62,'_lot7p_voice_callback_words','STATE_3320','src/game/runtime_voice_music_fpu_data.asm',36),
    Mixed32Binding('abs32',68,'_lot7p_voice_callback_words','STATE_3324','src/game/runtime_voice_music_fpu_data.asm',40),
    Mixed32Binding('abs32',74,'_lot7p_voice_io_state','STATE_F5DBC','src/game/music_operation_316d0.asm',0),
    Mixed32Binding('abs32',80,'_lot7p_voice_interrupt_depth','STATE_32F8','src/game/runtime_voice_music_fpu_data.asm',0),
)

def voice_init_record_shape():
    shape=fade_record_shape(VOICE_INIT_PUBLIC,VOICE_INIT_BINDINGS[0].symbol)
    symbols=list(dict.fromkeys(b.symbol for b in VOICE_INIT_BINDINGS))
    shape[8]=(0x99,bytes.fromhex('6965000000070201'))
    shape[20]=(0x8c,b''.join(bytes([len(x)])+x.encode('ascii')+b'\0' for x in symbols))
    raw=bytearray(VOICE_INIT_TEMPLATE)
    for b in VOICE_INIT_BINDINGS:raw[b.offset:b.offset+4]=b.symbol_addend.to_bytes(4,'little')
    shape[21]=(0xa1,b'\1'+bytes(4)+raw+VOICE_PAIR_END_CODE)
    shape[22]=(0x9d,b''.join(bytes([0xe4,b.offset,0x16,2,symbols.index(b.symbol)+1]) for b in VOICE_INIT_BINDINGS))
    name=b'lot7p_voice_init_end_'
    shape[23]=(0x91,shape[23][1]+bytes([len(name)])+name+(92).to_bytes(4,'little')+b'\0')
    return shape

def patch_validator_record_shape():
    shape=fade_record_shape(PATCH_VALIDATOR_PUBLIC,PATCH_VALIDATOR_BINDINGS[0].symbol)
    symbols=list(dict.fromkeys(b.symbol for b in PATCH_VALIDATOR_BINDINGS))
    shape[8]=(0x99,bytes.fromhex('69f1000000070201'))
    shape[20]=(0x8c,b''.join(bytes([len(x)])+x.encode('ascii')+b'\0' for x in symbols))
    def fixes(group,base):
        return (0x9d,b''.join(bytes([0xe4 if b.kind=='abs32' else 0xa4,b.offset-base,0x16,2,symbols.index(b.symbol)+1]) for b in group))
    shape[21]=(0xa1,b'\1'+bytes(4)+PATCH_VALIDATOR_TEMPLATE[:145])
    shape[22]=fixes(PATCH_VALIDATOR_BINDINGS[:9],0)
    shape[23:23]=[(0xa1,b'\1'+(145).to_bytes(4,'little')+PATCH_VALIDATOR_TEMPLATE[145:]+VOICE_PAIR_END_CODE),fixes(PATCH_VALIDATOR_BINDINGS[9:],145)]
    raw=b'lot7p_patch_validator_end_'
    shape[25]=(0x91,shape[25][1]+bytes([len(raw)])+raw+(232).to_bytes(4,'little')+b'\0')
    return shape

PATCH_IO_PUBLICS={'open': 'lot7p_patch_file_open_', 'close': 'lot7p_patch_file_close_'}
PATCH_IO_TEMPLATES={'open': b'U\x89\xe5SR\x83\xec\x04\x8d]\xf41\xd2\xe8\x00\x00\x00\x00f\xa3\x00\x00\x00\x00f\x85\xc0u\x05\x8bE\xf4\xeb\x03\x98\xf7\xd8\x8de\xf8Z[]\xc3', 'close': b'U\x89\xe5\xe8\x00\x00\x00\x00f\xa3\x00\x00\x00\x00f\x85\xc0t\x05\xb8\x10\x00\x00\x00\x89\xec]\xc3'}
PATCH_IO_BINDINGS={
'open':(Mixed32Binding('rel32',14,'lot7p_dos_open_','FUNCTION_3AE47','src/game/dos_close_open_helpers.asm'),Mixed32Binding('abs32',20,'_lot7p_patch_file_error','PATCH_FILE_ERROR','src/game/validate_patch_file.asm'),),
'close':(Mixed32Binding('rel32',4,'lot7p_dos_close_','FUNCTION_3AE38','src/game/dos_close_open_helpers.asm'),Mixed32Binding('abs32',10,'_lot7p_patch_file_error','PATCH_FILE_ERROR','src/game/validate_patch_file.asm'),),
}

def patch_io_record_shape(role):
    bs=PATCH_IO_BINDINGS[role];code=PATCH_IO_TEMPLATES[role]
    shape=fade_record_shape(PATCH_IO_PUBLICS[role],bs[0].symbol)
    shape[8]=(0x99,b"\x69"+len(code).to_bytes(4,"little")+bytes.fromhex("070201"))
    raw=bs[1].symbol.encode("ascii");shape[20]=(0x8c,shape[20][1]+bytes([len(raw)])+raw+b"\0")
    shape[21]=(0xa1,b"\1"+bytes(4)+code)
    shape[22]=(0x9d,bytes([0xa4,bs[0].offset,0x16,2,1,0xe4,bs[1].offset,0x16,2,2]))
    return shape

PATCH_SEEK_PUBLIC='lot7p_patch_file_seek_'
PATCH_SEEK_END_PUBLIC='lot7p_patch_seek_end_'
PATCH_SEEK_BINDING=Rel32Binding(4,'lot7p_seek_handle_','SEEK_HANDLE','src/game/seek_handle.asm')
PATCH_SEEK_TEMPLATE=bytes.fromhex('5589e5e80000000085c07d09b81000000089ec5dc331c089ec5dc390')

HANDLE_LENGTH_PUBLIC='lot7p_handle_length_'
HANDLE_LENGTH_TEMPLATE=bytes.fromhex('535152565789c1bb0100000031d2e80000000089c683f8ff741dbb0200000089c831d2e80000000089f289c731db89c8e80000000089f85f5e5a595bc3')
HANDLE_LENGTH_BINDINGS=tuple(Mixed32Binding('rel32',site,'lot7p_seek_handle_',
    'SEEK_HANDLE','src/game/seek_handle.asm') for site in (15,36,49))


def handle_length_record_shape():
    """Pin the full 61-byte module and all three TARGET-frame seek operands."""
    shape=radix_digit_record_shape()
    shape[6]=(0x99,bytes.fromhex('293d000000060201'))
    raw=HANDLE_LENGTH_BINDINGS[0].symbol.encode('ascii')
    shape[17]=(0x8c,bytes([len(raw)])+raw+b'\0')
    shape[18]=(0xa1,bytes.fromhex('800100000000')+HANDLE_LENGTH_TEMPLATE)
    shape[19]=(0x9d,bytes.fromhex('a40f5601a4245601a4315601'))
    raw=HANDLE_LENGTH_PUBLIC.encode('ascii')
    shape[20]=(0x91,b'\0\1'+bytes([len(raw)])+raw+bytes(5))
    return shape


def patch_seek_record_shape():
    """Pin the full 37-byte flat module before excluding its framed companion."""
    shape=fade_record_shape(PATCH_SEEK_PUBLIC,PATCH_SEEK_BINDING.symbol)
    shape[8]=(0x99,bytes.fromhex('6925000000070201'))
    shape[21]=(0xa1,b'\1'+bytes(4)+PATCH_SEEK_TEMPLATE+VOICE_PAIR_END_CODE)
    shape[22]=(0x9d,bytes.fromhex('a404160201'))
    raw=PATCH_SEEK_END_PUBLIC.encode('ascii')
    shape[23]=(0x91,shape[23][1]+bytes([len(raw)])+raw+(28).to_bytes(4,'little')+b'\0')
    return shape


def integer_wrapper_record_shape():
    """The complete two-public module; both entries share one call/return tail."""
    shape=radix_digit_record_shape()
    shape[6]=(0x99,bytes.fromhex('2912000000060201'))
    raw=INTEGER_WRAPPER_BINDING.symbol.encode('ascii')
    shape[17]=(0x8c,bytes([len(raw)])+raw+b'\0')
    shape[18]=(0xa1,bytes.fromhex('800100000000')+INTEGER_WRAPPER_TEMPLATE)
    shape[19]=(0x9d,bytes.fromhex('a4045601'))
    raw=INTEGER_WRAPPER_PUBLIC.encode('ascii');signed=INTEGER_WRAPPER_SIGNED_PUBLIC.encode('ascii')
    shape[20]=(0x91,b'\0\1'+bytes([len(raw)])+raw+bytes(5)+
               bytes([len(signed)])+signed+(10).to_bytes(4,'little')+b'\0')
    return shape


def radix_digit_record_shape():
    """The complete observed 9.01 small-model module and TARGET-frame call."""
    def named(value):
        raw=value.encode('ascii')
        return bytes([len(raw)])+raw
    return [
        (0x80,bytes.fromhex('064c4541462e43')),
        (0x88,bytes.fromhex('80a1')),
        (0x88,bytes.fromhex('809b33734f63')),
        (0x88,bytes.fromhex('80fe44010243')),
        (0x96,bytes.fromhex('0004434f4445044441544103425353064447524f5550')),
        (0x96,bytes.fromhex('055f54455854')),
        (0x99,bytes.fromhex('2950000000060201')),
        (0x88,bytes.fromhex('80fe4f01')),
        (0x96,bytes.fromhex('05434f4e5354')),
        (0x99,bytes.fromhex('a900000000070301')),
        (0x96,bytes.fromhex('06434f4e535432')),
        (0x99,bytes.fromhex('a900000000080301')),
        (0x96,bytes.fromhex('055f44415441')),
        (0x99,bytes.fromhex('a900000000090301')),
        (0x96,bytes.fromhex('045f425353')),
        (0x99,bytes.fromhex('a9000000000a0401')),
        (0x9a,bytes.fromhex('05ff02ff03ff04ff05')),
        (0x8c,named(RADIX_DIGIT_BINDING.symbol)+b'\0'),
        (0xa1,bytes.fromhex('800100000000')+RADIX_DIGIT_TEMPLATE),
        (0x9d,bytes.fromhex('a4195601')),
        (0x91,b'\0\1'+named(RADIX_DIGIT_PUBLIC)+bytes(5)),
        (0x88,bytes.fromhex('809f6d6174683372')),
        (0x8a,b'\0')]

STRING_INTEGER_PUBLIC='lot7p_runtime_platform_373f0_'
STRING_INTEGER_TEMPLATE=bytes.fromhex('56575589e583ec105089d789de894df085d2740289028b55ec8a02fec00fb6c0f6800000000002740342ebed8a028845f83c2b74043c2d75014285f67529803a307513807a01787406807a01587507be10000000eb11803a307507be08000000eb05be0a00000083fe027c0583fe247e12e800000000c7000d00000031c0e9a500000083fe107514803a30750f807a01787406807a0158750383c202c645fc008955f431db31c08a02e80000000039f07d1289d90fafde01c339cb7304c645fc0142ebe13b55f475038b55ec85ff74028917837df001751481fb00000080720c7506807df82d7404c645fc01807dfc00742ce800000000c7000e000000837df0007507b8ffffffffeb1e807df82d7507b800000080eb11b8ffffff7feb0a807df82d7502f7db89d889ec5d5f5ec3')
STRING_INTEGER_BINDINGS=(
    Mixed32Binding('abs32',34,'_lot7p_character_class','STATE_14A0','src/game/shared_data.asm'),
    Mixed32Binding('rel32',114,'lot7p_errno_address_','FUNCTION_26546','src/game/errno_address.asm'),
    Mixed32Binding('rel32',170,'lot7p_runtime_platform_37530_','FUNCTION_37530','src/game/runtime_platform_37530.asm'),
    Mixed32Binding('rel32',243,'lot7p_errno_address_','FUNCTION_26546','src/game/errno_address.asm'),
)

def string_integer_record_shape():
    """Pin both LEDATA fragments, PUBDEF placement and their external contexts."""
    shape=radix_digit_record_shape()
    shape[6]=(0x99,bytes.fromhex('292e010000060201'))
    externals=[]
    for b in STRING_INTEGER_BINDINGS:
        if b.symbol not in externals:externals.append(b.symbol)
    shape[17]=(0x8c,b''.join(bytes([len(s)])+s.encode('ascii')+b'\0' for s in externals))
    shape[18]=(0xa1,bytes.fromhex('800100000000')+STRING_INTEGER_TEMPLATE[:174])
    shape[19]=(0x9d,bytes.fromhex('e4225601a4725602a4aa5603'))
    raw=STRING_INTEGER_PUBLIC.encode('ascii')
    shape[20]=(0x91,b'\0\1'+bytes([len(raw)])+raw+bytes(5))
    shape[21:21]=[(0xa1,bytes.fromhex('8001ae000000')+STRING_INTEGER_TEMPLATE[174:]),
                  (0x9d,bytes.fromhex('a4455602'))]
    return shape


VOICE_ADDRESS_HALF_PUBLIC='lot7p_voice_support_35a80_'
VOICE_ADDRESS_HALF_END_PUBLIC='lot7p_voice_address_half_end_'
VOICE_ADDRESS_HALF_TEMPLATE=bytes.fromhex('5589e55289c225ffff030081e20000fcffd1f809d08d65fc5a5dc390')


def voice_address_half_record_shape():
    """Pin all 37 bytes and both publics before excluding the 9-byte companion."""
    shape=fade_record_shape(VOICE_ADDRESS_HALF_PUBLIC,'unused')
    shape[8]=(0x99,bytes.fromhex('6925000000070201'))
    shape[21]=(0xa1,b'\1'+bytes(4)+VOICE_ADDRESS_HALF_TEMPLATE+VOICE_PAIR_END_CODE)
    raw=VOICE_ADDRESS_HALF_END_PUBLIC.encode('ascii')
    shape[23]=(0x91,shape[23][1]+bytes([len(raw)])+raw+(28).to_bytes(4,'little')+b'\0')
    del shape[22]  # No FIXUPP or EXTDEF exists in this arithmetic-only module.
    del shape[20]
    return shape


def note_field_record_shape(symbol, external):
    """The only qualified nonzero compiler addend: note-array field +6."""
    shape=fade_record_shape(symbol,external)
    shape[8]=(0x99,bytes.fromhex('691c000000070201'))
    raw=bytearray(NOTE_FIELD_TEMPLATE);raw[18:22]=(6).to_bytes(4,'little')
    shape[21]=(0xa1,b'\1'+bytes(4)+raw)
    shape[22]=(0x9d,bytes.fromhex('e412160201'))
    return shape


def cancel_fade_record_shape(symbol, pointer, remover):
    shape = fade_record_shape(symbol, pointer)
    raw = remover.encode('ascii')
    if not 1 <= len(raw) <= 255:
        raise ValueError("Invalid task-removal external")
    shape[8] = (0x99, bytes.fromhex('691e000000070201'))
    shape[20] = (0x8c, shape[20][1]+bytes([len(raw)])+raw+b'\0')
    shape[21] = (0xa1, b'\1'+bytes(4)+CANCEL_FADE_TEMPLATE)
    shape[22] = (0x9d, bytes.fromhex('e404160201a411160202e417160201'))
    return shape


FIXED_POINT_TEMPLATE = bytes.fromhex("51565589e583ec0489c189de8955fc85d27d09f75dfc8d4801c6002d837e08ff7507c7460804000000bb0a00000031c089ca668b45fee80000000089cb8d5101803900740489d1ebf4837e08007428c6012e31c089d1eb1766c745fe00006b55fc0a8955fc8a55fe80c230408811413b46087ce4c60100f645fd80744a39d975318d4b01c603318d4101803930750489c1ebf480392e7511c601308d4801c6002e803930750341ebf8c6013041c60100eb154980392e7501498039397404fe01eb05c60130ebb689ec5d5e59c3")


OUTPUT_SPECIFIER_TEMPLATE = bytes.fromhex("515689d631c9884b1789dac6431620e800000000894b0489c28038307222803839771d6b4b040a31d28a1083ea3001d140894b04803830722380383976e5eb1c80382a75178306048b168b52fc89530485d27d07f75b04804b140840c74308ffffffff80382e754340c743080000000080382a75198306048b168b52fc89530885d27d07c74308ffffffff40eb1d803830721880383977136b4b080a31d28a1083ea3001d140894b08ebe38a088d500180f94e7217763a80f96c7209761c80f9777417eb3280f9687417eb2b80f9467226761680f94c7419eb1d40804b1420eb1689d0804b1410eb0e89d0804b1480eb0689d0804b14405e59c3")


CHARACTER_WRITER_TEMPLATE = bytes.fromhex("535189c3f6420c027519e800000000c70004000000b8ffffffff804a0c20e973000000837a0800750789d0e800000000b90004000083fb0a7533b900060000f6420c407528804a0d108b02c6000dff02ff42048b42043b4214751289d0e80000000085c07407b8ffffffffeb29804a0d108b028818ff02ff4204854a0c75088b42043b4214750b89d0e80000000085c075d431c088d8595bc3")


SCAN_SPECIFIER_TEMPLATE = bytes.fromhex("53515589e583ec04804a1001806210fb806210f7806210ef806210df806210bf8062107fc7420cffffffff80382a750540806210fe31db8a18895dfc8a5dfcfec30fb6dbf6830000000020742931db6bdb0a8b4dfc83e9304001cb31c98a08894dfc8a4dfcfec10fb6c9f681000000002075dc895a0c8d580180384e750889d8804a1008eb0b803846750689d8804a10048a088d580180f9687210761580f96c7225761680f9777411eb1c80f94c7411eb1589d8804a1010eb0d40804a1020eb0689d8804a104089ec5d595bc3")


ASCII_INTEGER_TEMPLATE = bytes.fromhex("5351528a10fec20fb6d2f6820000000002740340ebed8a0880f92b740580f92d75014031db8a10fec20fb6d2f6820000000020740f6bdb0a31d28a1001d34083eb30ebe180f92d7502f7db89d85a595bc3")


SCAN_WHITESPACE_TEMPLATE = bytes.fromhex("53515289c331c989d8ff1389c2fec00fb6c0f6800000000002740341ebe9f6431002750789d089daff530489c85a595bc3")


SCAN_WRAPPER_TEMPLATE = bytes.fromhex(
    "5589e583ec14c745ec000000008945f48d45ecc745f000000000e80000000089ec5dc3")


FORMAT_BUFFER_TEMPLATE = bytes.fromhex("535152565589e583ec048b75188d45208b551c8945fcb9000000008d5dfc89f0e8000000008d1c06c6030089ec5d5e5a595bc3")


FORMAT_STREAM_TEMPLATE = bytes.fromhex("5156575589e583ec0489c68b780c83e73080600ccf897dfc837808007505e80000000031fff6460d04740d80660dfbbf01000000804e0d01b90000000089f0e80000000089c285ff740f80660dfe89f0804e0d04e800000000f6460c207405baffffffff8b5dfc89d0095e0c89ec5d5f5e59c3")


PRINT_TEMPLATE = bytes.fromhex("53525589e583ec048d5d14b800000000895dfc8b55108d5dfce80000000089ec5d5a5bc3")


OPEN_STREAM_TEMPLATE = bytes.fromhex("5331dbe8000000005bc3")


CLOSE_STREAM_TEMPLATE = bytes.fromhex("535289c285c07410e80000000089c389d0e800000000eb05bbffffffff89d85a5bc3")


TELL_STREAM_TEMPLATE = bytes.fromhex("535289c28b4010e80000000089c383f8ff7416837a04007410f6420d1074078b420401d8eb032b42045a5bc3")


ALLOCATE_STREAM_TEMPLATE = bytes.fromhex("5289c2e800000000837a14007525f6420d027409c7421486000000eb16f6420d047409c7421401000000eb07c74214001000008b4214e80000000089420885c0751780620df88d4218804a0d04894208c7421401000000eb04804a0c088b42088902c74204000000005ac3")


STREAM_MODE_TEMPLATE = bytes.fromhex("5289c2f6400d20751a8b4010e80000000085c0740e804a0d20f6420d077504804a0d025ac3")


TEXT_BYTE_TEMPLATE = bytes.fromhex("535289c2ff4804837804007d09e80000000089c3eb0a8b00ff0231db8a0088c389d883fb0d751bff4a04837a04007d0989d0e800000000eb098b02ff028a000fb6c083f81a7509b8ffffffff804a0c105a5bc3")


UNBUFFERED_BYTE_TEMPLATE = bytes.fromhex("5289c2e80000000085c07507b8ffffffffeb0dff4a04ff028b028a40ff0fb6c05ac3")


READ_BYTE_TEMPLATE = bytes.fromhex("5289c2f6400c017516e800000000c70004000000b8ffffffff804a0c20eb19ff4804837804007d07e800000000eb098b008a000fb6c0ff02f6420c40752e83f80d751bff4a04837a04007d0989d0e800000000eb098b028a000fb6c0ff0283f81a7509b8ffffffff804a0c105ac3")


REFILL_STREAM_TEMPLATE = bytes.fromhex("53515289c1837808007505e800000000f6410d207410f6410d06740ab800200000e80000000080610cfb8b410889018b410c25002400003d00240000752483791000751ec7410400000000e80000000083f8ff742a8b118802c7410401000000eb1df6410d047407bb01000000eb038b59148b118b4110e800000000894104837904007f13750680490c10eb0b80490c20c74104000000008b41045a595bc3")


FLUSH_STREAM_TEMPLATE = bytes.fromhex("5351525689c131f6f6400c027515e800000000c70004000000b8ffffffffe983000000f6400d10744280600deff6400c020f846100000083780800745b8b58048b50088b4010e8000000003b41047412e800000000c7000c000000beffffffffeb3283f8ff753189c6eb2983780800742780600cef8b400485c0741189c2bb01000000f7da8b4110e80000000083f8ff750689c680490c208b4108890189f0c74104000000005e5a595bc3")


READ_ITEMS_TEMPLATE = bytes.fromhex("56575589e583ec045052f6410c017516e800000000c7000400000031c080490c20e9dd0000000fafda85db750789d8e9cf00000083790800750789c8e800000000c745fc00000000f6410c400f848c00000089de8379040074228b790439f7760289f78b45f8017dfc89fb8b1129fee8000000000139017df829790485f60f84770000003b71147306f6410d04743f89f3f6410d04750d81fe00020000760580e7fe30db8b55f88b4110e80000000083f8ff750680490c20eb4185c0750680490c10eb370145f80145fc29c6eb8689c8e80000000085c07422e976ffffff8b75f88d141e89c8e8000000008806f6410c30750846ff45fc39d675e98b45fc31d2f775f489ec5d5f5ec3")

WRITE_ITEMS_TEMPLATE = bytes.fromhex("56575589e583ec1089c78955f089def6410c027516e800000000c7000400000031c080490c20e9290100000faff285f6750789f0e91b01000083790800750789c8e8000000008b410cc745f80000000083e03080610ccf8945f4f6410c400f84930000008975fc83790400753d8b45fc3b4114723589c66681e600fe85f6750289c689fa89f38b4110e80000000039f07411e800000000c7000c00000080490c20eb3e83feff7539ebf38b71142b71043b75fc76038b75fc89fa89f38b01e800000000013101710480490d108b41043b41147406f6410d04740789c8e8000000000175f801f72975fc744ef6410c200f8472ffffffeb4231dbf6410d04740d80610dfbbb0100000080490d0131c089ca8a07e80000000047f6410c307508ff45f83b75f875e685db740f80610dfe89c880490d04e800000000f6410c207407c745f8000000008b45f431d209410c8b45f8f775f089ec5d5f5ec3")

SEEK_STREAM_TEMPLATE = bytes.fromhex("5156575589e583ec0489c189def6400c020f846700000085db752485d27d20f6400d107405e800000000e800000000c70009000000b8ffffffffe93b010000f6410d10740989c8e800000000eb1483fe0175032b51048b41088901c741040000000080610cef89f38b4110e80000000083f8ff0f85ff000000e9fc000000837808007505e80000000083790400750df6410d20750789c8e800000000f6410c040f85a800000083fe01751585d27e113b51047d0c011131c0295104e9ba00000089c8e80000000089c78945fc83f8ff0f8455ffffff83fe01720c761383fe02741be944ffffff85f67409e93bffffff01c231f685d27d22e92effffff89f38b4110e80000000083f8ff0f846b0000008b4110e80000000089c289d780610cef2b7dfc3b79047d278b41082b0139c77c1e83fe0275108b55fc8b411031db035104e800000000013931c0297904eb2c8b41088901c741040000000083fe027506f6410c04741380610cfb89f38b4110e80000000083f8ff740231c089ec5d5f5e59c3")



SET_DOS_ERROR_TEMPLATE = bytes.fromhex("535289c288c30fb6c0a30000000081fa000100007339803d0000000003721980fa507504b30eeb1080fa227204b313eb0780fa207202b30580fb137602b3130fb6c3660fbe80000000000fbfd0eb09c1ea0881e2ff000000e8000000008910b8ffffffff5a5bc3")


GET_HANDLE_FLAGS_TEMPLATE = bytes.fromhex("535289c23b0500000000720431c0eb3883f8057f2b89c3a100000000c1e302f644030140751a804c03014089d0e80000000085c0740aa100000000804c180120a1000000008b04905a5bc3")


ALLOCATE_SLOT_TEMPLATE = bytes.fromhex("5352ba00000000eb41f6420c037538b808000000e80000000085c0750fe800000000c7000500000031d2eb178950048b1d000000008918a300000000c7420c0300000089d0eb4283c21a81fa0000000072b7b822000000e80000000085c0741c8d5008c7420c034000008950048b1d000000008918a300000000ebc7e800000000c7000500000031c05a5bc3")


OPEN_HANDLE_TEMPLATE = bytes.fromhex("5689c689d080610cfce80000000009410c31c08a02e80000000088c23c72752d31c0f6410c027405b802000000f6410c40740580cc02eb0380cc016a00535056e80000000083c410894110eb51f6410c010f95c00fb6c083c02180fa6175040c10eb020c40f6410c40740580cc02eb0380cc016880010000535056e80000000083c41089411080fa61751383f8ff740ebb0200000089c831d2e800000000837910ff750b89c8e80000000031c0eb1431c089410489410889411489c8e80000000089c85ec3")


OPEN_SHARED_TEMPLATE = bytes.fromhex("515689c631c0e80000000089c185c0740789f0e8000000005e59c3")


RELEASE_SLOT_TEMPLATE = bytes.fromhex("535289c3ba000000008b0285c074123b5804740489c2ebf18b18891ae8000000005a5bc3")


TEMP_NAME_TEMPLATE = bytes.fromhex("5351565789c189d7e800000000ba0400000089c389cec6017401caeb1089d883e00fc1eb04e80000000088024a39f275ec89f8c1f80483e00fc641055fe80000000088410689f883e00fe800000000884107c641082ec6410974c6410a6dc6410b70c6410c005f5e595bc3")


PARSE_MODE_TEMPLATE = bytes.fromhex("5351525589e583ec0489c231c08a0231dbe8000000008845fc3c72741a3c7774163c617412e800000000c7000900000031c0e97700000089d80c03807a012b752089c30c40807a02627412807a02747442813d0000000000020000753689c3eb3289d980c940807a0162750d89cb807a022b751f80c903eb18807a01747506807a022bebd6813d0000000000020000750289cb807dfc77750580cb02eb0e807dfc61750580cb82eb0380cb0189d889ec5d5a595bc3")


FLUSH_MASKED_TEMPLATE = bytes.fromhex("53515289c18b150000000031dbeb168b420485480c740c43f6400d107405e8000000008b1285d275e689d85a595bc3")


CLOSE_INTERNAL_TEMPLATE = bytes.fromhex("535152565589e583ec1089c1a10000000085c0750ab8ffffffffe9740000003b480474048b00ebe983790c0074e731f6f6410d10740989c8e80000000089c689c8e80000000089c283f8ff740a8b411031dbe8000000008b4110e80000000009c6f6410c08740f8b4108e800000000c7410800000000f6410d08741531d28d45f08a5119e8000000008d45f0e80000000089f089ec5d5e5a595bc3")

# Observed Watcom 9.01 records: CODE offset, payload size, declared externals.
SPLIT_MIXED_LAYOUTS = {
    (55,): ((0, 172, 1), (172, 33, 1)),
    (16,): ((0, 171, 1), (171, 79, 1)),
    (70, 108): ((0, 171, 1), (171, 34, 1)),
    (10, 22, 65, 124, 154, 167, 189): ((0, 171, 5), (171, 26, 6)),
    (18, 38, 83, 135): ((0, 172, 3), (172, 9, 3)),
    (38, 43, 72, 108, 133, 152, 195, 258, 275, 321, 367): ((0, 171, 5), (171, 175, 7), (346, 39, 7)),
    (22, 66, 138, 147, 191, 221, 275, 309): ((0, 173, 3), (173, 171, 6), (344, 2, 6)),
    (17, 61, 112, 171, 209, 231): ((0, 175, 4), (175, 90, 6)),
}


def extract_mixed_leaf(blob, symbol, declarations):
    bindings = mixed32_bindings(declarations)
    if symbol in VOICE_CONFIG_PUBLICS or bindings in (VOICE_CONFIG_FIRST_BINDINGS,VOICE_CONFIG_SECOND_BINDINGS):
        stem=VOICE_CONFIG_PUBLICS.get(symbol)
        if stem is None:raise ValueError('Wrong voice configuration public')
        expected,data,cls,shape=(VOICE_CONFIG_FIRST_BINDINGS,VOICE_CONFIG_FIRST_TEMPLATE,VoiceConfigFirstFragment,voice_config_first_record_shape) if stem=='voice_support_35c70' else (VOICE_CONFIG_SECOND_BINDINGS,VOICE_CONFIG_SECOND_TEMPLATE,VoiceConfigSecondFragment,voice_config_second_record_shape)
        if bindings!=expected:raise ValueError('Wrong voice configuration public/bindings')
        check_legacy_flat_records(blob,shape())
        return cls(data,bindings)
    if symbol==CLOSE_STREAMS_BODY_PUBLIC or bindings==CLOSE_STREAMS_BODY_BINDINGS:
        if symbol!=CLOSE_STREAMS_BODY_PUBLIC or bindings!=CLOSE_STREAMS_BODY_BINDINGS:
            raise ValueError("Wrong canonical shared close-helper roles")
        check_legacy_flat_records(blob,close_streams_body_record_shape())
        return Mixed32Fragment(CLOSE_STREAMS_BODY_TEMPLATE,bindings)
    if symbol==STANDARD_INIT_PUBLIC or bindings==STANDARD_INIT_BINDINGS:
        if symbol!=STANDARD_INIT_PUBLIC or bindings!=STANDARD_INIT_BINDINGS:
            raise ValueError("Wrong canonical standard-stream initializer roles")
        check_legacy_flat_records(blob,standard_init_record_shape())
        return Mixed32Fragment(STANDARD_INIT_TEMPLATE,bindings)
    if symbol==REOPEN_STREAM_PUBLIC or bindings==REOPEN_STREAM_BINDINGS:
        if symbol!=REOPEN_STREAM_PUBLIC or bindings!=REOPEN_STREAM_BINDINGS:
            raise ValueError("Wrong canonical reopen-stream roles")
        check_legacy_flat_records(blob,reopen_stream_record_shape())
        return Mixed32Fragment(REOPEN_STREAM_TEMPLATE,bindings)
    if bindings==ENVIRONMENT_BINDINGS:
        if symbol!=ENVIRONMENT_PUBLIC:raise ValueError('Wrong environment lookup public')
        check_legacy_flat_records(blob,environment_record_shape())
        return Mixed32Fragment(ENVIRONMENT_TEMPLATE,bindings)
    if bindings==MUSIC_ERROR_BINDINGS:
        if symbol!=MUSIC_ERROR_PUBLIC:raise ValueError('Wrong music error-message public')
        check_legacy_flat_records(blob,music_error_record_shape())
        return MusicErrorFragment(MUSIC_ERROR_TEMPLATE,bindings)
    if symbol==FX11_PUBLIC or bindings==FX11_BINDINGS:
        if symbol!=FX11_PUBLIC or bindings!=FX11_BINDINGS:raise ValueError('Wrong FX11 public/bindings')
        check_legacy_flat_records(blob,fx11_record_shape())
        return Fx11Fragment(FX11_TEMPLATE,bindings)
    if symbol==FX05_PUBLIC or bindings==FX05_BINDINGS:
        if symbol!=FX05_PUBLIC or bindings!=FX05_BINDINGS:raise ValueError('Wrong FX05 public/bindings')
        check_legacy_flat_records(blob,fx05_record_shape())
        return Fx05Fragment(FX05_TEMPLATE,bindings)
    if symbol==FX04_PUBLIC or bindings==FX04_BINDINGS:
        if symbol!=FX04_PUBLIC or bindings!=FX04_BINDINGS:raise ValueError('Wrong FX04 public/bindings')
        check_legacy_flat_records(blob,fx04_record_shape())
        return Fx04Fragment(FX04_TEMPLATE,bindings)
    if symbol==FX09_PUBLIC or bindings==FX09_BINDINGS:
        if symbol!=FX09_PUBLIC or bindings!=FX09_BINDINGS:raise ValueError('Wrong FX09 public/bindings')
        check_legacy_flat_records(blob,fx09_record_shape())
        return Fx09Fragment(FX09_TEMPLATE,bindings)
    if symbol==FX01_PUBLIC or bindings==FX01_BINDINGS:
        if symbol!=FX01_PUBLIC or bindings!=FX01_BINDINGS:raise ValueError('Wrong FX01 public/bindings')
        check_legacy_flat_records(blob,fx01_record_shape())
        return Fx01Fragment(FX01_TEMPLATE,bindings)
    if symbol==FX12_PUBLIC or bindings==FX12_BINDINGS:
        if symbol!=FX12_PUBLIC or bindings!=FX12_BINDINGS:raise ValueError('Wrong FX12 public/bindings')
        check_legacy_flat_records(blob,fx12_record_shape())
        return Fx12Fragment(FX12_TEMPLATE,bindings)
    if symbol==FX10_PUBLIC or bindings==FX10_BINDINGS:
        if symbol!=FX10_PUBLIC or bindings!=FX10_BINDINGS:raise ValueError('Wrong FX10 public/bindings')
        check_legacy_flat_records(blob,fx10_record_shape())
        return Fx10Fragment(FX10_TEMPLATE,bindings)
    if symbol==FX03_PUBLIC or bindings==FX03_BINDINGS:
        if symbol!=FX03_PUBLIC or bindings!=FX03_BINDINGS:raise ValueError('Wrong FX03 public/bindings')
        check_legacy_flat_records(blob,fx03_record_shape())
        return Fx03Fragment(FX03_TEMPLATE,bindings)
    if symbol==MUSIC_REGISTER_PUBLIC or bindings==MUSIC_REGISTER_BINDINGS:
        if symbol!=MUSIC_REGISTER_PUBLIC or bindings!=MUSIC_REGISTER_BINDINGS:raise ValueError('Wrong music registration roles')
        check_legacy_flat_records(blob,music_register_record_shape())
        return Mixed32Fragment(MUSIC_REGISTER_TEMPLATE,bindings)
    if symbol==MUSIC_CONFIG1_PUBLIC or bindings==MUSIC_CONFIG1_BINDINGS:
        if symbol!=MUSIC_CONFIG1_PUBLIC or bindings!=MUSIC_CONFIG1_BINDINGS:raise ValueError('Wrong optional music installer roles')
        check_legacy_flat_records(blob,music_config1_record_shape(),(b'C:\\musiccfg.h',b'C:\\LEAF.C'))
        return Mixed32Fragment(MUSIC_CONFIG1_TEMPLATE,bindings)
    if symbol==MUSIC_CONFIG2_PUBLIC or bindings==MUSIC_CONFIG2_BINDINGS:
        if symbol!=MUSIC_CONFIG2_PUBLIC or bindings!=MUSIC_CONFIG2_BINDINGS:raise ValueError('Wrong music installer roles')
        check_legacy_flat_records(blob,music_config2_record_shape(),(b'C:\\musiccfg.h',b'C:\\LEAF.C'))
        return Mixed32Fragment(MUSIC_CONFIG2_TEMPLATE,bindings)
    if bindings==DISPATCH_ERROR_BINDINGS:
        if symbol!=DISPATCH_ERROR_PUBLIC:raise ValueError('Wrong dispatch-error public')
        check_legacy_flat_records(blob,dispatch_error_record_shape())
        return DispatchErrorFragment(DISPATCH_ERROR_TEMPLATE,bindings)
    if bindings==SELECT_MUSIC_BINDINGS:
        if symbol!=SELECT_MUSIC_PUBLIC:raise ValueError('Wrong music selector public')
        check_legacy_flat_records(blob,select_music_record_shape(),(b'C:\\musiccfg.h',b'C:\\LEAF.C'))
        return SelectMusicFragment(SELECT_MUSIC_TEMPLATE,bindings)
    if bindings==MUSIC_OPERATION04_BINDINGS:
        if symbol!=MUSIC_OPERATION04_PUBLIC:raise ValueError('Wrong music-operation04 public')
        check_legacy_flat_records(blob,music_operation04_record_shape())
        return MusicOperation04Fragment(MUSIC_OPERATION04_TEMPLATE,bindings)
    if bindings==DMA_ERROR_BINDINGS:
        if symbol!=DMA_ERROR_PUBLIC:raise ValueError('Wrong DMA error-message public')
        check_legacy_flat_records(blob,dma_error_record_shape())
        return DmaErrorFragment(DMA_ERROR_TEMPLATE,bindings)
    if bindings==DMA_VALIDATE_BINDINGS:
        if symbol!=DMA_VALIDATE_PUBLIC:raise ValueError("Wrong DMA validator public")
        check_legacy_flat_records(blob,dma_validate_record_shape())
        return Mixed32Fragment(DMA_VALIDATE_TEMPLATE,bindings)
    if bindings==VOICE_STARTUP_BINDINGS:
        if symbol!=VOICE_STARTUP_PUBLIC:raise ValueError("Wrong voice startup public")
        check_legacy_flat_records(blob,voice_startup_record_shape())
        return Mixed32Fragment(VOICE_STARTUP_TEMPLATE,bindings)
    for role,canonical in VOICE_INSTALLER_BINDINGS.items():
        if bindings==canonical:
            if symbol!='lot7p_voice_support_'+role+'_':raise ValueError('Wrong voice installer public')
            check_legacy_flat_records(blob,voice_installer_record_shape(role))
            return Mixed32Fragment(VOICE_INSTALLER_TEMPLATES[role],bindings)
    for role,canonical in VOICE_CALLBACK_WRAPPER_BINDINGS.items():
        if bindings==canonical:
            if symbol!='lot7p_voice_support_'+role+'_':raise ValueError('Wrong callback wrapper public')
            check_legacy_flat_records(blob,voice_callback_wrapper_record_shape(role))
            return Mixed32Fragment(VOICE_CALLBACK_WRAPPER_TEMPLATE,bindings)
    if bindings==VOICE_INIT_BINDINGS:
        if symbol!=VOICE_INIT_PUBLIC:raise ValueError('Wrong voice initializer public')
        check_legacy_flat_records(blob,voice_init_record_shape())
        return Mixed32Fragment(VOICE_INIT_TEMPLATE,bindings)
    if bindings==PATCH_VALIDATOR_BINDINGS:
        if symbol!=PATCH_VALIDATOR_PUBLIC:raise ValueError("Wrong validator public")
        check_legacy_flat_records(blob,patch_validator_record_shape())
        return Mixed32Fragment(PATCH_VALIDATOR_TEMPLATE,bindings)
    for role,canonical in PATCH_IO_BINDINGS.items():
        if bindings==canonical:
            if symbol!=PATCH_IO_PUBLICS[role]:raise ValueError("Wrong patch IO public")
            check_legacy_flat_records(blob,patch_io_record_shape(role))
            return Mixed32Fragment(PATCH_IO_TEMPLATES[role],bindings)
    if bindings==HANDLE_LENGTH_BINDINGS:
        if symbol!=HANDLE_LENGTH_PUBLIC:
            raise ValueError('File length requires its canonical public')
        check_legacy_flat_records(blob,handle_length_record_shape())
        return Mixed32Fragment(HANDLE_LENGTH_TEMPLATE,bindings)
    if bindings==STRING_INTEGER_BINDINGS:
        if symbol!=STRING_INTEGER_PUBLIC:
            raise ValueError('Integer parser requires its canonical public')
        check_legacy_flat_records(blob,string_integer_record_shape())
        return Mixed32Fragment(STRING_INTEGER_TEMPLATE,bindings)
    if tuple((b.kind,b.offset,b.symbol_addend) for b in bindings)==(('abs32',18,6),):
        check_legacy_flat_records(blob,note_field_record_shape(symbol,bindings[0].symbol))
        return Mixed32Fragment(NOTE_FIELD_TEMPLATE,bindings)
    if tuple((b.kind,b.offset) for b in bindings)==(('abs32',10),('abs32',18)):
        check_legacy_flat_records(blob,runtime_error_string_record_shape(symbol,bindings))
        return Mixed32Fragment(RUNTIME_ERROR_STRING_TEMPLATE,bindings)
    if tuple((b.kind,b.offset) for b in bindings)==(('rel32',13),('rel32',20)):
        check_legacy_flat_records(blob,voice_pair_record_shape(symbol,bindings[0].symbol))
        return Mixed32Fragment(VOICE_PAIR_TEMPLATE,bindings)
    if symbol in VOICE_FRAME_CALL_PUBLICS and tuple((b.kind,b.offset) for b in bindings)==(('rel32',4),):
        check_legacy_flat_records(blob,voice_frame_call_record_shape(symbol,bindings[0].symbol))
        return Mixed32Fragment(VOICE_FRAME_CALL_TEMPLATE,bindings)
    if tuple((b.kind,b.offset) for b in bindings)==(('rel32',1),):
        check_legacy_flat_records(blob,music_tail_record_shape(symbol,bindings[0].symbol))
        return Mixed32Fragment(MUSIC_TAIL_TEMPLATE,bindings)
    if tuple((b.kind,b.offset) for b in bindings)==(('rel32',2),('abs32',12)):
        check_legacy_flat_records(blob,reset_music_record_shape(symbol,bindings))
        return Mixed32Fragment(RESET_MUSIC_TEMPLATE,bindings)
    if tuple((b.kind,b.offset) for b in bindings) in (
            (('abs32',20),('rel32',27)),(('abs32',2),('rel32',9))):
        check_legacy_flat_records(blob,music_control_record_shape(symbol,bindings))
        return Mixed32Fragment(MUSIC_SET_TEMPLATE if bindings[0].offset==20 else MUSIC_GET_TEMPLATE,bindings)
    if tuple(b.offset for b in bindings) == (9,24,30,58,74,97,115,121,132,147,152,157,162,172,188):
        check_legacy_flat_records(blob,start_fade_record_shape(symbol,bindings))
        return Mixed32Fragment(START_FADE_TEMPLATE,bindings)
    if tuple(b.offset for b in bindings) == (8,14,22,28,37,42,49,55,63,77,86,91):
        check_legacy_flat_records(blob,tick_module_record_shape(symbol,bindings))
        return Mixed32Fragment(FADE_TICK_TEMPLATE,bindings)
    if tuple((item.kind, item.offset) for item in bindings) == (
            ('abs32', 4), ('rel32', 17), ('abs32', 23)):
        check_legacy_flat_records(blob, cancel_fade_record_shape(
            symbol, bindings[0].symbol, bindings[1].symbol))
        return Mixed32Fragment(CANCEL_FADE_TEMPLATE, bindings)
    data = _read_leaf(blob, symbol, bindings, mixed=True)
    templates = {(55,): (FIXED_POINT_TEMPLATE,), (16,): (OUTPUT_SPECIFIER_TEMPLATE,), (11, 44, 94, 138): (CHARACTER_WRITER_TEMPLATE,), (70, 108): (SCAN_SPECIFIER_TEMPLATE,), (12, 46): (ASCII_INTEGER_TEMPLATE,), (20,): (SCAN_WHITESPACE_TEMPLATE,), (23, 33): (FORMAT_BUFFER_TEMPLATE,), (9, 22, 27): (SCAN_WRAPPER_TEMPLATE,),
                 (31, 57, 64, 85): (FORMAT_STREAM_TEMPLATE,), (12, 26): (PRINT_TEMPLATE,),
                 (4,): (OPEN_STREAM_TEMPLATE, UNBUFFERED_BYTE_TEMPLATE),
                 (9, 18): (CLOSE_STREAM_TEMPLATE,), (8,): (TELL_STREAM_TEMPLATE,),
                 (13,): (STREAM_MODE_TEMPLATE,), (4, 55): (ALLOCATE_STREAM_TEMPLATE,),
                 (14, 51): (TEXT_BYTE_TEMPLATE,), (10, 41, 79): (READ_BYTE_TEMPLATE,),
                 (12, 34, 76, 120): (REFILL_STREAM_TEMPLATE,),
                 (15, 71, 81, 137): (FLUSH_STREAM_TEMPLATE,),
                 (17, 61, 112, 171, 209, 231): (READ_ITEMS_TEMPLATE,),
                 (22, 66, 138, 147, 191, 221, 275, 309): (WRITE_ITEMS_TEMPLATE,),
                 (38, 43, 72, 108, 133, 152, 195, 258, 275, 321, 367): (SEEK_STREAM_TEMPLATE,),
                 (18, 38, 83, 135): (PARSE_MODE_TEMPLATE,),
                 (7, 31): (FLUSH_MASKED_TEMPLATE,),
                 (10, 24, 70, 89): (SET_DOS_ERROR_TEMPLATE,),
                 (6, 24, 46, 55, 65): (GET_HANDLE_FLAGS_TEMPLATE,),
                 (3, 21, 30, 49, 56, 76, 88, 111, 118, 125): (ALLOCATE_SLOT_TEMPLATE,),
                 (10, 22, 65, 124, 154, 167, 189): (OPEN_HANDLE_TEMPLATE,),
                 (7, 20): (OPEN_SHARED_TEMPLATE,),
                 (5, 29): (RELEASE_SLOT_TEMPLATE,),
                 (9, 38, 62, 75): (TEMP_NAME_TEMPLATE,),
                 (13, 57, 66, 83, 91, 107, 133, 141): (CLOSE_INTERNAL_TEMPLATE,)}
    if data not in templates[tuple(item.offset for item in bindings)]:
        raise ValueError("Only observed zero-addend mixed instruction templates are qualified")
    return Mixed32Fragment(data, bindings)


def _read_leaf(blob, symbol, bindings, leaf_segment=("_TEXT", "CODE"), expected_size=None, *, absolute=False, target_relative=False, mixed=False):
    """Allow one public contiguous leaf in an explicitly selected storage segment.

    Relocation-free callers retain the original rejection of EXTDEF/FIXUPP.
    Qualified callers accept only observed OMF32 location9 external forms:
    FLAT-relative calls or TARGET-frame absolute/relative operands, with no
    extra displacement, thread, or addend.
    """
    if sum((absolute, target_relative, mixed)) > 1:
        raise ValueError("Cannot mix qualified external extraction modes")
    if expected_size is not None and (leaf_segment != ("_DATA", "DATA") or
            type(expected_size) is not int or not 1 <= expected_size <= DATA_LEAF_LIMIT):
        raise ValueError("Expected DATA size must be a positive bounded integer")
    binding_symbols = list(dict.fromkeys(item.symbol for item in bindings)) if mixed else []
    split_layout = SPLIT_MIXED_LAYOUTS.get(tuple(item.offset for item in bindings)) if mixed else None
    external_batches = [(i, count) for i, (_, _, count) in enumerate(split_layout or ())
                        if i == 0 or count != split_layout[i-1][2]]
    expected_declarations = {0x80: 1, 0x8c: len(external_batches) if split_layout else 1, 0x91: 1}
    strict_character_writer = ((mixed and tuple(item.offset for item in bindings) in ((11, 44, 94, 138), (16,), (55,))) or
                               (target_relative and bindings[0].offset in (13, 17)))
    writer_comments = []
    initialized_bytes = 0
    names, segments, publics, chunks = [""], [], [], []
    public_groups = []
    groups, externals, fixups = [None], [None], []
    declarations = {0x80: 0, 0x8c: 0, 0x91: 0}
    cursor, ended, context, previous_tag = 0, False, None, None

    def index(data, at):
        value = data[at]
        if value & 0x80:
            return ((value & 0x7f) << 8) | data[at+1], at+2
        return value, at+1

    def name(data, at):
        count = data[at]
        if at+1+count > len(data):
            raise ValueError("Truncated OMF name")
        return data[at+1:at+1+count].decode("ascii"), at+1+count

    try:
        while cursor < len(blob):
            if ended or cursor+3 > len(blob):
                raise ValueError("Truncated OMF or bytes after MODEND")
            record_start, tag = cursor, blob[cursor]
            size = int.from_bytes(blob[cursor+1:cursor+3], "little")
            end = cursor+3+size
            if size < 1 or end > len(blob) or sum(blob[cursor:end]) & 255:
                raise ValueError("Invalid OMF record length/checksum")
            data = blob[cursor+3:end-1]
            cursor = end
            if bindings is not None:
                if record_start == 0 and tag != 0x80:
                    raise ValueError("Qualified module must start with THEADR")
                if tag in declarations:
                    declarations[tag] += 1
                    if declarations[tag] > expected_declarations[tag]:
                        raise ValueError("Duplicate qualified module declaration record")
            if tag == 0x80:  # THEADR
                if bindings is not None:
                    value, at = name(data, 0)
                    if not value or at != len(data):
                        raise ValueError("Invalid qualified THEADR name")
            elif tag == 0x88:  # COMENT attributes and class
                if strict_character_writer:
                    writer_comments.append(data)
                if bindings is not None and len(data) < 2:
                    raise ValueError("Truncated qualified COMENT header")
            elif tag == 0x96:  # LNAMES
                at = 0
                while at < len(data):
                    value, at = name(data, at)
                    names.append(value)
            elif tag == 0x99:  # SEGDEF32
                if data[0] >> 5 == 0 or not data[0] & 1 or data[0] & 2:
                    raise ValueError("Unsupported segment attributes")
                length = int.from_bytes(data[1:5], "little")
                segment_name, at = index(data, 5)
                kind, at = index(data, at)
                overlay, at = index(data, at)
                if at != len(data):
                    raise ValueError("Unexpected SEGDEF32 payload")
                if ((mixed and tuple(item.offset for item in bindings) in ((70, 108), (11, 44, 94, 138), (16,), (55,))) or
                        (target_relative and bindings[0].offset in (13, 17, 34))):
                    expected_attributes = 0x29 if not segments else 0xa9
                    if data[0] != expected_attributes or names[overlay]:
                        raise ValueError("Unexpected qualified segment attributes or overlay")
                segments.append((length, names[segment_name], names[kind], names[overlay]))
            elif tag == 0x91:  # PUBDEF32
                group, at = index(data, 0)
                segment, at = index(data, at)
                if segment == 0:
                    raise ValueError("Absolute public is not a leaf")
                while at < len(data):
                    value, at = name(data, at)
                    if at+4 > len(data):
                        raise ValueError("Truncated public offset")
                    offset = int.from_bytes(data[at:at+4], "little")
                    type_index, at = index(data, at+4)
                    if (bindings is not None or leaf_segment == ("_DATA", "DATA")) and type_index != 0:
                        raise ValueError("Unsupported qualified public type index")
                    publics.append((value, segment, offset))
                    public_groups.append(group)
                if bindings is not None and len(publics) != 1:
                    raise ValueError("Expected one nonempty qualified PUBDEF32")
            elif tag == 0xa1:  # LEDATA32
                segment, at = index(data, 0)
                if at+4 > len(data):
                    raise ValueError("Truncated LEDATA32 offset")
                offset = int.from_bytes(data[at:at+4], "little")
                payload = data[at+4:]
                if split_layout:
                    position = len(chunks)
                    if (position >= len(split_layout) or segment != 1 or
                            (offset, len(payload), len(externals)-1) != split_layout[position]):
                        raise ValueError("Unexpected split CODE record placement or external prefix")
                if expected_size is not None and len(payload) > expected_size-initialized_bytes:
                    raise ValueError("Initialized DATA exceeds the expected leaf bound")
                chunks.append((segment, offset, payload))
                initialized_bytes += len(payload)
                context = segment, offset, len(payload)
            elif tag == 0xa3 and leaf_segment == ("_DATA", "DATA") and expected_size is not None:
                # Qualified Watcom LIDATA32 shape: flat repetitions of one zero byte.
                segment, at = index(data, 0)
                if at+12 != len(data) or data[at+8:] != b"\0\0\x01\0":
                    raise ValueError("Only flat zero-byte LIDATA32 runs are qualified")
                offset = int.from_bytes(data[at:at+4], "little")
                repeat = int.from_bytes(data[at+4:at+8], "little")
                if (not 1 <= segment <= len(segments) or
                        segments[segment-1][:3] != (expected_size, "_DATA", "DATA")):
                    raise ValueError("LIDATA32 does not target the bounded DATA leaf")
                if (not repeat or offset > expected_size or repeat > expected_size-offset or
                        repeat > expected_size-initialized_bytes):
                    raise ValueError("LIDATA32 expansion exceeds the initialized DATA bound")
                chunks.append((segment, offset, bytes(repeat)))
                initialized_bytes += repeat
                context = None
            elif tag == 0x9a:  # GRPDEF; only binding mode needs its frame semantics
                if bindings is not None:
                    group_name, at = index(data, 0)
                    members = []
                    while at < len(data):
                        if data[at] != 0xff:
                            raise ValueError("Unsupported group member")
                        member, at = index(data, at+1)
                        if not 1 <= member <= len(segments):
                            raise ValueError("Unknown group segment")
                        members.append(member)
                    groups.append((names[group_name], tuple(members)))
            elif tag == 0x8c and bindings is not None:  # EXTDEF
                if not data:
                    raise ValueError("Expected a nonempty qualified EXTDEF")
                at = 0
                while at < len(data):
                    value, at = name(data, at)
                    type_index, at = index(data, at)
                    if not value or type_index != 0 or value in externals:
                        raise ValueError("Unsupported external declaration")
                    externals.append(value)
                if split_layout:
                    batch = external_batches[declarations[0x8c]-1]
                    if (len(chunks) != batch[0] or
                            externals != [None]+binding_symbols[:batch[1]]):
                        raise ValueError("Unexpected split external declaration batch")
            elif tag == 0x9d and bindings is not None:  # qualified FIXUPP32 form
                if context is None or previous_tag != 0xa1:
                    raise ValueError("FIXUPP32 has no LEDATA context")
                if mixed:
                    segment, offset, count = context
                    local_bindings = [item for item in bindings
                                      if offset <= item.offset and item.offset+4 <= offset+count]
                    symbols = binding_symbols[:split_layout[len(chunks)-1][2]] if split_layout else binding_symbols
                    if (not local_bindings or
                            any(not 0 <= item.offset-offset <= 255 for item in local_bindings)):
                        raise ValueError("Unsupported mixed LEDATA operand context")
                    expected = b"".join(bytes((0xe4 if item.kind == "abs32" else 0xa4,
                                               item.offset-offset, 0x56, binding_symbols.index(item.symbol)+1))
                                        for item in local_bindings)
                    if data != expected or externals != [None]+symbols:
                        raise ValueError("Unsupported wrapper FIXUPP32 sequence")
                    fixups.extend((segment, item.offset, item.symbol) for item in local_bindings)
                elif absolute or target_relative:
                    operand = 36 if absolute else bindings[0].offset
                    encoded = bytes((0xe4 if absolute else 0xa4, operand, 0x56, 1))
                    if data != encoded or len(externals) != 2:
                        raise ValueError("Unsupported TARGET-frame FIXUPP32 form")
                    segment, offset, count = context
                    if operand+4 > count:
                        raise ValueError("External operand lies outside LEDATA")
                    fixups.append((segment, offset+operand, externals[1]))
                else:
                    at = 0
                    while at < len(data):
                        op = data[at]
                        # 0xa4..0xa7: FIXUP, self-relative, 32-bit offset location9.
                        if op & 0xfc != 0xa4 or at+3 > len(data) or data[at+2] != 0x16:
                            raise ValueError("Unsupported rel32 FIXUPP32 form")
                        local = ((op & 3) << 8) | data[at+1]
                        frame, at = index(data, at+3)
                        target, at = index(data, at)
                        if (frame != 2 or frame >= len(groups) or groups[frame] != ("FLAT", ()) or
                                target != 1 or target >= len(externals)):
                            raise ValueError("Unknown or non-FLAT external frame/target")
                        segment, offset, count = context
                        if local+4 > count:
                            raise ValueError("Relative operand lies outside LEDATA")
                        fixups.append((segment, offset+local, externals[target]))
            elif tag == 0x8a:
                if data != b"\0":
                    raise ValueError("Unexpected OMF entry point")
                ended = True
            elif tag not in (0x80, 0x88):
                raise ValueError(f"Unsupported OMF record {tag:#x}; no declared binder")
            previous_tag = tag
        code_segments = [i+1 for i, (_, value, kind, _) in enumerate(segments)
                         if (value, kind) == leaf_segment]
        if strict_character_writer and writer_comments != [bytes.fromhex(value) for value in (
                "80a1", "809b33734f63", "80fe44010243", "80fe4f01", "809f6d6174683372")]:
            raise ValueError("Unexpected qualified COMENT sequence")
        if not ended or len(code_segments) != 1:
            raise ValueError(f"Expected one complete {leaf_segment[1]} leaf")
        code_index = code_segments[0]
        length = segments[code_index-1][0]
        if expected_size is not None and length != expected_size:
            raise ValueError("Declared DATA length differs from the expected leaf size")
        if expected_size is None and length > len(blob):
            raise ValueError(f"Initialized {leaf_segment[1]} size exceeds object payload")
        if publics != [(symbol, code_index, 0)] or any(
                size for i, (size, _, _, _) in enumerate(segments, 1) if i != code_index):
            raise ValueError("Unexpected public, nonzero entry offset, or data segment")
        code, written = bytearray(length), bytearray(length)
        for segment, offset, payload in chunks:
            if segment != code_index or offset+len(payload) > length:
                raise ValueError(f"LEDATA outside the {leaf_segment[1]} leaf")
            if any(written[offset:offset+len(payload)]):
                raise ValueError("Overlapping LEDATA")
            code[offset:offset+len(payload)] = payload
            written[offset:offset+len(payload)] = b"\1" * len(payload)
        if not length or not all(written):
            raise ValueError(f"Uninitialized {leaf_segment[1]} bytes")
        if bindings is not None:
            valid_chunks = ([(segment, offset, len(payload)) for segment, offset, payload in chunks] ==
                            [(code_index, offset, count) for offset, count, _ in split_layout]
                            if split_layout else len(chunks) == 1 and chunks[0][:2] == (code_index, 0))
            if (not valid_chunks or len(externals) != (len(binding_symbols)+1 if mixed else 2) or
                    declarations != expected_declarations):
                raise ValueError("Unexpected qualified external module shape")
            if absolute or target_relative or mixed:
                members = (2, 3, 4) if target_relative and (bindings[0].offset == 13 or
                        (bindings[0].offset == 8 and len(segments) == 4)) else (2, 3, 4, 5)
                expected_segments = [(0, "CONST", "DATA", ""), (0, "CONST2", "DATA", ""),
                                     (0, "_DATA", "DATA", "")]
                if len(members) == 4:
                    expected_segments.append((0, "_BSS", "BSS", ""))
                if (code_index != 1 or public_groups != [0] or
                        groups != [None, ("DGROUP", members)] or
                        segments[1:] != expected_segments):
                    raise ValueError("Unexpected qualified TARGET-frame module shape")
            elif len(groups) != 3 or public_groups != [2]:
                raise ValueError("Unexpected qualified relative module shape")
            expected = sorted((code_index, item.offset, item.symbol) for item in bindings)
            if sorted(fixups) != expected or set(externals[1:]) != {item.symbol for item in bindings}:
                raise ValueError("OMF external sites/symbols differ from declarations")
            for item in bindings:
                if item.offset+4 > length or code[item.offset:item.offset+4] != bytes(4):
                    raise ValueError("Unsupported external operand bounds/addend")
        return bytes(code)
    except (IndexError, UnicodeDecodeError) as error:
        raise ValueError("Malformed OMF index or name") from error
