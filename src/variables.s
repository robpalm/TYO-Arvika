; CPU-only runtime state. The loader zeroes BSS; none of these addresses
; are read by custom-chip DMA. Keep word/long accesses even-aligned.
graphics_base:              ds.l 1
screen_base:                ds.l 1
copper_buffer:              ds.l 1
old_copperlist:             ds.l 1
dynamic_copper_start:       ds.l 1
saved_view:                 ds.l 1
saved_dma:                  ds.w 1
saved_adk:                  ds.w 1
saved_music_master:         ds.w 1
current_character:          ds.w 1
remaining_character_pixels: ds.b 1
                            even
