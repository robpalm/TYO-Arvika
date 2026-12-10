; Convert ASCII to a font-atlas index and use the proportional width table
; to schedule the next glyph. The original loop advances two pixels per blit.
prepare_character:
; Normalize character and locate its glyph in the font atlas.
	MOVEM.L	D0-D7/A0-A6,-(A7)
	MOVE.B	current_character,D0
	CMPI.B	#$0a,D0
	BNE.W	check_lowercase
	MOVE.B	#$20,D0
check_lowercase:
	CMPI.B	#$60,D0
	BCS.W	lookup_character
	SUBI.B	#$20,D0
; Ten 32x38 cells per atlas row; stride 40 bytes. The quotient selects
; the atlas row, the remainder selects its four-byte-wide cell.
lookup_character:
	ANDI.L	#$000000ff,D0
	SUBI.B	#$20,D0
	LEA	character_width_table,A0
	MOVE.B	0(A0,D0.L),remaining_character_pixels
	MOVE.L	D0,D2
	DIVU	#$000a,D0
	MOVE.L	D0,D1
	MULU	#$05f0,D0
	MULU	#$000a,D1
	SUB.L	D1,D2
	MULU	#$0004,D2
	ADD.L	D2,D0
; Font atlas base; character cells are 4 bytes wide and 38 lines high.
	ADDI.L	#font_data,D0
	MOVE.L	#$ffffffff,BLTAFWM
        JSR     wait_blitter
	MOVE.L	D0,BLTAPTH
        MOVE.L  screen_base,D1
        ADDI.L  #SCROLL0_OFFSET+$ba,D1
        MOVE.L  D1,BLTDPTH
; Skip 36 bytes after copying four bytes: source stride remains 40 bytes.
	MOVE.W	#$0024,BLTAMOD
	MOVE.W	#$002e,BLTDMOD
	MOVE.W	#$09f0,BLTCON0
	MOVE.W	#$0000,BLTCON1
	MOVE.W	#$0982,BLTSIZE
        JSR     wait_blitter
	ADDI.L	#FONT_PLANE_SIZE,D0
	MOVE.L	D0,BLTAPTH
        MOVE.L  screen_base,D1
        ADDI.L  #SCROLL1_OFFSET+$b8,D1
        MOVE.L  D1,BLTDPTH
	MOVE.W	#$0024,BLTAMOD
	MOVE.W	#$002e,BLTDMOD
	MOVE.W	#$09f0,BLTCON0
	MOVE.W	#$0000,BLTCON1
	MOVE.W	#$0982,BLTSIZE
        JSR     wait_blitter
	ADDI.L	#FONT_PLANE_SIZE,D0
	MOVE.L	D0,BLTAPTH
        MOVE.L  screen_base,D1
        ADDI.L  #SCROLL2_OFFSET+$ba,D1
        MOVE.L  D1,BLTDPTH
	MOVE.W	#$0024,BLTAMOD
	MOVE.W	#$002e,BLTDMOD
	MOVE.W	#$09f0,BLTCON0
	MOVE.W	#$0000,BLTCON1
	MOVE.W	#$0982,BLTSIZE
	MOVEM.L	(A7)+,D0-D7/A0-A6
	RTS
; Shift the existing scroll buffer in place by two pixels. Descending mode
; makes the overlapping source/destination traversal follow the original shift.
; Six such blits per main-loop iteration (three planes, two passes).
scroll_update:
        MOVE.L D7,-(A7)
; Descending blit shifts each scroll plane by two bits.
        JSR     wait_blitter
        MOVE.L  screen_base,D7
        ADDI.L  #SCROLL0_OFFSET+$808,D7
        MOVE.L  D7,BLTAPTH
        MOVE.L  D7,BLTDPTH
	MOVE.W	#$0000,BLTAMOD
	MOVE.W	#$0000,BLTDMOD
	MOVE.W	#$29f0,BLTCON0
	MOVE.W	#$0002,BLTCON1
	MOVE.W	#$0a18,BLTSIZE
        JSR     wait_blitter
        MOVE.L  screen_base,D7
        ADDI.L  #SCROLL1_OFFSET+$808,D7
        MOVE.L  D7,BLTAPTH
        MOVE.L  D7,BLTDPTH
	MOVE.W	#$0000,BLTAMOD
	MOVE.W	#$0000,BLTDMOD
	MOVE.W	#$29f0,BLTCON0
	MOVE.W	#$0002,BLTCON1
	MOVE.W	#$0a18,BLTSIZE
        JSR     wait_blitter
        MOVE.L  screen_base,D7
        ADDI.L  #SCROLL2_OFFSET+$808,D7
        MOVE.L  D7,BLTAPTH
        MOVE.L  D7,BLTDPTH
	MOVE.W	#$0000,BLTAMOD
	MOVE.W	#$0000,BLTDMOD
	MOVE.W	#$29f0,BLTCON0
	MOVE.W	#$0002,BLTCON1
	MOVE.W	#$0a18,BLTSIZE
        MOVE.L (A7)+,D7
        RTS
