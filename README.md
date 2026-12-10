# TYO — Arvika

**The Young Ones · Amiga · 1988 / 2026**

> An original Amiga demo, recovered from its packed executable and restored as readable Motorola 68000 assembly, 38 years later.

![Platform](https://img.shields.io/badge/platform-Amiga%20OCS-44546a) ![CPU](https://img.shields.io/badge/CPU-Motorola%2068000-44546a) ![Language](https://img.shields.io/badge/language-68k%20assembly-44546a)

## The original — 1988

Arvika is a demo by **The Young Ones (TYO)**, created at Vortex 42's copy-party in Arvika, Sweden. Its moving Copper-driven logo, proportional bitmap scroller and four-channel sampled music are characteristic of the early Amiga demoscene: hardware tricks, compact assembly and a great deal of experimentation.

The original scrolltext is also a contemporary account of the party itself. It describes the journey from Stockholm via Örebro, a crashed source disk, a late-night struggle with a Copper list, overheated equipment, a blown fuse and the increasingly tired programmers taking turns at the keyboard.

As the original text puts it:

> fenzie is fighting with his copperlist, i don't know who's gonna win...

And a little later:

> good news! fenzie won the fight, as always.

### Original credits

The scrolltext credits **Lorien** for the graphics and **The Black Adder** for the font. **Fenzie** is explicitly associated with the Copper work. Vyvyan and Aki the Driver also contribute to the scrolltext, as does a visiting Sensei of Ninjaforce. These are historical credits and appearances, not a reconstructed full assignment of development roles.

The embedded replay identifies the SoundTracker V2.0c lineage associated with Jungle Command. The original music and sample data are preserved; a definitive composer attribution has not been established here.

## The restoration — 2026

The starting point was a 73,068-byte file named `TYO-Arvika.dms`. Despite the extension, it was not a Disk Masher System archive. It was an Amiga HUNK executable containing a SABB-packed program. The original assembly source was no longer available.

The restoration was carried out with the original developer, using IRA, Python, vasm, VS Code and FS-UAE. The central goal was to preserve the original audiovisual experience, not to rewrite the demo using modern graphics algorithms.

### From executable to source

1. Identify the HUNK structure and decode the original SABB stream.
2. Recover the 176,128-byte memory image at `$40000–$6AFFF`, with the demo entry at `$50000`.
3. Disassemble the image with IRA and manually distinguish code, data, tables and assets.
4. Reconstruct the fixed-address reference source and compare its bytes against the original unpacked image.
5. Repack the reference image using the original unpacking code, recalculating the checksum and verifying the result through the decoder.
6. Correct compatibility problems, replace fixed addresses with symbols and remove unused data while retaining the original effects.
7. Convert to a relocatable HUNK executable, allocate display memory dynamically and remove SABB from the normal build.
8. Add controlled exit, restore the operating system and separate CPU-only memory from DMA-visible assets.

The historical reference and the modern source are deliberately different things. Byte identity is a property of the reference restoration, not a requirement for the modern executable.

## What the demo does

### Copper-driven logo

The logo is stored as three 320 × 41 bitplanes, giving eight possible colour indices. The CPU generates a Copper program for each frame. Rather than repeatedly transforming all the pixels, it varies the source-line addresses, fine horizontal scroll and background colour as the raster advances.

| Table | Purpose |
|---|---|
| `line_step_table` | Selects the vertical source-line increments |
| `color_table` | Defines the background shading gradient |
| `horizontal_scroll_table` | Controls fine horizontal shifts through BPLCON1 |
| `movement_table` | Controls the vertical animation and direction changes |

The Copper is a small beam-synchronised processor within Agnus. It reads instructions from Chip RAM and writes hardware registers at selected raster positions. Its three operations are MOVE, WAIT and SKIP.

### Blitter-driven scroller

The font is a three-plane atlas of 320 × 228 pixels, arranged as 10 columns and six rows of 32 × 38 pixel glyphs. The character preparation routine computes the source location and uses the Blitter to copy the three planes into the scrolling buffer. A width table provides proportional character spacing.

The Blitter subsequently shifts the buffer two pixels per operation, twice per main-loop iteration. At a nominal PAL frame rate of 50 Hz this corresponds to 200 pixels per second, assuming one iteration per frame.

Some of the original register values illustrate the technique:

| Register value | Meaning |
|---|---|
| `BLTCON0 = $09F0` | Copy source A to destination D |
| `BLTSIZE = $0A54` | Copy 20 words × 41 lines, one logo plane |
| `BLTAMOD = $0024` | Skip 36 bytes after each four-byte glyph row |
| `BLTSIZE = $0982` | Copy two words × 38 lines, one glyph plane |
| `BLTCON0 = $29F0`, `BLTCON1 = $0002` | Two-pixel shift in descending mode |

### SoundTracker and Paula

The original replay is driven by the vertical-blank interrupt. It reads song orders and pattern data, then programs Paula's four audio channels with sample pointers, lengths, periods and volumes. Paula fetches the PCM samples by DMA, independently of the CPU's graphics loop.

The restoration retains the original replay algorithm. Sample addresses are symbolic, and the sample-initialisation loop is limited to the eight used instruments rather than writing through unused zero-valued pointers.

## Memory architecture

Chip RAM can be accessed by the CPU and the custom-chip DMA engines. Fast RAM is accessible to the CPU but not to OCS graphics and audio DMA. Keeping CPU-only code and data out of Chip RAM when possible reduces contention for the shared memory bus.

```mermaid
flowchart TD
    CPU[Motorola 68000] --> FAST[Fast RAM if available]
    CPU --> CHIP[Chip RAM]
    FAST --- CPUData[CODE / DATA / BSS]
    CHIP --- DMAData[Bitplanes / Copper list / PCM]
    CHIP --- AGNUS[Agnus: DMA, Copper, Blitter]
    AGNUS --> DENISE[Denise: display]
    AGNUS --> PAULA[Paula: audio]
```

The modern executable uses four HUNK sections:

| Section | Contents |
|---|---|
| `CODE` | CPU instructions, including legacy writable replay code |
| `DATA` | Tables, scrolltext, song header, patterns and initialised state |
| `DATA_C` | Blitter source graphics and Paula sample data, explicitly in Chip RAM |
| `BSS` | Zero-initialised CPU-side state |

`CODE`, `DATA` and `BSS` can be loaded into Fast RAM when the system has suitable memory available. The Copper template is CPU-only data; the Copper executes its generated copy in allocated Chip RAM.

### DMA-visible memory budget

| Resource | Bytes |
|---|---:|
| Logo bitplanes | 4,920 |
| Font bitplanes | 27,360 |
| PCM samples | 41,100 |
| Screen buffers | 40,960 |
| Copper buffer | 4,096 |
| **Total** | **118,436 (115.66 KiB)** |

This excludes CPU-only sections, operating-system memory and allocator overhead. The screen and Copper buffers form one `$B000`-byte allocation using `MEMF_CHIP` and `MEMF_CLEAR`.

The original hardcoded addresses `$70000` and `$7A000` have been replaced by dynamically derived pointers. Both high and low words of the bitplane addresses are generated for Copper, so the buffers no longer need to occupy a particular 64 KiB address range.

## Project layout

```text
original/             Preserved original executable
analysis/             Unpacked reference, IRA listing and configuration
assets/               Extracted binary graphics, music and text
  patterns.bin
  music-samples.bin
  logo-planes.bin
  font-planes.bin
  scrolltext-region.bin
src/                  Modern, relocatable source
  main.s              Entry and HUNK section layout
  hardware.i          Hardware registers and library offsets
  demo.s              Main loop and lifecycle
  system.s            OS takeover and restoration
  memory.s            Chip RAM allocation and release
  graphics.s          Logo blits
  graphics-assets.s   DMA-visible graphics resources
  copper.s            Dynamic Copper program generation
  copper-data.s       Copper templates
  tables.s            Animation tables
  scrolltext.s        Glyph extraction and scrolling
  character-widths.s  Proportional character widths
  music.s             SoundTracker replay
  music-song.s        Original song header
  music-assets.s      Pattern data
  music-samples.s     PCM samples
  music-state.s       Initialised replay state
  music-bss.s         Runtime replay state
  variables.s         Runtime graphics and system state
  tail.s              Original scrolltext
tools/               Historical restoration and asset tools
build/               Generated executable (not source)
```

## Building and running

### Requirements

- vasm, Motorola syntax frontend (`vasmm68k_mot`)
- FS-UAE and appropriate legally obtained Kickstart ROMs for emulator testing
- VS Code (optional)
- Python 3 and IRA for the historical restoration tools only

From the project root:

```sh
mkdir -p build
vasmm68k_mot -m68000 -Fhunkexe -kick1hunks -no-opt \
  -o build/TYO-Arvika-2026 src/main.s
```

The result is a standalone Amiga HUNK executable; neither vlink nor the original packer is needed for this single-assembly-unit build. The five binary assets listed above must already be present in `assets/`. Do not replace them with the older, untrimmed reference assets.

### VS Code and FS-UAE

The project uses the `Amiga: Build` task and the following launch configurations:

- `FS-UAE / 2026 / A500 / KS1.3`
- `FS-UAE / 2026 / A1000 / KS1.2`

The configurations refer to local settings `amiga-assembly.binDir`, `amiga.fsUaeBin` and `amiga.kickstartsDir`. Adjust these to match your installation. The tested project workflow mounts the executable directly using FS-UAE's executable-as-floppy facility. On an AmigaOS CLI, the program may instead be launched as an executable from an accessible volume.

Press the **left mouse button** to exit. The demo waits for the Blitter, stops replay, restores the interrupt vector and display state, releases the allocated memory, closes graphics.library and returns to its caller.

## Preserving the original

Keep the original file unchanged, independently of the modern build. Its supplied binary has the following fingerprint:

```text
Size:    73068 bytes
SHA-256: bfe4d2938613f3d33cc8e008c458f37ce53382a1f6781255729d329a3f60680e
```

The local preservation workflow uses `original/TYO-Arvika-1988` and the matching `analysis/TYO-Arvika-1988.*` files. The historical tools can be used independently of the modern build:

| Tool | Purpose |
|---|---|
| `unpack.py` | Extract and verify the original SABB image |
| `repack.py` | Build and verify a historical packed reference executable |
| `restore-source.py` | Reproduce the fixed-address v0.3 source and assets |
| `restore-layout.json` | Manually reviewed restoration recipe |
| `export-assets.py` | Preview extracted graphics as PNG images |
| `*.command` | macOS Finder/terminal wrappers for the historical workflow |

For example, to recreate the reference source without overwriting the modern version:

```sh
python3 tools/restore-source.py analysis/TYO-Arvika-1988.s build/restored-original
```

The restoration recipe is tied to the verified IRA listing. It is not a general-purpose automatic decompiler. Historical repacking and byte comparisons are intentionally excluded from the modern build.

## Version history

| Version | Milestone |
|---|---|
| 1988 | Original party demo by The Young Ones |
| v0.1–0.2 | Initial binary investigation, unpacking and reconstruction experiments |
| v0.3 | Structured fixed-address reference, checked against the original image |
| v0.4 | Replace hardcoded graphics.library base with the opened library pointer; compatibility fixes |
| v0.5 | Clean unused data; extract and symbolically address graphics and samples |
| v0.6 | Relocatable executable, dynamic Chip RAM and direct HUNK build |
| v0.7 | Left-mouse-button exit, replay shutdown and OS restoration |
| v0.8 | Separate memory sections and purpose-oriented source comments |
| v1.0 candidate | Consolidated historical and technical documentation; working v0.8 code retained |

## Compatibility and release status

The original executable was successfully launched in FS-UAE. The developer confirmed the restored v0.4 compatibility fix on A500/Kickstart 1.3 and subsequently reported that v0.6, v0.7 and v0.8 worked. Detailed per-configuration test results were not recorded for every revision.

The modern source is intended for classic 68000/OCS operation. Before declaring wider compatibility, test A1000/KS1.2, A500/KS1.3 with and without Fast RAM, repeated CLI launch/exit, and real hardware where available. Later 68010+ systems need particular attention to VBR relocation; 68020+ cache behaviour and timing are not yet validated. The legacy replay contains self-modifying code. Workbench startup messages are not implemented, audio.device channels are not reserved, and Copper updates are single-buffered. This is still a classic direct-hardware demo, not a fully multitasking-safe application.

No new emulator test or source changes accompany this README. It documents the developer-confirmed working v0.8 baseline as a v1.0 candidate, not an independently certified cross-model release.

## Further reading

- [Amiga Hardware Reference Manual](https://amigadev.elowar.com/read/ADCD_2.1/Hardware_Manual_guide/node0000.html)
- [vasm documentation](https://sun.hasenbraten.de/vasm/)
- [IRA disassembler](https://github.com/AgileEhsan/ira-m68k-reassembler)
- [FS-UAE](https://fs-uae.net/)

## Acknowledgements and preservation note

Original demo, graphics, music and historical scrolltext belong to their respective creators. Restoration and documentation were developed in collaboration with the original developer, with assistance from ChatGPT in 2026. No new licence is asserted here; obtain the relevant permissions before redistributing assets or applying a licence to the historical work.

---

*From a Copper list at a Swedish copy-party in 1988 to readable, relocatable 68000 assembly in 2026. The hardware is the same. The tools are different. The demo lives on.*
