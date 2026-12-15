; Remove the replay hook atomically relative to level-3 interrupts.
; Remove the interrupt hook before releasing the executable or sample data.
; Stop audio DMA so Paula cannot fetch freed memory.
music_stop:
        MOVE.W  #$4000,INTENA
        MOVE.L  old_level3_vector,AUTO_INT3
        MOVE.W  #$000f,DMACON
        MOVE.W  #0,AUD0VOL
        MOVE.W  #0,AUD1VOL
        MOVE.W  #0,AUD2VOL
        MOVE.W  #0,AUD3VOL
        MOVE.W  #$0780,INTREQ
        MOVE.W  saved_music_master,D0
        ORI.W   #$8000,D0
        MOVE.W  D0,INTENA
        RTS

; Attach replay to the existing level-3 interrupt chain rather than polling
; in the graphics loop. VBlank supplies the musical tick clock.
music_init:
; Install the level 3 interrupt replay hook.
	BSR.W	music_init_samples
	MOVE.W  INTENAR,D0
        ANDI.W  #$4040,D0
        MOVE.W  D0,saved_music_master
        MOVE.W  #$4040,INTENA
	MOVE.L	AUTO_INT3,old_level3_vector
	MOVE.L	#music_interrupt,AUTO_INT3
	MOVE.W	#$c000,INTENA
	RTS
	DC.L	$000600bf,$e00166f6,$33fc000f,$00dff096
	DC.L	$33fc4000,$00dff09a,$23f90004,$03cc0000
	DC.L	$006c33fc,$c00000df,$f09a4280
	DC.W	$4e75
music_init_samples:
; Initialize sample pointers, channel volumes and playback state.
	MOVE.L	#sample_1_data,sample_1_pointer
	MOVE.L	#sample_2_data,sample_2_pointer
	MOVE.L	#sample_3_data,sample_3_pointer
	MOVE.L	#sample_4_data,sample_4_pointer
	MOVE.L	#sample_5_data,sample_5_pointer
	MOVE.L	#sample_6_data,sample_6_pointer
	MOVE.L	#sample_7_data,sample_7_pointer
	MOVE.L	#sample_8_data,sample_8_pointer
	MOVE.L	#$00000000,unused_sample_9_pointer
	MOVE.L	#$00000000,unused_sample_10_pointer
	MOVE.L	#$00000000,unused_sample_11_pointer
	MOVE.L	#$00000000,unused_sample_12_pointer
	MOVE.L	#$00000000,unused_sample_13_pointer
	MOVE.L	#$00000000,unused_sample_14_pointer
	MOVE.L	#$00000000,unused_sample_15_pointer
	MOVEA.L	#sample_1_pointer,A0
	CLR.L	D0
clear_sample_prefix_loop:
	MOVEA.L	0(A0,D0.L),A1
; Clear only the eight actual sample prefixes, never address zero.
	CLR.L	(A1)
	ADDQ.W	#4,D0
	CMPI.L	#$00000020,D0
	BNE.S	clear_sample_prefix_loop
	MOVE.W	#$0000,AUD0VOL
	MOVE.W	#$0000,AUD1VOL
	MOVE.W	#$0000,AUD2VOL
	MOVE.W	#$0000,AUD3VOL
; Self-modifying code: toggle bits in the instruction at $406DA.
	EORI.W	#$c000,pattern_offset_opcode
	CLR.L	song_position
	CLR.L	pattern_row_offset
	CLR.L	pattern_data_offset
	MOVE.B	song_length_source,song_length_low
	MOVE.B	restart_position_source,restart_position_low
	RTS
; Save registers, replay one tick, then chain to the original interrupt handler.
; Only replay on VBlank; chain other level-3 sources to the original handler.
; The inline JMP operand must remain immediately after its opcode in CODE.
music_interrupt:
	MOVEM.L	D0-D7/A0-A6,-(A7)
        MOVE.W  INTREQR,D0
        BTST    #5,D0
        BEQ.S   music_chain
	BSR.W	music_tick
music_chain:
	MOVEM.L	(A7)+,D0-D7/A0-A6
; JMP absolute-long opcode; its operand is patched at runtime.
	DC.W	$4ef9
old_level3_vector:
	DS.L	1
; Six ticks per pattern row. Intermediate ticks apply effects without
; restarting the sample, preserving pitch and volume transitions.
music_tick:
	ADDQ.L	#1,tick_counter
	CMPI.L	#$00000006,tick_counter
	BNE.S	tick_channel_0
	CLR.L	tick_counter
	BRA.W	play_next_row
tick_channel_0:
	LEA	channel_0_state,A6
	TST.B	3(A6)
	BEQ.S	tick_channel_1
	MOVEA.L	#$00dff0a0,A5
	BSR.S	apply_channel_effects
tick_channel_1:
	LEA	channel_1_state,A6
	TST.B	3(A6)
	BEQ.S	tick_channel_2
	MOVEA.L	#$00dff0b0,A5
	BSR.S	apply_channel_effects
tick_channel_2:
	LEA	channel_2_state,A6
	TST.B	3(A6)
	BEQ.S	tick_channel_3
	MOVEA.L	#$00dff0c0,A5
	BSR.S	apply_channel_effects
tick_channel_3:
	LEA	channel_3_state,A6
	TST.B	3(A6)
	BEQ.S	tick_done
	MOVEA.L	#$00dff0d0,A5
	BSR.S	apply_channel_effects
tick_done:
	BRA.W	music_tick_return
apply_channel_effects:
	TST.W	24(A6)
	BEQ.S	LAB_000C
	CLR.W	D0
	MOVE.B	25(A6),D0
	LSR.B	#4,D0
	TST.B	D0
	BEQ.S	LAB_000B
	BSR.W	volume_increase
	BRA.S	LAB_000C
LAB_000B:
	CLR.W	D0
	MOVE.B	25(A6),D0
	BSR.W	volume_decrease
LAB_000C:
	MOVE.B	2(A6),D0
	ANDI.B	#$0f,D0
	TST.B	D0
	BEQ.W	arpeggio_tick
	CMPI.B	#$03,D0
	BEQ.W	arpeggio_tick
	CMPI.B	#$04,D0
	BEQ.W	arpeggio_tick
	CMPI.B	#$05,D0
	BEQ.W	arpeggio_tick
	CMPI.B	#$01,D0
	BEQ.S	period_slide_up
	CMPI.B	#$06,D0
	BEQ.S	period_slide_up
	CMPI.B	#$07,D0
	BEQ.S	period_slide_up
	CMPI.B	#$08,D0
	BEQ.S	period_slide_up
	CMPI.B	#$02,D0
	BEQ.S	period_slide_down
	CMPI.B	#$09,D0
	BEQ.S	period_slide_down
	CMPI.B	#$0a,D0
	BEQ.S	period_slide_down
	CMPI.B	#$0b,D0
	BEQ.S	period_slide_down
	CMPI.B	#$0d,D0
	BEQ.S	volume_slide
	RTS
period_slide_up:
	CLR.W	D0
	MOVE.B	3(A6),D0
	SUB.W	D0,22(A6)
	CMPI.W	#$0071,22(A6)
	BPL.S	LAB_000E
	MOVE.W	#$0071,22(A6)
LAB_000E:
	MOVE.W	22(A6),6(A5)
	RTS
period_slide_down:
	CLR.W	D0
	MOVE.B	3(A6),D0
	ADD.W	D0,22(A6)
	CMPI.W	#$0358,22(A6)
	BMI.S	LAB_0010
	MOVE.W	#$0358,22(A6)
LAB_0010:
	MOVE.W	22(A6),6(A5)
	RTS
volume_slide:
	CLR.W	D0
	MOVE.B	3(A6),D0
	LSR.B	#4,D0
	TST.B	D0
	BEQ.S	LAB_0014
volume_increase:
	ADD.W	D0,18(A6)
	CMPI.W	#$0040,18(A6)
	BMI.S	LAB_0013
	MOVE.W	#$0040,18(A6)
LAB_0013:
	MOVE.W	18(A6),8(A5)
	RTS
LAB_0014:
	CLR.W	D0
	MOVE.B	3(A6),D0
volume_decrease:
	ANDI.B	#$0f,D0
	SUB.W	D0,18(A6)
	BPL.S	LAB_0016
	CLR.W	18(A6)
LAB_0016:
	MOVE.W	18(A6),8(A5)
	RTS
arpeggio_tick:
	CMPI.L	#$00000001,tick_counter
	BEQ.S	LAB_0018
	CMPI.L	#$00000002,tick_counter
	BEQ.S	LAB_0019
	CMPI.L	#$00000003,tick_counter
	BEQ.S	LAB_001A
	CMPI.L	#$00000004,tick_counter
	BEQ.S	LAB_0018
	CMPI.L	#$00000005,tick_counter
	BEQ.S	LAB_0019
	RTS
LAB_0018:
	CLR.L	D0
	MOVE.B	3(A6),D0
	LSR.B	#4,D0
	BRA.S	LAB_001B
LAB_0019:
	CLR.L	D0
	MOVE.B	3(A6),D0
	ANDI.B	#$0f,D0
	BRA.S	LAB_001B
LAB_001A:
	MOVE.W	16(A6),D2
	BRA.S	LAB_001D
LAB_001B:
	LSL.W	#1,D0
	CLR.L	D1
	MOVE.W	16(A6),D1
	LEA	period_table,A0
find_period_loop:
	MOVE.W	0(A0,D0.L),D2
	CMP.W	(A0),D1
	BEQ.S	LAB_001D
	ADDQ.L	#2,A0
	BRA.S	find_period_loop
LAB_001D:
	MOVE.W	D2,6(A5)
	RTS
; Select a 1024-byte pattern via the order table; each 16-byte row holds
; four 4-byte notes. Header and patterns must stay contiguous in DATA.
play_next_row:
; Fetch the next pattern row and update all four audio channels.
	LEA	song_data_base,A0
	MOVEA.L	A0,A3
	ADDA.L	#$0000000c,A3
	MOVEA.L	A0,A2
	ADDA.L	#$000001d8,A2
	ADDA.L	#$00000258,A0
	MOVE.L	song_position,D0
	CLR.L	D1
	MOVE.B	0(A2,D0.L),D1
	MULU	#$0400,D1
	ADD.L	pattern_row_offset,D1
	MOVE.L	D1,pattern_data_offset
	CLR.W	audio_dma_mask
	MOVEA.L	#$00dff0a0,A5
	LEA	channel_0_state,A6
	BSR.W	decode_channel_note
	MOVEA.L	#$00dff0b0,A5
	LEA	channel_1_state,A6
	BSR.W	decode_channel_note
	MOVEA.L	#$00dff0c0,A5
	LEA	channel_2_state,A6
	BSR.W	decode_channel_note
	MOVEA.L	#$00dff0d0,A5
	LEA	channel_3_state,A6
	BSR.W	decode_channel_note
	MOVE.L	#$000001f4,D0
audio_dma_delay:
; Original CPU-counted DMA delay; preserve timing.
	DBF	D0,audio_dma_delay
	MOVE.L	#$00008000,D0
	ADD.W	audio_dma_mask,D0
	MOVE.W	D0,DMACON
	MOVEA.L	#channel_3_state,A6
	CMPI.W	#$0001,14(A6)
	BNE.S	LAB_0020
	MOVE.L	10(A6),AUD3LCH
	MOVE.W	#$0001,AUD3LEN
LAB_0020:
	MOVEA.L	#channel_2_state,A6
	CMPI.W	#$0001,14(A6)
	BNE.S	LAB_0021
	MOVE.L	10(A6),AUD2LCH
	MOVE.W	#$0001,AUD2LEN
LAB_0021:
	MOVEA.L	#channel_1_state,A6
	CMPI.W	#$0001,14(A6)
	BNE.S	LAB_0022
	MOVE.L	10(A6),AUD1LCH
	MOVE.W	#$0001,AUD1LEN
LAB_0022:
	MOVEA.L	#channel_0_state,A6
	CMPI.W	#$0001,14(A6)
	BNE.S	LAB_0023
	MOVE.L	10(A6),AUD0LCH
	MOVE.W	#$0001,AUD0LEN
LAB_0023:
	LEA	check_tracker_credit,A0
	MOVE.L	pattern_row_offset,D0
; Original self-modifying replay instruction. Keep in writable CODE;
; moving the state to BSS must not separate this instruction from execution.
pattern_offset_opcode:
	LSL.B	#7,D0
	ADDI.L	#$00000010,D0
	MOVE.L	D0,pattern_row_offset
	CMPI.L	#$00000400,D0
	BNE.S	music_tick_return
	CLR.L	pattern_row_offset
	ADDQ.L	#1,song_position
	CLR.L	D0
	MOVE.W	song_length_word,D0
	MOVE.L	song_position,D1
	CMP.L	D0,D1
	BNE.S	music_tick_return
	CLR.L	song_position
music_tick_return:
	RTS
; Translate tracker instrument/period/effect fields into Paula DMA pointer,
; word length, period and volume. A5 addresses the channel hardware registers.
decode_channel_note:
; Decode one channel note, program Paula and update effects.
	MOVE.L	0(A0,D1.L),(A6)
	ADDQ.L	#4,D1
	CLR.L	D2
	MOVE.B	2(A6),D2
	ANDI.B	#$f0,D2
	LSR.B	#4,D2
	TST.B	D2
	BEQ.S	LAB_0028
	CLR.L	D3
	LEA	sample_pointer_zero,A1
	MOVE.L	D2,D4
	MULU	#$0004,D2
	MULU	#$001e,D4
	MOVE.L	0(A1,D2.L),4(A6)
	MOVE.W	0(A3,D4.L),8(A6)
	MOVE.W	2(A3,D4.L),18(A6)
	MOVE.W	4(A3,D4.L),D3
	TST.W	D3
	BEQ.S	LAB_0027
	MOVE.L	4(A6),D2
	ADD.L	D3,D2
	MOVE.L	D2,4(A6)
	MOVE.L	D2,10(A6)
	MOVE.W	6(A3,D4.L),8(A6)
	MOVE.W	6(A3,D4.L),14(A6)
	MOVE.W	18(A6),8(A5)
	BRA.S	LAB_0028
LAB_0027:
	MOVE.L	4(A6),D2
	ADD.L	D3,D2
	MOVE.L	D2,10(A6)
	MOVE.W	6(A3,D4.L),14(A6)
	MOVE.W	18(A6),8(A5)
LAB_0028:
	TST.W	(A6)
	BEQ.S	LAB_0029
	MOVE.W	(A6),16(A6)
	MOVE.W	20(A6),DMACON
	MOVE.L	4(A6),(A5)
	MOVE.W	8(A6),4(A5)
	MOVE.W	(A6),6(A5)
	MOVE.W	20(A6),D0
	OR.W	D0,audio_dma_mask
LAB_0029:
	MOVE.W	20(A6),D0
	LSL.W	#4,D0
	ADD.W	20(A6),D0
	MOVE.W	D0,ADKCON
	TST.W	(A6)
	BEQ.S	LAB_002A
	MOVE.W	(A6),22(A6)
LAB_002A:
	MOVE.B	2(A6),D0
	ANDI.B	#$0f,D0
	CMPI.B	#$0e,D0
	BNE.S	LAB_002B
	MOVE.W	2(A6),24(A6)
	RTS
LAB_002B:
	TST.B	3(A6)
	BNE.S	LAB_002C
	CLR.W	24(A6)
LAB_002C:
	CMPI.B	#$03,D0
	BEQ.S	LAB_002E
	CMPI.B	#$06,D0
	BEQ.S	LAB_002E
	CMPI.B	#$09,D0
	BEQ.S	LAB_002E
	CMPI.B	#$04,D0
	BEQ.S	LAB_002F
	CMPI.B	#$07,D0
	BEQ.S	LAB_002F
	CMPI.B	#$0a,D0
	BEQ.S	LAB_002F
	CMPI.B	#$05,D0
	BEQ.S	LAB_0030
	CMPI.B	#$08,D0
	BEQ.S	LAB_0030
	CMPI.B	#$0b,D0
	BEQ.S	LAB_0030
	CMPI.B	#$0c,D0
	BNE.S	LAB_002D
	MOVE.B	3(A6),8(A5)
LAB_002D:
	RTS
LAB_002E:
	MOVE.W	20(A6),D0
	BRA.S	LAB_0031
LAB_002F:
	MOVE.W	20(A6),D0
	LSL.W	#4,D0
	BRA.S	LAB_0031
LAB_0030:
	MOVE.W	20(A6),D0
	LSL.W	#4,D0
	ADD.W	20(A6),D0
LAB_0031:
	ADDI.W	#$8000,D0
	MOVE.W	D0,ADKCON
	RTS

check_tracker_credit:
; Hidden SoundTracker credit display triggered by keyboard/mouse state.
	CMPI.B	#$39,CIAA_SDR
	BNE.S	tracker_credit_return
	BTST	#7,CIAA_PRA
	BNE.S	tracker_credit_return
	MOVEA.L	ABSEXECBASE,A6
	LEA	intuition_library_name(PC),A1
	JSR	_LVOOldOpenLibrary(A6)
	MOVEA.L	D0,A6
show_tracker_credit_loop:
	CLR.L	D0
	LEA	tracker_credit_data(PC),A0
	MOVE.L	#$00000032,D1
	JSR	-90(A6)
	BRA.S	show_tracker_credit_loop
	DC.L	$00000000
tracker_credit_return:
	RTS
intuition_library_name:

	;DC.B	$69,$6e,$74,$75,$69,$74,$69,$6f,$6e,$2e,$6c,$69,$62,$72,$61,$72
	;DC.B	$79,$00
	DC.B	"intuition.library",0
tracker_credit_data:
	DC.L	$01041753,$6f756e64,$54726163,$6b657220
	DC.L	$56320063,$00f020a9,$20546865,$204a756e
	DC.L	$676c6520,$436f6d6d,$616e6400
	DS.W	1
period_table:
	DC.L	$03580328,$02fa02d0,$02a60280,$025c023a
	DC.L	$021a01fc,$01e001c5,$01ac0194,$017d0168
	DC.L	$01530140,$012e011d,$010d00fe,$00f000e2
	DC.L	$00d600ca,$00be00b4,$00aa00a0,$0097008f
	DC.L	$0087007f,$00780071
	DS.L	1
	DC.L	$00004865
	DC.W	$7265
