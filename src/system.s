open_graphics_library:
; Open graphics.library through Exec OldOpenLibrary.
	MOVEA.L	ABSEXECBASE,A6
	MOVEA.L	#graphics_library_name,A1
	CLR.L	D0
	JSR	_LVOOldOpenLibrary(A6)
	MOVE.L	D0,graphics_base
	RTS


graphics_library_name:
        DC.B    "graphics.library",0,0
        even

; Preserve volatile registers used by the original graphics/scroll code.
wait_blitter:
        MOVEM.L D0-D1/A0-A1/A6,-(A7)
        MOVEA.L graphics_base,A6
        JSR     _LVOWaitBlit(A6)
        MOVEM.L (A7)+,D0-D1/A0-A1/A6
        RTS

; Keep the OS's original View and DMA state. This version assumes no
; other program is playing audio (reject active audio DMA at entry).
; Save the old system state before installing a private display. Reserve
; the blitter and prevent task switches while the demo owns the hardware.
take_over_system:
        MOVE.W  DMACONR,D0
        ANDI.W  #$000f,D0
        BNE.W   takeover_busy
        MOVE.W  DMACONR,D0
        ANDI.W  #$07ff,D0
        MOVE.W  D0,saved_dma
        MOVE.W  ADKCONR,D0
        ANDI.W  #$7fff,D0
        MOVE.W  D0,saved_adk
        MOVEA.L graphics_base,A6
        MOVE.L  GFX_ACTIVE_VIEW(A6),saved_view
        MOVE.L  GFX_LOFLIST(A6),old_copperlist
        SUBA.L  A1,A1
        JSR     _LVOLoadView(A6)
        JSR     _LVOWaitTOF(A6)
        JSR     _LVOWaitTOF(A6)
        JSR     _LVOOwnBlitter(A6)
        JSR     _LVOWaitBlit(A6)
        MOVEA.L ABSEXECBASE,A6
        JSR     _LVOForbid(A6)
; Disable sprites and audio, retain blitter and master DMA.
        MOVE.W  #$002f,DMACON
        MOVE.W  #$8240,DMACON
        MOVEQ   #1,D0
        RTS
takeover_busy:
        MOVEQ   #0,D0
        RTS

; Reverse acquisition order: stop DMA users before releasing their buffers.
; Restore the OS View and allow it to settle before FreeMem.
restore_system:
        JSR     wait_blitter
        JSR     music_stop
; Stop copper/raster DMA before replacing any list pointers.
        MOVE.W  #$0180,DMACON
        MOVEA.L graphics_base,A6
        MOVE.L  old_copperlist,GFX_LOFLIST(A6)
        MOVEA.L saved_view,A1
        JSR     _LVOLoadView(A6)
        MOVE.L  GFX_COPINIT(A6),COP1LCH
        MOVE.W  #0,COPJMP1
; Restore writable DMA controls, not read-only status bits.
        MOVE.W  #$07ff,DMACON
        MOVE.W  saved_dma,D0
        ORI.W   #$8000,D0
        MOVE.W  D0,DMACON
        MOVE.W  #$7fff,ADKCON
        MOVE.W  saved_adk,D0
        ORI.W   #$8000,D0
        MOVE.W  D0,ADKCON
        MOVEA.L ABSEXECBASE,A6
        JSR     _LVOPermit(A6)
; Give the restored OS view two frames before releasing demo memory.
        MOVEA.L graphics_base,A6
        JSR     _LVOWaitTOF(A6)
        JSR     _LVOWaitTOF(A6)
        JSR     _LVODisownBlitter(A6)
        RTS

