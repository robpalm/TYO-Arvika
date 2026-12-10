; Paula reads PCM directly via DMA. Keep writable Chip RAM because the
; original replay clears the first longword of each used sample.
music_samples:
        incbin "assets/music-samples.bin"
music_samples_end:
        even
sample_1_data EQU music_samples+$0
sample_2_data EQU music_samples+$44c
sample_3_data EQU music_samples+$17d4
sample_4_data EQU music_samples+$3e80
sample_5_data EQU music_samples+$477c
sample_6_data EQU music_samples+$4f4c
sample_7_data EQU music_samples+$5910
sample_8_data EQU music_samples+$7fbc
