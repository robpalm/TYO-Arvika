; Copy the three 1-bit images into the circular logo buffers. The display
; combines their bits into a palette index. Source and destination are Chip RAM.
copy_logo_bitplanes:
  MOVE.L     #$ffffffff,BLTAFWM
        JSR     wait_blitter
  MOVE.L     #logo_data,BLTAPTH
        MOVE.L  screen_base,D0
        ADDI.L  #LOGO0_OFFSET,D0
        MOVE.L  D0,BLTDPTH
  MOVE.W     #$0000,BLTAMOD
  MOVE.W     #$0000,BLTDMOD
  MOVE.W     #$09f0,BLTCON0
  MOVE.W     #$0000,BLTCON1
  MOVE.L     #$ffffffff,BLTAFWM
; 41 rows x 20 words (320 pixels). Writing BLTSIZE starts asynchronous DMA.
  MOVE.W     #$0a54,BLTSIZE
        JSR     wait_blitter
  MOVE.L     #logo_data+1*LOGO_PLANE_SIZE,BLTAPTH
        MOVE.L  screen_base,D0
        ADDI.L  #LOGO1_OFFSET,D0
        MOVE.L  D0,BLTDPTH
  MOVE.W     #$0000,BLTAMOD
  MOVE.W     #$0000,BLTDMOD
  MOVE.W     #$09f0,BLTCON0
  MOVE.W     #$0000,BLTCON1
  MOVE.L     #$ffffffff,BLTAFWM
  MOVE.W     #$0a54,BLTSIZE
        JSR     wait_blitter
  MOVE.L     #logo_data+2*LOGO_PLANE_SIZE,BLTAPTH
        MOVE.L  screen_base,D0
        ADDI.L  #LOGO2_OFFSET,D0
        MOVE.L  D0,BLTDPTH
  MOVE.W     #$0000,BLTAMOD
  MOVE.W     #$0000,BLTDMOD
  MOVE.W     #$09f0,BLTCON0
  MOVE.W     #$0000,BLTCON1
  MOVE.L     #$ffffffff,BLTAFWM
  MOVE.W     #$0a54,BLTSIZE
        JSR     wait_blitter
        RTS
        ; Screen clearing is handled by AllocMem.
