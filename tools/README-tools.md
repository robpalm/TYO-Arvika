# Arvika tools
Copy the contents of tools/ into the existing project. Back up your local scripts first.

Rename the original to original/TYO-Arvika-1988, and keep your final IRA config as analysis/TYO-Arvika-1988.cnf. These wrappers use the project root regardless of the starting directory.

Double-click .command files in Finder or run from the terminal. If necessary: chmod +x tools/*.command. Python 3 and IRA must be on PATH in the login shell.

Unpack and disassemble are separate from the regular build. Verification compares the raw images, and is intentionally optional for later compatibility changes. Packing expects an already assembled build/TYO-Arvika-2026.bin and verifies the compressed stream with the decoder; emulator execution is a separate test. The build remains in VS Code tasks.
