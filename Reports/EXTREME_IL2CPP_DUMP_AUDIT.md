# Extreme IL2CPP Dump Audit (`Làng Sói-5.40.1196.ipa`)

- **Baseline Commit:** `02ee0e03bc357a44bdca6a3b65daf01ad3199f55` (Branch: `main`)
- **Original IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa`
- **Bundle ID / Version:** `com.Heallios.WerewolvesVoiceOnline` / `5.40.1196` (`CFBundleVersion = 54001196`)

## 1. Independent Binary & Metadata Verification

| Artifact | Size (bytes) | SHA-256 | Architecture / UUID / Encryption |
|---|---:|---|---|
| `Payload/LngSi.app/LngSi` | `7,676,144` | `16050c1b75504fcd99323b18710f581ad22ce050d367b1d9eeea82340bdb73ba` | ARM64 (`0x100000c`), UUID `5475113E-D685-34EF-BFDB-6F8C34D00098`, `cryptid=0` |
| `Payload/.../UnityFramework` | `162,295,888` | `550d98de45619c72888a167a4ef3ccdfafb03eac79e9942372cb7adeff62e9b9` | ARM64 (`0x100000c`), UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, `cryptid=0` |
| `Payload/.../global-metadata.dat` | `23,747,868` | `e6afa254b83ee61d5dfd264a26afb28f330fff58297cfa710563339b8e5759ee` | Magic `0xFAB11BAF`, Metadata Version `31` |

## 2. Tools Executed & Availability

- **`Perfare/Il2CppDumper v6.7.46` (Executed, ExitCode `0`):**
  - `CodeRegistration = 0x88E0218`, `MetadataRegistration = 0x8B89D48`
  - Outputs in `dump/tool_based_il2cpp/`: `dump.cs`, `script.json` (`347,179` `ScriptMethod`s), `il2cpp.h`, `stringliteral.json`, `DummyDll/`, `il2cppdumper.log`.
- **`Tools/extract_il2cpp_mappings.py` (Executed, ExitCode `0`):**
  - `28,646` TypeDefinitions, `116,557` FieldDefinitions, `193,119` MethodDefinitions, `904` target method rows (`0` `0xffffffff` tokens, `0` unresolved concrete methods).
- **`otool` / `nm` / `llvm-objdump` / `llvm-readobj` / `Ghidra` / `IDA`:** Not installed on Windows host (`shutil.which` returned `None`); Mach-O segments and ARM64 prologues verified via Python scripts.
