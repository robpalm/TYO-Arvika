; Replay counters and contiguous sample pointer table; index zero is reserved.
pattern_row_offset:
	DS.L	1
song_position:
	DS.L	1
tick_counter:
	DS.L	1
pattern_data_offset:
	DS.L	1
sample_pointer_zero:
	DS.L	1
sample_1_pointer:
	DS.L	1
sample_2_pointer:
	DS.L	1
sample_3_pointer:
	DS.L	1
sample_4_pointer:
	DS.L	1
sample_5_pointer:
	DS.L	1
sample_6_pointer:
	DS.L	1
sample_7_pointer:
	DS.L	1
sample_8_pointer:
	DS.L	1
unused_sample_9_pointer:
	DS.L	1
unused_sample_10_pointer:
	DS.L	1
unused_sample_11_pointer:
	DS.L	1
unused_sample_12_pointer:
	DS.L	1
unused_sample_13_pointer:
	DS.L	1
unused_sample_14_pointer:
	DS.L	1
unused_sample_15_pointer:
	DS.L	1
song_length_word:
	DS.B	1
song_length_low:
	DS.B	1
	DS.B	1
restart_position_low:
	DS.B	1
audio_dma_mask:
	DS.W	1
