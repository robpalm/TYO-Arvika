; Four contiguous 26-byte channel records. The nonzero DMA masks at offset
; 20 are initialized data, so these records must not be moved to zeroed BSS.
channel_0_state:
	DS.L	5
	DC.L	$00010000
	DS.W	1
channel_1_state:
	DS.L	5
	DC.L	$00020000
	DS.W	1
channel_2_state:
	DS.L	5
	DC.L	$00040000
	DS.W	1
channel_3_state:
	DS.L	5
	DC.L	$00080000
	DS.W	1
