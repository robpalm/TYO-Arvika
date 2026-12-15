# Vortex 42 Party Demo 2

**The Young Ones (TYO) · Arvika, Sweden · May 1988 / 2026**

*Restored and modernized by Fenzie in 2026.*

> An original Amiga demo, recovered from its packed executable and restored as readable Motorola 68000 assembly, 38 years later.

![Platform](https://img.shields.io/badge/platform-Amiga%20OCS-44546a) ![CPU](https://img.shields.io/badge/CPU-Motorola%2068000-44546a) ![Language](https://img.shields.io/badge/language-68k%20assembly-44546a)

## The original — 1988

**Vortex 42 Party Demo 2** is a demo by **The Young Ones (TYO)**, created at the Vortex 42 Computer Meeting in Arvika, Sweden, held on 13–15 May 1988. It was known as **TYO-Arvika** during the restoration. The historical title is now used here to distinguish it from the other TYO productions at the same event. Its moving Copper-driven logo, proportional bitmap scroller and four-channel sampled music are characteristic of the early Amiga demoscene: hardware tricks, compact assembly and a great deal of experimentation.

### Historical context

The [Demozoo party archive](https://demozoo.org/parties/29/) lists three productions involving The Young Ones at the meeting:

| Production | Group | Restoration status |
|---|---|---|
| Vortex 42 Party Demo 1 | The Young Ones | Planned |
| [Vortex 42 Party Demo 2](https://demozoo.org/productions/1323/) | The Young Ones | This project |
| Whittaker Music-Mix | Defjam & The Young Ones | Planned |

The project uses the name `TYO-Arvika-Demo2` to distinguish it from the other Arvika productions. The original and refined executables are named `TYO-Arvika-Demo2-1988` and `TYO-Arvika-Demo2-2026`. The historical analysis files retain their existing `TYO-Arvika-1988` basename.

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

The restoration was carried out by Robert Palmqvist (Fenzie, The Young Ones and later DefJam), with assistance from ChatGPT, using IRA, Python, vasm, vlink, VS Code, FS-UAE and Copperline. The central goal was to preserve the original audiovisual experience, not to rewrite the demo using modern graphics algorithms.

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

The logo is stored as three 320 × 41 bitplanes, giving eight possible colour indices.

![Reconstructed logo preview](assets/preview/logo.png)

*Combined bitplanes exported from the original memory image; grayscale preview, not a screenshot of the running effect.*

The CPU generates a Copper program for each frame. Rather than repeatedly transforming all the pixels, it varies the source-line addresses, fine horizontal scroll and background colour as the raster advances.

| Table | Purpose |
|---|---|
| `line_step_table` | Selects the vertical source-line increments |
| `color_table` | Defines the background shading gradient |
| `horizontal_scroll_table` | Controls fine horizontal shifts through BPLCON1 |
| `movement_table` | Controls the vertical animation and direction changes |

The Copper is a small beam-synchronised processor within Agnus. It reads instructions from Chip RAM and writes hardware registers at selected raster positions. Its three operations are MOVE, WAIT and SKIP.

### Blitter-driven scroller

The font is a three-plane atlas of 320 × 228 pixels, arranged as 10 columns and six rows of 32 × 38 pixel glyphs. The character preparation routine computes the source location and uses the Blitter to copy the three planes into the scrolling buffer. A width table provides proportional character spacing.

![Original font atlas](assets/preview/font.png)

*The original 10 × 6 glyph atlas, reconstructed from its three bitplanes.*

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
.vscode/                      Shared VS Code configuration
  settings.json               Project-specific names and directories
  tasks.json                  Six generic build, clean and ADF tasks
  launch.json                 Eight emulator and debug profiles
  extensions.json             Recommended Amiga Assembly extension
original/
  TYO-Arvika-Demo2-1988       Unmodified packed HUNK executable
analysis/
  TYO-Arvika-1988.bin         Verified unpacked memory image
  TYO-Arvika-1988.cnf         IRA disassembly configuration
  TYO-Arvika-1988.s           Original-image disassembly
assets/                       Binary resources used by modern src/
  patterns.bin
  music-samples.bin
  logo-planes.bin
  font-planes.bin
  scrolltext-region.bin
  preview/                    Logo and font PNGs (combined and individual planes)
src/                          Modern, relocatable source
  main.s                      Entry and HUNK section layout
  hardware.i                  Hardware registers and library offsets
  demo.s                      Main loop and lifecycle
  system.s                    OS takeover and restoration
  memory.s                    Chip RAM allocation and release
  graphics.s                  Logo blits
  graphics-assets.s           DMA-visible graphics resources
  copper.s                    Dynamic Copper program generation
  copper-data.s               Copper templates
  tables.s                    Animation tables
  scrolltext.s                Glyph extraction and scrolling
  character-widths.s          Proportional character widths
  music.s                     SoundTracker replay, including the interrupt fix
  music-song.s                Original song header
  music-assets.s              Pattern data
  music-samples.s             PCM samples
  music-state.s               Initialised replay state
  music-bss.s                 Runtime replay state
  variables.s                 Runtime graphics and system state
  tail.s                      Original scrolltext reference
tools/                        Historical restoration and asset tools
  README.md                   Separate preservation-tool instructions
  unpack.py                   Decode the original SABB stream
  repack.py                   Repack a verified fixed-address image
  restore-source.py           Regenerate the v0.3 reference source
  restore-layout.json         Historical source and extraction recipe
  build_restored.py           Assemble/verify or repack the historical reference
  extract-assets.py           Recreate or verify modern build assets
  export-assets.py            Export logo and font PNGs
  *.command                   macOS wrappers for the preservation tools
build/                        Generated on demand; excluded from Git
  TYO-Arvika-Demo2-2026.o           Assembled object
  TYO-Arvika-Demo2-2026             Modern executable
  TYO-Arvika-Demo2-1988.adf         Optional original boot disk
  TYO-Arvika-Demo2-2026.adf         Optional refined boot disk
  restored-original/          Optional generated v0.3 reference and assets
README.md
.gitignore
```

### Required binary assets

All five files must be committed alongside the modern source; this cleaned copy includes them. They are input data, not generated object files, and must not be excluded by a global `*.bin` ignore rule.

| File | Bytes | Source address in the original image |
|---|---:|---|
| `patterns.bin` | 7,200 | `$40C3C–$4285B` |
| `music-samples.bin` | 41,100 | `$4285C–$4C8E7` |
| `logo-planes.bin` | 4,920 | `$60000–$61337` |
| `font-planes.bin` | 27,360 | `$64000–$6AADF` |
| `scrolltext-region.bin` | 32,768 | `$58000–$5FFFF` |

The scrolltext asset intentionally retains its complete original region, including the uppercase `A` wrap marker and trailing bytes. The modern code uses the same marker. The older large asset regions (`font-region.bin`, `prefix.bin`, `graphics-gap.bin`, `workspace-and-data.bin` and `samples-and-tail.bin`) are not included in the modern build. They can all be reconstructed exactly by `restore-source.py` from the preserved image and recipe. PNGs are human-readable previews, not build dependencies.

If a binary asset is missing, run `python3 tools/extract-assets.py` to recreate it from the verified unpacked image. This tool verifies existing assets and refuses to overwrite a modified asset.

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
  -o build/TYO-Arvika-Demo2-2026.o src/main.s
vlink -bamigahunk -Bstatic -kick1 \
  -o build/TYO-Arvika-Demo2-2026 build/TYO-Arvika-Demo2-2026.o
```

The assembler produces a relocatable HUNK object; vlink produces the executable. `-linedebug` retains source-line information for debugging, `-no-opt` preserves instruction choices, and `-kick1` targets older HUNK loader compatibility. The five binary assets listed above must already be present in `assets/`. Neither SABB nor the historical reference build is needed.

### VS Code configuration

The project uses the same generic tasks and launch profiles as the other restored demos. Project names and directories are isolated in `.vscode/settings.json`; emulator and firmware locations are stored in the user's global VS Code settings. No personal absolute paths need to be committed to the repository.

Example project settings:

```jsonc
{
    "amiga.originalName": "TYO-Arvika-Demo2-1988",
    "amiga.refinedName": "TYO-Arvika-Demo2-2026",
    "amiga.originalDir": "original",
    "amiga.sourceDir": "src",
    "amiga.buildDir": "build",
    "amiga.entryFile": "main.s"
}
```

These are the actual project settings. The generic tasks use `amiga.buildDir`; no `amiga-assembly.buildDir` setting is required by this workflow. The directory names are configurable in tasks and launch profiles, but the assembly source also uses project-relative `src/` and `assets/` include paths; keep that structure unless you update the includes.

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
copperline-ctl exe2adf build/TYO-Arvika-Demo2-2026 --boot \
  --out build/TYO-Arvika-Demo2-2026.adf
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
| Copperline | Refined | A500 | 1.3 | Direct executable (`--run`, PAL) |
| Copperline | Refined | A500 | 1.3 | ADF boot (separate `/ ADF` profile, PAL) |
| Copperline | Refined | A500 | 1.3 | Amiga Assembly debug adapter |

The profile naming convention is `Emulator / Original or Refined / Machine / KS version [/ ADF or Debug]`. Refined runs build automatically through `preLaunchTask`; ADF runs use the corresponding ADF task. Original runs never assemble or modify the preserved executable.

Normal runs use the separately installed emulators and generic `node-terminal` launch profiles. The optional `amiga-assembly` debug profile uses `emulatorBin` and `copperlineAdapter` to locate Copperline and `copperline-ctl`, and points to the linked executable with line-debug information. The debug profile is a separate workflow, not a prerequisite for building or testing. Its successful operation has not yet been confirmed in the latest configuration.

For Copperline A1000 profiles, select 512 KiB Chip RAM (`--chip 512K`). After the bootstrap loads Kickstart and the Workbench disk prompt appears, press `Cmd+D` to select the next disk in the playlist. The initial bootstrap delay is normal. The preserved Arvika executable currently fails in this Copperline configuration; the refined version works.

### Copperline: direct launch and ADF boot

The current source already includes the interrupt correction described below. The fast direct executable launch (`--run`) is intended for daily development, with a separate ADF launch profile for compatibility testing and a floppy-style boot. The uploaded project configuration contains both profiles. The patched binary was independently tested by the Copperline developer; a fresh local build and run of this cleaned project still needs confirmation.

The two A500 run profiles in `launch.json` select PAL and use the same refined executable: the direct profile uses `--run` and `Amiga: Build`; the ADF profile uses `Amiga: ADF Refined` and boots the generated disk. Both enable the performance overlay and use `--floppy-speed 0`. Keep both profiles for independent launch-path testing.

Copperline is used for development and hardware analysis; FS-UAE provides a second emulation engine for compatibility checks. Neither replaces testing on real hardware.

Press the **left mouse button** to exit the refined demo. It waits for the Blitter, stops replay, restores the interrupt vector and display state, releases allocated memory, closes graphics.library and returns to its caller.

## A latent bug, uncovered 38 years later

In December 2026, testing Copperline 1.2, 1.3 and 1.4 revealed that music played approximately 20% faster when the restored demo was launched with `--run` than when booted from an ADF. The investigation is documented in [Copperline issue #1155](https://github.com/CopperlineHQ/Copperline/issues/1155).

**LinuxJedi**, the Copperline developer, traced the discrepancy to a difference in the interrupt state left by Kickstart 1.3. Ordinary floppy reads use the Blitter for MFM decoding and leave its completion interrupt disabled once the queued work is finished. Direct loading from a host-backed volume can leave that interrupt enabled. Since Blitter and vertical blank share interrupt level 3, the old replay hook could count the same VBlank twice. The replay then advanced a music row after five frames instead of six, explaining the measured 20% tempo increase.

The correction is deliberately small: in `music_init`, two masks change from `$4000` to `$4040`, saving and disabling the Blitter interrupt as well as the master interrupt during installation. The existing shutdown routine restores the saved state; the Blitter DMA itself remains available. LinuxJedi verified the correction in both executable and ADF launch paths. The fix is already present in the refined source; the historical executable is untouched.

The original report also mentioned apparently less smooth graphics and brighter sound. LinuxJedi compared 320 consecutive rendered frames and found them byte-identical between the two launch methods; the audio filter state was also identical. The incorrect music tempo may have influenced the subjective impression of the animation and sound. No separate graphics or filter defect was established.

What looked like an emulator bug was therefore a latent assumption in the original 1988 replay, exposed by a modern way of loading the program 38 years later. Many thanks to **LinuxJedi** for the remarkably thorough investigation and for testing the minimal fix. It is a wonderful example of how modern emulation can help us understand and preserve old software.

## Preserving the original

Keep the original file unchanged, independently of the modern build. Its supplied binary has the following fingerprint:

```text
Size:    73068 bytes
SHA-256: bfe4d2938613f3d33cc8e008c458f37ce53382a1f6781255729d329a3f60680e
```

The local preservation workflow uses `original/TYO-Arvika-Demo2-1988` and the historical `analysis/TYO-Arvika-1988.*` files. The historical tools can be used independently of the modern build:

| Tool | Purpose |
|---|---|
| `unpack.py` | Extract and verify the original SABB image |
| `repack.py` | Build and verify a historical packed reference executable |
| `restore-source.py` | Reproduce the fixed-address v0.3 source and assets |
| `restore-layout.json` | Manually reviewed restoration recipe |
| `build_restored.py` | Assemble and verify the generated historical source, optionally repack it |
| `extract-assets.py` | Recreate or verify the five modern binary assets |
| `export-assets.py` | Preview extracted graphics as PNG images |
| `*.command` | macOS Finder/terminal wrappers for the historical workflow |

For example, to recreate the reference source without overwriting the modern version:

```sh
python3 tools/restore-source.py analysis/TYO-Arvika-1988.s build/restored-original
```

The restoration recipe is tied to the verified IRA listing. It is not a general-purpose automatic decompiler. Historical repacking and byte comparisons are intentionally excluded from the modern build. After regenerating the reference, use `python3 tools/build_restored.py` to verify its assembled bytes, or add `--pack` to generate a SABB-packed reference executable. Both outputs go to `build/restored-original/`, never to the modern executable path.

The original executable was unpacked again during the December 2026 project audit. Its 176,128-byte image matched `analysis/TYO-Arvika-1988.bin` byte-for-byte and passed the SABB checksum. The image's SHA-256 is `977a0a0c1a71da014065722f8329110695e1889171f6912aab6464f3f436513d`. All five modern assets were verified against that image, and the missing font planes were regenerated from it.

See [tools/README.md](tools/README.md) for the complete preservation workflow.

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
| v1.0 | Consolidated documentation, generic vasm/vlink build and shared emulator launch profiles; working v0.8 demo code retained |
| v1.0.1 | Correct duplicate VBlank ticks by preserving and masking Blitter interrupts; correction present in source and binary patch verified by LinuxJedi. Audit and cleanup of assets, tools and documentation; fresh local build/retest pending. |

## Compatibility and release status

The original executable was successfully launched in FS-UAE. The developer confirmed the restored v0.4 compatibility fix on A500/Kickstart 1.3 and subsequently reported that v0.6, v0.7 and v0.8 worked. The newer generic vasm/vlink build was also confirmed working.

| Configuration | Reported result |
|---|---|
| FS-UAE, original, A1000/KS1.2 | Works |
| FS-UAE, refined | Reference for expected audiovisual behaviour |
| Copperline, original, A1000/KS1.2, 512 KiB | Software error |
| Copperline, refined, A1000/KS1.2, 512 KiB | Works |
| Copperline 1.2–1.4, refined, A500/KS1.3, direct launch before fix | Music approximately 20% too fast |
| Copperline, refined, patched executable and ADF | Correct music tempo and interrupt restoration, independently verified by LinuxJedi |
| Copperline 1.4, refined, A500/KS1.3, ADF boot | Works; matches expected sound and graphics |
| Integrated Copperline debug | Adapter path correction proposed; final retest not recorded |

Detailed per-configuration results are not available for every earlier revision.

The modern source is intended for classic 68000/OCS operation. Before declaring wider compatibility, test A1000/KS1.2, A500/KS1.3 with and without Fast RAM, repeated CLI launch/exit, and real hardware where available. Later 68010+ systems need particular attention to VBR relocation; 68020+ cache behaviour and timing are not yet validated. The legacy replay contains self-modifying code. Workbench startup messages are not implemented, audio.device channels are not reserved, and Copper updates are single-buffered. This is still a classic direct-hardware demo, not a fully multitasking-safe application.

This README documents the supplied December 2026 project, including the actual six tasks and eight launch profiles and the two-mask correction already present in `music.s`. The cleanup preserves all modern assembly and VS Code configuration files unchanged, restores the missing font asset, and separates the historical reference tools from the normal build. The original executable and unpacked image were verified; the cleaned project still needs a fresh build and emulator test. No broader compatibility or successful integrated debug session is claimed.

## Further reading

- [Amiga Hardware Reference Manual](https://amigadev.elowar.com/read/ADCD_2.1/Hardware_Manual_guide/node0000.html)
- [vasm documentation](https://sun.hasenbraten.de/vasm/)
- [IRA disassembler](https://github.com/AgileEhsan/ira-m68k-reassembler)
- [FS-UAE](https://fs-uae.net/)
- [Copperline](https://copperline.dev/)
- [Amiga Assembly for VS Code](https://github.com/prb28/vscode-amiga-assembly)
- [vlink](https://sun.hasenbraten.de/vlink/)

## Acknowledgements and preservation note

Special thanks to **[LinuxJedi](https://github.com/LinuxJedi)**, the developer of Copperline, for the exceptionally thorough investigation of [issue #1155](https://github.com/CopperlineHQ/Copperline/issues/1155) and for helping uncover and resolve a latent interrupt bug 38 years after the original release.

Original demo, graphics, music and historical scrolltext belong to their respective creators. Restoration and documentation by Fenzie (Robert Palmqvist), with assistance from ChatGPT in 2026. No new licence is asserted here; obtain the relevant permissions before redistributing assets or applying a licence to the historical work.

---

*From a Copper list at a Swedish copy-party in 1988 to readable, relocatable 68000 assembly in 2026. The hardware is the same. The tools are different. The demo lives on.*
