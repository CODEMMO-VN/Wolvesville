#!/usr/bin/env python3
"""
Reproducible IL2CPP v31 metadata & mapping extractor for Lang Soi 5.40.1196.
Reads global-metadata.dat and UnityFramework directly from the original IPA
without inventing RVAs or substituting metadata tokens for native addresses.
"""

import csv
import os
import struct
import uuid
import zipfile

IPA_PATH = r"C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa"
ROOT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DUMP_DIR = os.path.join(ROOT_DIR, "dump")

STRING_OFFSET = 0x001346A8
METHODS_OFFSET = 0x004F8AE8
METHODS_SIZE = 6952284
FIELDS_OFFSET = 0x00FA6B08
FIELDS_SIZE = 1398684
TYPES_OFFSET = 0x0126B438
TYPES_SIZE = 2520848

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


def main():
    os.makedirs(DUMP_DIR, exist_ok=True)
    with zipfile.ZipFile(IPA_PATH, "r") as z:
        meta = z.read("Payload/LngSi.app/Data/Managed/Metadata/global-metadata.dat")
        uf = z.read("Payload/LngSi.app/Frameworks/UnityFramework.framework/UnityFramework")

    meta_magic, meta_ver = struct.unpack("<II", meta[:8])
    uf_info = read_macho_info(uf)

    t_count = TYPES_SIZE // 88
    type_names = {}

    types_rows = []
    fields_rows = []
    methods_rows = []
    mappings_rows = []
    unresolved_rows = []

    for ti in range(t_count):
        off = TYPES_OFFSET + ti * 88
        vals = struct.unpack("<16i8H", meta[off : off + 80])
        ni, nsi, _, _, parent_idx, _, gen_idx, flags = vals[0:8]
        f_start, m_start = vals[8], vals[9]
        m_cnt, _, f_cnt, _ = vals[16:20]
        ns = get_str(meta, nsi)
        nm = get_str(meta, ni)
        full = f"{ns}.{nm}" if ns else nm
        type_names[ti] = (ns, nm, full)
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
            name_counts = {}
            class_methods = []
            for j in range(m_cnt):
                mi = m_start + j
                mo = METHODS_OFFSET + mi * 36
                mni, decl, ret, pstart, mgen, mtok, mflags, miflags, slot, pcnt = struct.unpack(
                    "<iiiiiIHHHH", meta[mo : mo + 32]
                )
                mname = get_str(meta, mni)
                is_gen = mgen >= 0
                is_virt = (slot != 0xFFFF)
                methods_rows.append(
                    [mi, ti, full, mname, ret, pcnt, is_gen, mgen, is_virt, slot, f"0x{mtok:08x}"]
                )
                if is_target:
                    name_counts[mname] = name_counts.get(mname, 0) + 1
                    class_methods.append((mi, mname, pcnt, is_gen, mtok))

            if is_target:
                for mi, mname, pcnt, is_gen, mtok in class_methods:
                    ambig = name_counts[mname] > 1
                    mappings_rows.append(
                        [
                            full,
                            mname,
                            mi,
                            f"0x{mtok:08x}",
                            pcnt,
                            is_gen,
                            ambig,
                            "DYNAMIC_IL2CPP_C_API" if not ambig else "REQUIRES_OVERLOAD_DISAMBIGUATION",
                            "UNRESOLVED_STATIC_CODE_REGISTRATION",
                        ]
                    )
                    unresolved_rows.append(
                        [
                            full,
                            mname,
                            f"0x{mtok:08x}",
                            "AMBIGUOUS_OVERLOAD" if (ambig and mname in ("FindObjectOfType", "FindObjectsOfType")) else "NO_STATIC_RVA",
                            "Dynamic il2cpp_class_get_methods disambiguates by !is_generic && param==System.Type"
                            if (ambig and mname in ("FindObjectOfType", "FindObjectsOfType"))
                            else "Managed method RVA requires Il2CppCodeRegistration table extraction; runtime uses il2cpp_runtime_invoke",
                        ]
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
