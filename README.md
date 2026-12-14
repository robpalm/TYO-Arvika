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

The restoration was carried out with the original developer, using IRA, Python, vasm, vlink, VS Code, FS-UAE and Copperline. The central goal was to preserve the original audiovisual experience, not to rewrite the demo using modern graphics algorithms.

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
.vscode/              Shared build and launch configuration
  settings.json       Project-specific names and directories
  tasks.json          Generic build, clean and ADF tasks
  launch.json         Generic emulator and debug profiles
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
build/               Generated object, executable and ADF files (not source)
```

## Building and running

### Requirements

- vasm (Motorola syntax frontend, `vasmm68k_mot`) and vlink, both available on `PATH`.
- FS-UAE and/or Copperline for emulator testing.
- Legally obtained Kickstart ROM images; Copperline's A1000 bootstrap workflow also needs a bootstrap ROM and Kickstart disk image.
- VS Code (optional); the Amiga Assembly extension is recommended for editing and integrated debugging, but is not required for normal builds or runs.
- Python 3 and IRA for the historical restoration tools only.

On macOS, for example, add the directory containing your assembler and linker to `~/.zprofile` (adjust to your own installation):

```sh
export PATH="$HOME/Developer/amiga/tools/bin:$PATH"
```

Start a new login shell (`exec zsh -l`) and verify that `command -v vasmm68k_mot` and `command -v vlink` return paths. Restart VS Code completely if it was already running.

### Command-line build

From the project root:

```sh
mkdir -p build
vasmm68k_mot -m68000 -Fhunk -linedebug -no-opt \
  -o build/TYO-Arvika-2026.o src/main.s
vlink -bamigahunk -Bstatic -kick1 \
  -o build/TYO-Arvika-2026 build/TYO-Arvika-2026.o
```

The assembler produces a relocatable HUNK object; vlink produces the executable. `-linedebug` retains source-line information for debugging, `-no-opt` preserves instruction choices, and `-kick1` targets older HUNK loader compatibility. The five binary assets listed above must already be present in `assets/`. Neither SABB nor the historical reference build is needed.

### VS Code configuration

The project uses the same generic tasks and launch profiles as the other restored demos. Project names and directories are isolated in `.vscode/settings.json`; emulator and firmware locations are stored in the user's global VS Code settings. No personal absolute paths need to be committed to the repository.

Example project settings:

```jsonc
{
    "amiga.originalName": "TYO-Arvika-1988",
    "amiga.refinedName": "TYO-Arvika-2026",
    "amiga.originalDir": "original",
    "amiga.sourceDir": "src",
    "amiga.buildDir": "build",
    "amiga.entryFile": "main.s",
    "amiga-assembly.buildDir": "build"
}
```

The last setting is for Amiga Assembly itself; generic tasks use `amiga.buildDir` instead. Keep both aligned if using the extension.

Example **global user settings** for a macOS installation (replace `/absolute/path/to/amiga` and firmware filenames as needed):

```jsonc
{
    "amiga.baseDir": "/absolute/path/to/amiga",
    "amiga.copperlineBin": "emulators/Copperline.app/Contents/MacOS/copperline",
    "amiga.copperlineCtl": "emulators/Copperline.app/Contents/MacOS/copperline-ctl",
    "amiga.fsUaeBin": "emulators/FS-UAE.app/Contents/MacOS/fs-uae",
    "amiga.bootstrapRom": "firmwares/amiga-boot-a1000.rom",
    "amiga.kickstart1.2": "firmwares/kick33180.A500",
    "amiga.kickstart1.3": "firmwares/kick34005.A500",
    "amiga.kickstartDisk1.2": "firmwares/kickdisks/kickstart-1.2.adf"
}
```

Paths other than `amiga.baseDir` are relative to that directory. Tasks and launches join settings explicitly, avoiding nested variable substitution. Firmware is not part of this project.

### Build tasks

| Task | Purpose |
|---|---|
| `Amiga: Prepare` | Create the configured build directory |
| `Amiga: Assemble` | Assemble the entry source into a HUNK object, with a vasm problem matcher |
| `Amiga: Build` | Assemble and link; default build task (`Cmd+Shift+B` on macOS) |
| `Amiga: Clean` | Remove the generated object and executable |
| `Amiga: ADF Original` | Wrap the preserved original executable in a bootable ADF without rebuilding it |
| `Amiga: ADF Refined` | Build and wrap the modern executable in a bootable ADF |

ADF generation uses Copperline's `copperline-ctl exe2adf` tool. For example, after building:

```sh
copperline-ctl exe2adf build/TYO-Arvika-2026 --boot \
  --out build/TYO-Arvika-2026.adf
```

Here `copperline-ctl` must be on PATH or invoked using its full path. The VS Code tasks use the configured tool location. Generated ADFs contain the demo, not Kickstart. They are separate from the permanent firmware disks and can be regenerated as needed. The current Clean task removes the object and executable only; generated ADFs may be deleted separately.

### Launch profiles

| Emulator | Version | Machine | Kickstart | Start method |
|---|---|---|---|---|
| FS-UAE | Original | A1000 | 1.2 | Executable as floppy |
| FS-UAE | Refined | A1000 | 1.2 | Executable as floppy |
| FS-UAE | Refined | A500 | 1.3 | Executable as floppy |
| Copperline | Original | A1000 | 1.2 | Bootstrap + Kickstart disk + demo ADF |
| Copperline | Refined | A1000 | 1.2 | Bootstrap + Kickstart disk + demo ADF |
| Copperline | Refined | A500 | 1.3 | Bootable demo ADF (PAL) |
| Copperline | Refined | A500 | 1.3 | Amiga Assembly debug adapter |

The profile naming convention is `Emulator / Original or Refined / Machine / KS version [/ Debug]`. Refined runs build automatically through `preLaunchTask`; ADF runs use the corresponding ADF task. Original runs never assemble or modify the preserved executable.

Normal runs use the separately installed emulators and generic `node-terminal` launch profiles. The optional `amiga-assembly` debug profile uses `emulatorBin` and `copperlineAdapter` to locate Copperline and `copperline-ctl`, and points to the linked executable with line-debug information. The debug profile is a separate workflow, not a prerequisite for building or testing. Its successful operation has not yet been confirmed in the latest configuration.

For Copperline A1000 profiles, select 512 KiB Chip RAM (`--chip 512K`). After the bootstrap loads Kickstart and the Workbench disk prompt appears, press `Cmd+D` to select the next disk in the playlist. The initial bootstrap delay is normal. The preserved Arvika executable currently fails in this Copperline configuration; the refined version works.

### Copperline: use ADF boot for normal runs

Testing Copperline 1.2, 1.3 and 1.4 revealed a reproducible difference between direct executable launch and floppy boot. On an A500 with Kickstart 1.3 and PAL selected, `--run` produces faster music (estimated around 20%), a brighter sound and less smooth animation than FS-UAE. Booting the same linked executable from an ADF generated by `exe2adf` produces the expected music and graphics, as confirmed by the developer.

The performance overlay during the affected direct run reported approximately 49–50 fps, normal emulation speed and no audio buffer underruns or slips. The underlying cause is not established; the observations do not prove an emulator defect or a fault in the demo.

The preferred normal Copperline A500 profile therefore boots the ADF instead of using `--run`:

```jsonc
{
    "name": "Copperline / Refined / A500 / KS1.3",
    "type": "node-terminal",
    "request": "launch",
    "command": "\"${config:amiga.baseDir}/${config:amiga.copperlineBin}\" --factory --model A500 --video PAL --floppy-speed 0 \"${config:amiga.baseDir}/${config:amiga.kickstart1.3}\" \"${workspaceFolder}/${config:amiga.buildDir}/${config:amiga.refinedName}.adf\"",
    "preLaunchTask": "Amiga: ADF Refined"
}
```

`--floppy-speed 0` is an optional attempt to shorten loading time; remove it if disk timing causes problems. Correct ADF playback was confirmed before this optional acceleration was tested. Direct launch remains useful for reproducing the observed discrepancy and for debugging, but should not be the reference for audiovisual timing until the discrepancy is understood.

Copperline is used for development and hardware analysis; FS-UAE provides a second emulation engine for compatibility checks. Neither replaces testing on real hardware.

Press the **left mouse button** to exit the refined demo. It waits for the Blitter, stops replay, restores the interrupt vector and display state, releases allocated memory, closes graphics.library and returns to its caller.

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
| v1.0 candidate | Consolidated documentation, generic vasm/vlink build and shared emulator launch profiles; working v0.8 demo code retained |

## Compatibility and release status

The original executable was successfully launched in FS-UAE. The developer confirmed the restored v0.4 compatibility fix on A500/Kickstart 1.3 and subsequently reported that v0.6, v0.7 and v0.8 worked. The newer generic vasm/vlink build was also confirmed working.

| Configuration | Reported result |
|---|---|
| FS-UAE, original, A1000/KS1.2 | Works |
| FS-UAE, refined | Reference for expected audiovisual behaviour |
| Copperline, original, A1000/KS1.2, 512 KiB | Software error |
| Copperline, refined, A1000/KS1.2, 512 KiB | Works |
| Copperline 1.4, refined, A500/KS1.3, direct launch | Runs, but audiovisual timing/character differs |
| Copperline 1.4, refined, A500/KS1.3, ADF boot | Works; matches expected sound and graphics |
| Integrated Copperline debug | Adapter path correction proposed; final retest not recorded |

Detailed per-configuration results are not available for every earlier revision.

The modern source is intended for classic 68000/OCS operation. Before declaring wider compatibility, test A1000/KS1.2, A500/KS1.3 with and without Fast RAM, repeated CLI launch/exit, and real hardware where available. Later 68010+ systems need particular attention to VBR relocation; 68020+ cache behaviour and timing are not yet validated. The legacy replay contains self-modifying code. Workbench startup messages are not implemented, audio.device channels are not reserved, and Copper updates are single-buffered. This is still a classic direct-hardware demo, not a fully multitasking-safe application.

This README documents the developer-confirmed working v0.8 baseline and subsequent build and emulator configuration changes. No demo source changes or new emulator tests accompany this documentation update. The latest local VS Code files were not supplied for inspection; the configuration descriptions reflect the agreed setup and reported tests, not an audit of those local files.

## Further reading

- [Amiga Hardware Reference Manual](https://amigadev.elowar.com/read/ADCD_2.1/Hardware_Manual_guide/node0000.html)
- [vasm documentation](https://sun.hasenbraten.de/vasm/)
- [IRA disassembler](https://github.com/AgileEhsan/ira-m68k-reassembler)
- [FS-UAE](https://fs-uae.net/)
- [Copperline](https://copperline.dev/)
- [Amiga Assembly for VS Code](https://github.com/prb28/vscode-amiga-assembly)
- [vlink](https://sun.hasenbraten.de/vlink/)

## Acknowledgements and preservation note

Original demo, graphics, music and historical scrolltext belong to their respective creators. Restoration and documentation were developed in collaboration with the original developer, with assistance from ChatGPT in 2026. No new licence is asserted here; obtain the relevant permissions before redistributing assets or applying a licence to the historical work.

---

*From a Copper list at a Swedish copy-party in 1988 to readable, relocatable 68000 assembly in 2026. The hardware is the same. The tools are different. The demo lives on.*
