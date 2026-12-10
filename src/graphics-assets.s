; Blitter DMA reads this source bitmap directly, so it must live in Chip RAM.
logo_data:
        incbin "assets/logo-planes.bin"
        even
; Three consecutive 320x228 bitplanes, 9120 bytes each.
font_data:
        incbin "assets/font-planes.bin"
font_data_end:
        even
