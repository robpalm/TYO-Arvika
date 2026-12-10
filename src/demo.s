; Establish ownership before enabling DMA. Error paths release only resources
; already acquired. D0 is the AmigaDOS return code.
demo_start:
        MOVEM.L D2-D7/A2-A6,-(A7)
; Initialize graphics, copper list, screen memory and music.
        JSR     open_graphics_library
        TST.L   D0
        BEQ.W   demo_start_failed
        JSR     allocate_memory
        TST.L   D0
        BEQ.W   demo_alloc_failed
        JSR     take_over_system
        TST.L   D0
        BEQ.W   demo_takeover_failed
	JSR	init_copperlist
; AllocMem(MEMF_CLEAR) already cleared the screen.
	JSR	copy_logo_bitplanes
	JSR	music_init

	LEA	movement_table,A1
	MOVEA.L	#scroll_text,A2
	MOVE.L	#$00000000,D0
	MOVE.L	#$00000030,D4
	MOVE.B	(A2)+,current_character
	JSR	prepare_character
; Generate a complete initial copper list before enabling it.
        JSR     wait_blitter
        JSR     update_copperlist
        MOVEA.L graphics_base,A0
        MOVE.W  #$00a0,DMACON
        MOVE.L  copper_buffer,GFX_LOFLIST(A0)
        MOVE.L  copper_buffer,COP1LCH
        MOVE.W  #0,COPJMP1
        MOVE.W  #$8380,DMACON
; D0 = logo source byte offset, D4 = vertical beam position, A1 = movement
; cursor, A2 = text cursor. Preserve these across effect subroutines.
main_loop:
; Left mouse button is active low.
        BTST    #6,CIAA_PRA
        BEQ.W   demo_exit
; Synchronize once per frame, regenerate copper and scroll twice.
	JSR	wait_raster_255
	JSR	update_copperlist
	JSR	scroll_update
	SUBI.B	#$02,remaining_character_pixels
	BNE.W	scroll_second_step
	MOVE.B	(A2)+,current_character
	JSR	prepare_character
; Uppercase A is the original scroll-text wrap marker.
	CMPI.B	#$41,(A2)
	BNE.W	scroll_second_step
	MOVEA.L	#scroll_text,A2
scroll_second_step:
	JSR	scroll_update
	SUBI.B	#$02,remaining_character_pixels
	BNE.W	advance_animation
	MOVE.B	(A2)+,current_character
	JSR	prepare_character
	CMPI.B	#$41,(A2)
	BNE.W	advance_animation
	MOVEA.L	#scroll_text,A2
; Rotate the source scanline through a circular 75-line region; the Copper
; chooses which source row is visible, rather than moving the bitmap.
advance_animation:
; Advance the logo source offset by one 40-byte scanline.
	ADDI.L	#$00000028,D0
	CMPI.L	#$00000be0,D0
	BNE.W	advance_vertical_position
	MOVE.L	#$00000000,D0
; The signed direction and table-driven velocity create acceleration and
; deceleration without calculating a curve every frame.
advance_vertical_position:
; Read the next movement step; EE and FF control direction/wrap.
	MOVE.B	(A1)+,D1
	MULS	movement_direction,D1
	ADD.B	D1,D4
	CMPI.B	#$ee,(A1)
	BNE.W	check_movement_end
	NEG.W	movement_direction
	ADDA.L	#$00000001,A1
check_movement_end:
	CMPI.B	#$ff,(A1)
	BNE.W	repeat_main_loop
	NEG.W	movement_direction
	LEA	movement_table,A1
repeat_main_loop:
	BRA.W	main_loop

; Normal exit after the display and replay have been installed.
demo_exit:
        JSR     restore_system
        JSR     free_memory
        MOVEA.L ABSEXECBASE,A6
        MOVEA.L graphics_base,A1
        JSR     _LVOCloseLibrary(A6)
        MOVEM.L (A7)+,D2-D7/A2-A6
        MOVEQ   #0,D0
        RTS

; Failure before taking over the OS.
demo_takeover_failed:
        JSR     free_memory
; Only reachable before the interrupt hook / copper takeover.
demo_alloc_failed:
        MOVEA.L ABSEXECBASE,A6
        MOVEA.L graphics_base,A1
        JSR     _LVOCloseLibrary(A6)
demo_start_failed:
        MOVEM.L (A7)+,D2-D7/A2-A6
        MOVEQ   #20,D0
        RTS
