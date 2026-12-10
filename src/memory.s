; One Exec allocation. Keep all original relative bitplane offsets.
; D0 returns nonzero on success, zero on failure.
; One cleared Chip allocation preserves all buffer-relative offsets without
; requiring a particular physical address. The final 4 KiB is the Copper list.
allocate_memory:
        movea.l ABSEXECBASE,a6
        move.l  #GRAPHICS_SIZE,d0
        move.l  #MEMF_CHIP+MEMF_CLEAR,d1
        jsr     _LVOAllocMem(a6)
        move.l  d0,screen_base
        beq.s   allocate_memory_done
        move.l  d0,d1
        addi.l  #SCREEN_SIZE,d1
        move.l  d1,copper_buffer
allocate_memory_done:
        rts

; Call only once DMA and the copper no longer reference these buffers.
free_memory:
        move.l  screen_base,d0
        beq.s   free_memory_done
        movea.l d0,a1
        move.l  #GRAPHICS_SIZE,d0
        movea.l ABSEXECBASE,a6
        jsr     _LVOFreeMem(a6)
        clr.l   screen_base
        clr.l   copper_buffer
free_memory_done:
        rts

