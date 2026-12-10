; Static display setup: fetch window, display window and palette. The CPU
; copies this prefix, omitting its terminator, before emitting dynamic moves.
copper_template:
	DC.L	$01000000,$01020000,$01040000,$00920038
	DC.L	$009400d0,$008e2c81,$0090f4c1,$01800000
	DC.L	$01820222,$01840444,$01860666,$01880888
	DC.L	$018a0aaa,$018c0ccc,$018e0eee,$fffffffe
; Switch display geometry at raster line $F0 for the separate scroll area.
; The pointer value words below are patched after memory allocation.
copper_scroll_section:
	DC.L	$f001fffe,$01800333,$008e1c71,$00902cc9
        DC.L    $00920028,$009400d8
        DC.W    $00e0
scroll_bpl0_hi: DC.W 0
        DC.W    $00e2
scroll_bpl0_lo: DC.W 0
        DC.W    $00e4
scroll_bpl1_hi: DC.W 0
        DC.W    $00e6
scroll_bpl1_lo: DC.W 0
        DC.W    $00e8
scroll_bpl2_hi: DC.W 0
        DC.W    $00ea
scroll_bpl2_lo: DC.W 0
	DC.L	$01800000,$01820fff,$01840fff,$01860fff
	DC.L	$01880333,$018a0666,$018c0999,$018e0ccc
	DC.L	$01003200,$01020000,$01040000,$01080004
	DC.L	$010a0004,$fffffffe
