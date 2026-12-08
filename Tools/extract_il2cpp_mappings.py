#!/usr/bin/env python3
"""
Reproducible IL2CPP v31 metadata & mapping extractor for Lang Soi 5.40.1196.
Reads global-metadata.dat and UnityFramework directly from the original IPA
and cross-references Perfare/Il2CppDumper v6.7.46 artifacts (dump.cs, script.json)
without inventing RVAs or substituting metadata tokens for native addresses.
"""

import csv
import json
import os
import re
import struct
import uuid
import zipfile
from collections import Counter

IPA_PATH = r"C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa"
ROOT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DUMP_DIR = os.path.join(ROOT_DIR, "dump")
TOOL_DUMP_DIR = os.path.join(DUMP_DIR, "tool_based_il2cpp")

STRING_OFFSET = 0x001346A8
METHODS_OFFSET = 0x004F8AE8
METHODS_SIZE = 6952284
FIELDS_OFFSET = 0x00FA6B08
FIELDS_SIZE = 1398684
TYPES_OFFSET = 0x0126B438
TYPES_SIZE = 2520848

METHOD_ATTR_ABSTRACT = 0x0400
METHOD_ATTR_PINVOKE_IMPL = 0x2000
METHOD_IMPL_INTERNAL_CALL = 0x1000
METHOD_IMPL_RUNTIME = 0x0003
TYPE_ATTR_INTERFACE = 0x0020

TARGET_CLASSES = {
    ("UnityEngine", "Object"),
    ("", "RealTimeManagerPortal"),
    ("", "InGameDataAdmin"),
    ("", "MatchingData"),
    ("", "DataAdmin"),
    ("", "PlayerController"),
    ("", "PlayerData"),
    ("Helios.Ads", "AdsManager"),
    ("", "HomeController"),
    ("ServerGamePlay.Hubs.Game.Model.Transfer", "PlayerPublic"),
    ("ServerGamePlay.Hubs.Game.Model.Transfer", "PlayerPrivate"),
    ("ServerGamePlay.Hubs.Game.Model.Transfer", "PlayerWerewolf"),
    ("ServerGamePlay.Hubs.Game.Model.Transfer", "WerewolfLinkedRevealData"),
}


def get_str(data: bytes, idx: int) -> str:
    if idx < 0:
        return ""
    start = STRING_OFFSET + idx
    end = data.find(b"\x00", start)
    if end < 0:
        return ""
    return data[start:end].decode("utf-8", errors="replace")


def read_macho_info(uf_bytes: bytes):
    magic, cputype, _, _, ncmds, _, _, _ = struct.unpack("<IIIIIIII", uf_bytes[:32])
    off = 32
    bin_uuid = "UNKNOWN"
    cryptid = -1
    il2cpp_syms = []
    for _ in range(ncmds):
        cmd, cmdsize = struct.unpack("<II", uf_bytes[off : off + 8])
        if cmd == 0x1B:
            bin_uuid = str(uuid.UUID(bytes=uf_bytes[off + 8 : off + 24])).upper()
        elif cmd == 0x2C:
            _, _, cryptid, _ = struct.unpack("<IIII", uf_bytes[off + 8 : off + 24])
        elif cmd == 0x02:
            _, _, stroff, strsize = struct.unpack("<IIII", uf_bytes[off + 8 : off + 24])
            raw_str = uf_bytes[stroff : stroff + strsize]
            il2cpp_syms = sorted(
                s.decode("ascii", errors="ignore")
                for s in raw_str.split(b"\x00")
                if b"il2cpp_" in s
            )
        off += cmdsize
    return {
        "magic": f"0x{magic:08x}",
        "cputype": f"0x{cputype:x}",
        "uuid": bin_uuid,
        "cryptid": cryptid,
        "il2cpp_export_count": len(il2cpp_syms),
        "il2cpp_syms": il2cpp_syms,
    }


def load_tool_dump_index():
    dump_cs_path = os.path.join(TOOL_DUMP_DIR, "dump.cs")
    script_json_path = os.path.join(TOOL_DUMP_DIR, "script.json")
    type_methods = {}
    sm_by_prefix = {}

    if os.path.exists(dump_cs_path):
        with open(dump_cs_path, "r", encoding="utf-8", errors="replace") as f:
            dump_text = f.read()
        pattern = re.compile(
            r"// Namespace: ([^\r\n]*)\r?\n(.*?TypeDefIndex: (\d+).*?)(?=\r?\n// Namespace: |\Z)",
            re.DOTALL,
        )
        for m in pattern.finditer(dump_text):
            tidx = int(m.group(3))
            block = m.group(2)
            by_name = {}
            in_methods = False
            last_rva = None
            for ln in block.splitlines():
                s = ln.strip()
                if s == "// Methods":
                    in_methods = True
                    continue
                if not in_methods:
                    continue
                if s.startswith("// RVA:"):
                    rm = re.search(r"RVA:\s*(0x[0-9A-Fa-f]+|-1)", s)
                    last_rva = rm.group(1) if rm else None
                elif s and not s.startswith(("//", "[", "|-")) and "(" in s and "{" in s:
                    before_paren = s.split("(", 1)[0].strip()
                    mname_dump = before_paren.split()[-1]
                    mname_clean = mname_dump if mname_dump.startswith("<") else mname_dump.split("<", 1)[0]
                    by_name.setdefault(mname_clean, []).append(last_rva or "-1")
                    last_rva = None
            type_methods[tidx] = by_name

    if os.path.exists(script_json_path):
        with open(script_json_path, "r", encoding="utf-8") as f:
            script = json.load(f)
        for sm in script.get("ScriptMethod", []):
            nm = sm.get("Name", "")
            if "$$" in nm:
                cls, meth = nm.split("$$", 1)
                sm_by_prefix.setdefault((cls, meth), []).append(sm.get("Address", 0))

    return type_methods, sm_by_prefix


def main():
    os.makedirs(DUMP_DIR, exist_ok=True)
    with zipfile.ZipFile(IPA_PATH, "r") as z:
        meta = z.read("Payload/LngSi.app/Data/Managed/Metadata/global-metadata.dat")
        uf = z.read("Payload/LngSi.app/Frameworks/UnityFramework.framework/UnityFramework")

    meta_magic, meta_ver = struct.unpack("<II", meta[:8])
    uf_info = read_macho_info(uf)
    tool_dump_methods, sm_by_prefix = load_tool_dump_index()

    t_count = TYPES_SIZE // 88
    types_rows = []
    fields_rows = []
    methods_rows = []
    mappings_rows = []
    unresolved_rows = []

    for ti in range(t_count):
        off = TYPES_OFFSET + ti * 88
        vals = struct.unpack("<16i8H", meta[off : off + 80])
        ni, nsi, _, _, parent_idx, _, gen_idx, tflags = vals[0:8]
        f_start, m_start = vals[8], vals[9]
        m_cnt, _, f_cnt, _ = vals[16:20]
        ns = get_str(meta, nsi)
        nm = get_str(meta, ni)
        full = f"{ns}.{nm}" if ns else nm
        tok = struct.unpack("<I", meta[off + 80 : off + 84])[0]
        types_rows.append([ti, ns, nm, parent_idx, f_start, f_cnt, m_start, m_cnt, f"0x{tok:08x}"])

        if f_start >= 0 and f_cnt > 0:
            for j in range(f_cnt):
                fi = f_start + j
                fo = FIELDS_OFFSET + fi * 12
                fni, fti, ftok = struct.unpack("<iiI", meta[fo : fo + 12])
                fname = get_str(meta, fni)
                fields_rows.append([fi, ti, full, fname, fti, f"0x{ftok:08x}"])

        if m_start >= 0 and m_cnt > 0:
            is_target = (ns, nm) in TARGET_CLASSES
            is_interface = bool(tflags & TYPE_ATTR_INTERFACE)
            name_counts = {}
            class_methods = []
            for j in range(m_cnt):
                mi = m_start + j
                mo = METHODS_OFFSET + mi * 36
                # Metadata v31: 6 int32s (nameIndex, declaringType, returnType, returnParameterToken, parameterStart, genericContainerIndex), uint32 token, 4 uint16s (flags, iflags, slot, parameterCount)
                mni, decl, ret, ret_tok, pstart, mgen, mtok, mflags, miflags, slot, pcnt = struct.unpack(
                    "<iiiiiiIHHHH", meta[mo : mo + 36]
                )
                mname = get_str(meta, mni)
                is_gen = mgen >= 0
                is_virt = (slot != 0xFFFF)
                methods_rows.append(
                    [mi, ti, full, mname, ret, pcnt, is_gen, mgen, is_virt, slot, f"0x{mtok:08x}"]
                )
                if is_target:
                    name_counts[mname] = name_counts.get(mname, 0) + 1
                    class_methods.append((mi, mname, pcnt, is_gen, mtok, mflags, miflags))

            if is_target:
                dump_by_name = tool_dump_methods.get(ti, {})
                consumed = Counter()
                for mi, mname, pcnt, is_gen, mtok, mflags, miflags in class_methods:
                    ambig = name_counts[mname] > 1
                    idx_for_name = consumed[mname]
                    consumed[mname] += 1
                    rva_list = dump_by_name.get(mname, [])
                    rva_str = rva_list[idx_for_name] if idx_for_name < len(rva_list) else "-1"
                    has_rva = rva_str not in ("-1", "0x0", "", None)

                    is_abstract = bool(mflags & METHOD_ATTR_ABSTRACT) or is_interface
                    is_pinvoke = bool(mflags & METHOD_ATTR_PINVOKE_IMPL)
                    is_icall = bool(miflags & METHOD_IMPL_INTERNAL_CALL)
                    is_runtime = (miflags & 0x0003) == METHOD_IMPL_RUNTIME

                    if is_abstract:
                        category = "ABSTRACT"
                    elif is_pinvoke or is_icall:
                        category = "EXTERNAL"
                    elif is_gen and not has_rva:
                        category = "GENERIC_SHARED" if (full, mname) in sm_by_prefix else "NO_NATIVE_BODY"
                    elif has_rva:
                        category = "RESOLVED"
                    elif is_runtime:
                        category = "NO_NATIVE_BODY"
                    else:
                        category = "UNRESOLVED"

                    runtime_res = (
                        "REQUIRES_OVERLOAD_DISAMBIGUATION"
                        if (ambig and mname in ("FindObjectOfType", "FindObjectsOfType"))
                        else "DYNAMIC_IL2CPP_C_API"
                    )
                    mappings_rows.append(
                        [
                            full,
                            mname,
                            mi,
                            f"0x{mtok:08x}",
                            pcnt,
                            is_gen,
                            ambig,
                            runtime_res,
                            rva_str if has_rva else category,
                        ]
                    )
                    if category == "UNRESOLVED":
                        unresolved_rows.append(
                            [full, mname, f"0x{mtok:08x}", category, "Missing native RVA in Il2CppDumper output"]
                        )

    for fname, header, rows in [
        ("il2cpp_types.csv", ["type_index", "namespace", "name", "parent_index", "field_start", "field_count", "method_start", "method_count", "token"], types_rows),
        ("il2cpp_fields.csv", ["field_index", "declaring_type_index", "declaring_type", "field_name", "type_index", "token"], fields_rows),
        ("il2cpp_methods.csv", ["method_index", "declaring_type_index", "declaring_type", "method_name", "return_type_index", "param_count", "is_generic", "generic_container_index", "is_virtual", "vtable_slot", "token"], methods_rows),
        ("il2cpp_method_mappings.csv", ["declaring_type", "method_name", "method_index", "metadata_token", "param_count", "is_generic", "has_overloads", "runtime_resolution", "native_rva"], mappings_rows),
        ("il2cpp_unresolved.csv", ["declaring_type", "method_name", "metadata_token", "reason", "notes"], unresolved_rows),
    ]:
        with open(os.path.join(DUMP_DIR, fname), "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow(header)
            w.writerows(rows)

    print(
        f"EXTRACTED meta_magic=0x{meta_magic:08x} meta_ver={meta_ver} uf_uuid={uf_info['uuid']} "
        f"cryptid={uf_info['cryptid']} types={len(types_rows)} fields={len(fields_rows)} "
        f"methods={len(methods_rows)} target_mappings={len(mappings_rows)} unresolved={len(unresolved_rows)}"
    )


if __name__ == "__main__":
    main()
