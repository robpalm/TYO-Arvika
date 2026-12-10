# Restore source (v0.3 reference)

Copy the three files into the existing tools/ directory. On macOS, if needed:

    chmod +x tools/restore-source.command

Double-click restore-source.command, or from the project root run:

    python3 tools/restore-source.py analysis/TYO-Arvika-1988.s build/restored-original

VASM is provided by the recommended Amiga Assembly VS Code extension. This standalone script does not read VS Code's `amiga-assembly.binDir` setting. Pass the executable path from that setting, for example:

    python3 tools/restore-source.py --vasm /path/to/bin/vasmm68k_mot analysis/TYO-Arvika-1988.s build/restored-original

Alternatively, make the executable available on PATH or set the `VASM` environment variable.

The script assembles the IRA listing, checks its SHA-256 against the original reference, extracts assets by address, restores the manually reviewed source from restore-layout.json, and assembles it again to verify all bytes before publishing. The JSON is the version-specific restoration recipe, not an automatic semantic disassembler. The script refuses to overwrite existing src/ or assets/ directories. For a fresh project without those directories, use `.` as destination. The result is the original v0.3 baseline, not the v0.4 compatibility edits. Keep the recipe and script in Git. Actual vasm execution was not tested in the authoring environment.
