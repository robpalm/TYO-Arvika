# Historical restoration tools

These tools preserve and reproduce the 1988 reference. They are **not** part of the ordinary vasm/vlink build of the 2026 demo. They never assemble the modern `src/` into a fixed-address image or overwrite `build/TYO-Arvika-2026`.

## Requirements

- Python 3 (standard library only).
- IRA on `PATH` for disassembly; the supplied IRA listing and configuration can be used without running IRA again.
- `vasmm68k_mot` on `PATH` for reference assembly, or set `VASM` / pass `--vasm /absolute/path/to/vasmm68k_mot` to the assembly scripts.
- On macOS, the `.command` wrappers can be run from Finder or a terminal. They use a login Zsh shell and locate the project root automatically. If necessary, run `chmod +x tools/*.command` after extracting the archive.

## 1. Recover the original memory image

From the project root:

```sh
python3 tools/unpack.py original/TYO-Arvika-1988 analysis/TYO-Arvika-1988.bin
```

Or use `unpack-original.command`. The decoder verifies the SABB checksum; the known image contains 176,128 bytes and begins at `$40000`.

SHA-256: `977a0a0c1a71da014065722f8329110695e1889171f6912aab6464f3f436513d`.

## 2. Disassemble (optional)

The original IRA listing and configuration are included. To regenerate the listing, run `disassemble-original.command`, or:

```sh
cd analysis
ira -M68000 -BINARY -CONFIG -A TYO-Arvika-1988.bin TYO-Arvika-1988.s
cd ..
```

This overwrites the existing IRA listing; keep a copy if you have edited it.

## 3. Recreate modern assets and previews

```sh
python3 tools/extract-assets.py
python3 tools/export-assets.py
```

`extract-assets.py` checks the reference image SHA-256 and reconstructs the five modern build assets by address. It will verify existing identical files and refuse to overwrite differing files. The original complete 32,768-byte scrolltext region is retained, including the wrap marker and trailing data. The older raw regions are not needed by the modern build.

`export-assets.py` writes grayscale PNG previews of the three individual logo planes, the combined logo, the three font planes and combined font atlas to `assets/preview/`. On macOS, `export-assets.command` also opens the preview directory in Finder. The PNGs are for inspection only; the assembly reads the binary planes.

## 4. Restore the fixed-address v0.3 source

```sh
python3 tools/restore-source.py analysis/TYO-Arvika-1988.s build/restored-original
```

Or use `restore-source.command`. The script assembles the IRA listing, checks the SHA-256 against `restore-layout.json`, extracts the historical assets, restores the manually reviewed assembly files and assembles them again. It publishes the generated `src/` and `assets/` only if all bytes match. It refuses to overwrite an existing destination source or assets directory. To repeat the restoration, move the previous generated directory aside or use a new destination with the Python script.

The JSON recipe includes the old source and the ranges for historical assets such as `prefix.bin`, `workspace-and-data.bin`, `graphics-gap.bin`, `font-region.bin` and `samples-and-tail.bin`. Those files are regenerated in the historical output, so separate copies are no longer required in the modern `assets/` directory.

## 5. Verify or repack the historical reference

After restoring the reference to the standard `build/restored-original` location:

```sh
python3 tools/build_restored.py
python3 tools/build_restored.py --pack
```

The first command (also `verify-binary.command`) assembles the fixed-address reference and compares it against the original image, producing `build/restored-original/reference.bin` only on a byte-for-byte match. The second command (also `pack-executable.command`) additionally uses `repack.py` to produce `build/restored-original/TYO-Arvika-1988-repacked`. The SABB compressed stream is independently decoded and verified; it need not be byte-identical to the original compressed file. `repack.py` also rejects a larger packed executable to guard against known memory-overlap risks. The historical executable is not a replacement for the modern version.

All generated reference files are below `build/` and are excluded from Git. Normal builds use `.vscode/tasks.json` or the command-line vasm/vlink instructions in the [main README](../README.md).
