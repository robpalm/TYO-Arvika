; Use the beam as a frame clock: update the list after the upper logo region
; has been drawn. This is the original single-buffer timing strategy.
wait_raster_255:
; Read the 9-bit vertical beam position; wait for line 255.
	MOVE.L	VPOSR,D7
	LSR.L	#8,D7
	ANDI.L	#$000001ff,D7
	CMPI.L	#$000000ff,D7
	BNE.W	wait_raster_255
	RTS
; Seed the executable Copper list from a CPU-only template. Only the copy
; in allocated Chip RAM is fetched by Agnus.
init_copperlist:
; Copy the static prefix and save the append pointer.
        JSR     patch_scroll_pointers
        LEA     copper_template,A0
        MOVEA.L copper_buffer,A1
copy_copper_template_loop:
	MOVE.L	(A0)+,(A1)+
	CMPI.L	#$fffffffe,(A0)
	BNE.W	copy_copper_template_loop
        MOVE.L  A1,dynamic_copper_start
        MOVE.L  #$fffffffe,(A1)
	RTS
; Build a scanline program: WAIT for the beam, set background color, point
; all three planes at the chosen source row, and adjust fine horizontal scroll.
update_copperlist:
; Generate per-raster-line bitplane pointers, palette and horizontal scroll.
	MOVEM.L	D0-D7/A0-A6,-(A7)
	MOVEA.L	dynamic_copper_start,A1
	MOVE.L	#LOGO0_OFFSET,D1
	MOVE.L	#LOGO1_OFFSET,D2
	MOVE.L	#LOGO2_OFFSET,D3
	ADD.L	D0,D1
	ADD.L	D0,D2
	ADD.L	D0,D3
	MOVE.B	D4,D0
	LEA	line_step_table,A0
	LEA	color_table,A2
	LEA	horizontal_scroll_table,A3
	MOVE.L	#$0001ff00,(A1)+
	MOVE.B	D0,-4(A1)
	MOVE.L	#$01003200,(A1)+

	BRA.W	advance_bitplane_offsets
emit_raster_wait:
	MOVE.L	#$0001ff00,(A1)+
	MOVE.B	D0,-4(A1)
; Vary the source-row increment to distort the logo vertically. All three
; planes must advance together or their color bits no longer align.
advance_bitplane_offsets:
	MOVE.L	#$00000028,D4
	MULU	(A0)+,D4
	ADD.L	D4,D1
	ADD.L	D4,D2
	ADD.L	D4,D3
; Wrap source offsets within 3000 bytes (75 scanlines).
	CMPI.L	#$00000bb8,D1
	BCS.W	emit_copper_registers
	SUBI.L	#$00000bb8,D1
	SUBI.L	#$00000bb8,D2
	SUBI.L	#$00000bb8,D3
; Emit Copper MOVE pairs (register offset, value). Split each relocated
; address into high/low words; the allocation may cross a 64 KiB boundary.
emit_copper_registers:
	MOVE.W	#$0180,(A1)+
	MOVE.W	(A2)+,D5
	ANDI.W	#$0f0f,D5
	MOVE.W	D5,(A1)+
        MOVE.L  screen_base,D6
        ADD.L   D1,D6
        MOVE.W  #$00e0,(A1)+
        SWAP    D6
        MOVE.W  D6,(A1)+
        MOVE.W  #$00e2,(A1)+
        SWAP    D6
        MOVE.W  D6,(A1)+
        MOVE.L  screen_base,D6
        ADD.L   D2,D6
        MOVE.W  #$00e4,(A1)+
        SWAP    D6
        MOVE.W  D6,(A1)+
        MOVE.W  #$00e6,(A1)+
        SWAP    D6
        MOVE.W  D6,(A1)+
        MOVE.L  screen_base,D6
        ADD.L   D3,D6
        MOVE.W  #$00e8,(A1)+
        SWAP    D6
        MOVE.W  D6,(A1)+
        MOVE.W  #$00ea,(A1)+
        SWAP    D6
        MOVE.W  D6,(A1)+
	MOVE.W	#$0102,(A1)+
	MOVE.W	(A3)+,(A1)+
	ADDI.B	#$01,D0
	CMPI.W	#$ffff,(A0)
	BNE.W	emit_raster_wait
	MOVE.L	#$01000000,(A1)+
	MOVE.L	#$01800000,(A1)+
	LEA	copper_scroll_section,A0
; Append the independent lower text display after the animated logo region.
; The final impossible WAIT terminates the list for this frame.
copy_scroll_copper_loop:
	MOVE.L	(A0)+,(A1)+
	CMPI.L	#$fffffffe,-4(A0)
	BNE.W	copy_scroll_copper_loop
	MOVEM.L	(A7)+,D0-D7/A0-A6
	RTS

; Static scroll copper data is writable and patched once during init.
; Patch the CPU template, not the hardware registers; each frame copies
; these relocated addresses into the actual DMA-visible Copper list.
patch_scroll_pointers:
        MOVE.L  screen_base,D0
        ADDI.L  #SCROLL0_OFFSET,D0
        MOVE.W  D0,scroll_bpl0_lo
        SWAP    D0
        MOVE.W  D0,scroll_bpl0_hi
        MOVE.L  screen_base,D0
        ADDI.L  #SCROLL1_OFFSET,D0
        MOVE.W  D0,scroll_bpl1_lo
        SWAP    D0
        MOVE.W  D0,scroll_bpl1_hi
        MOVE.L  screen_base,D0
        ADDI.L  #SCROLL2_OFFSET,D0
        MOVE.W  D0,scroll_bpl2_lo
        SWAP    D0
        MOVE.W  D0,scroll_bpl2_hi
        RTS
