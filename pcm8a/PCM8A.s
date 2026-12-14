	.include	doscall.mac
	.include	iocscall.mac
	.include	fefunc.h
	.include	fdef.h

	.text
	.even

	.dc.l	ret
	.dc.l	ret
	.dc.l	ret
	.dc.l	ret
	.dc.l	ret
	.dc.l	ret
	.dc.l	ret
	.dc.l	ret
	.dc.l	ptr_token
	.dc.l	ptr_param
	.dc.l	ptr_exec
	.dc.l	0,0,0,0,0

ret:
	rts
ptr_token:
	.dc.b	'p8_pcm8_play',0
	.dc.b	'p8_pcm8_status',0
	.dc.b	'p8_pcm8_length',0
	.dc.b	'p8_pcm8_mode',0
	.dc.b	'p8_pcm8_address',0
	.dc.b	'p8_pcm8_pause',0
	.dc.b	'p8_pcm8_resume',0
	.dc.b	'p8_pcm8_stop_all',0
	.dc.b	'p8_pcm8_pause_all',0
	.dc.b	'p8_pcm8_resume_all',0
	.dc.b	'p8_pcm8_off',0
	.dc.b	'p8_pcm8_on',0
	.dc.b	'p8_pcm8_set_sysinfo',0
	.dc.b	'p8_pcm8_get_sysinfo',0
	.dc.b	'p8_pcm8_operation_mode',0
	.dc.b	'p8_pcm8_multiple',0
	.dc.b	'p8_mpcm_key_on',0
	.dc.b	'p8_mpcm_key_off',0
	.dc.b	'p8_mpcm_register_data',0
	.dc.b	'p8_mpcm_frequency',0
	.dc.b	'p8_mpcm_pitch',0
	.dc.b	'p8_mpcm_vol',0
	.dc.b	'p8_mpcm_pan',0
	.dc.b	'p8_mpcm_type',0
	.dc.b	'p8_mpcm_key_off_mode',0
	.dc.b	'p8_mpcm_se_play',0
	.dc.b	'p8_mpcm_se_stop',0
	.dc.b	'p8_mpcm_init',0
	.dc.b	'p8_mpcm_vol_tbl',0
	.dc.b	'p8_mpcm_se_max',0
	.dc.b	'p8_check',0
	.dc.b	0
	.even
ptr_param:
	.dc.l	p_p8_pcm8_play
	.dc.l	p_p8_pcm8_status
	.dc.l	p_p8_pcm8_length
	.dc.l	p_p8_pcm8_mode
	.dc.l	p_p8_pcm8_address
	.dc.l	p_p8_pcm8_pause
	.dc.l	p_p8_pcm8_resume
	.dc.l	p_p8_pcm8_stop_all
	.dc.l	p_p8_pcm8_pause_all
	.dc.l	p_p8_pcm8_resume_all
	.dc.l	p_p8_pcm8_off
	.dc.l	p_p8_pcm8_on
	.dc.l	p_p8_pcm8_set_sysinfo
	.dc.l	p_p8_pcm8_get_sysinfo
	.dc.l	p_p8_pcm8_operation_mode
	.dc.l	p_p8_pcm8_multiple
	.dc.l	p_p8_mpcm_key_on
	.dc.l	p_p8_mpcm_key_off
	.dc.l	p_p8_mpcm_register_data
	.dc.l	p_p8_mpcm_frequency
	.dc.l	p_p8_mpcm_pitch
	.dc.l	p_p8_mpcm_vol
	.dc.l	p_p8_mpcm_pan
	.dc.l	p_p8_mpcm_type
	.dc.l	p_p8_mpcm_key_off_mode
	.dc.l	p_p8_mpcm_se_play
	.dc.l	p_p8_mpcm_se_stop
	.dc.l	p_p8_mpcm_init
	.dc.l	p_p8_mpcm_vol_tbl
	.dc.l	p_p8_mpcm_se_max
	.dc.l	p_p8_check
ptr_exec:
	.dc.l	e_p8_pcm8_play
	.dc.l	e_p8_pcm8_status
	.dc.l	e_p8_pcm8_length
	.dc.l	e_p8_pcm8_mode
	.dc.l	e_p8_pcm8_address
	.dc.l	e_p8_pcm8_pause
	.dc.l	e_p8_pcm8_resume
	.dc.l	e_p8_pcm8_stop_all
	.dc.l	e_p8_pcm8_pause_all
	.dc.l	e_p8_pcm8_resume_all
	.dc.l	e_p8_pcm8_off
	.dc.l	e_p8_pcm8_on
	.dc.l	e_p8_pcm8_set_sysinfo
	.dc.l	e_p8_pcm8_get_sysinfo
	.dc.l	e_p8_pcm8_operation_mode
	.dc.l	e_p8_pcm8_multiple
	.dc.l	e_p8_mpcm_key_on
	.dc.l	e_p8_mpcm_key_off
	.dc.l	e_p8_mpcm_register_data
	.dc.l	e_p8_mpcm_frequency
	.dc.l	e_p8_mpcm_pitch
	.dc.l	e_p8_mpcm_vol
	.dc.l	e_p8_mpcm_pan
	.dc.l	e_p8_mpcm_type
	.dc.l	e_p8_mpcm_key_off_mode
	.dc.l	e_p8_mpcm_se_play
	.dc.l	e_p8_mpcm_se_stop
	.dc.l	e_p8_mpcm_init
	.dc.l	e_p8_mpcm_vol_tbl
	.dc.l	e_p8_mpcm_se_max
	.dc.l	e_p8_check

p_p8_pcm8_stop_all:
p_p8_pcm8_pause_all:
p_p8_pcm8_resume_all:
p_p8_pcm8_off:
p_p8_pcm8_on:
p_p8_pcm8_get_sysinfo:
p_p8_mpcm_init:
p_p8_check:
	.dc.w	int_ret

p_p8_mpcm_key_on:
p_p8_mpcm_key_off:
p_p8_mpcm_se_stop:
	.dc.w	char_val	* d0.b
	.dc.w	int_ret

p_p8_pcm8_length:
p_p8_pcm8_mode:
p_p8_pcm8_address:
p_p8_pcm8_pause:
p_p8_pcm8_resume:
p_p8_pcm8_set_sysinfo:
p_p8_pcm8_operation_mode:
p_p8_pcm8_multiple:
p_p8_mpcm_se_max:
	.dc.w	int_val		* d0.w
	.dc.w	int_ret

p_p8_mpcm_pitch:
	.dc.w	char_val	* d0.b
	.dc.w	int_val		* d1
	.dc.w	int_ret

p_p8_pcm8_status:
	.dc.w	int_val		* d0.w
	.dc.w	int_val		* d1
	.dc.w	int_ret

p_p8_mpcm_frequency:
p_p8_mpcm_vol:
p_p8_mpcm_pan:
p_p8_mpcm_type:
p_p8_mpcm_key_off_mode:
	.dc.w	char_val	* d0
	.dc.w	char_val	* d1
	.dc.w	int_ret

p_p8_mpcm_register_data:
	.dc.w	char_val	* d0
	.dc.w	$00ff		* a1
	.dc.w	int_ret

p_p8_mpcm_vol_tbl:
	.dc.w	int_val		* d1
	.dc.w	$00ff		* a1
	.dc.w	int_ret

p_p8_pcm8_play:
	.dc.w	int_val		* d0.w
	.dc.w	int_val		* d1
	.dc.w	int_val		* d2
	.dc.w	$00ff		* a1
	.dc.w	int_ret

p_p8_mpcm_se_play:
	.dc.w	char_val	* d0.b
	.dc.w	int_val		* d1
	.dc.w	int_val		* d2
	.dc.w	$00ff		* a1
	.dc.w	int_ret

e_p8_pcm8_play:
	move.l	par1+6(sp),d0
	move.l	par2+6(sp),d1
	move.l	par3+6(sp),d2
	movea.l	par4+6(sp),a1
	lea.l	10(a1),a1
	bra	do_trap

e_p8_pcm8_status:
	move.l	par1+6(sp),d0
	addi.w	#$0070,d0
	move.l	par2+6(sp),d1
	bra	do_trap

e_p8_pcm8_length:
	move.l	par1+6(sp),d0
	addi.w	#$0080,d0
	bra	do_trap

e_p8_pcm8_mode:
	move.l	par1+6(sp),d0
	addi.w	#$0090,d0
	bra	do_trap

e_p8_pcm8_address:
	move.l	par1+6(sp),d0
	addi.w	#$00A0,d0
	bra	do_trap

e_p8_pcm8_pause:
	move.l	par1+6(sp),d0
	addi.w	#$00B0,d0
	bra	do_trap

e_p8_pcm8_resume:
	move.l	par1+6(sp),d0
	addi.w	#$00C0,d0
	bra	do_trap

e_p8_pcm8_stop_all:
	move.w	#$0100,d0
	bra	do_trap

e_p8_pcm8_pause_all:
	move.w	#$0101,d0
	bra	do_trap

e_p8_pcm8_resume_all:
	move.w	#$0102,d0
	bra	do_trap

e_p8_pcm8_off:
	move.w	#$0103,d0
	bra	do_trap

e_p8_pcm8_on:
	move.w	#$0104,d0
	bra	do_trap

e_p8_pcm8_set_sysinfo:
	move.w	#$01F8,d0
	move.l	par1+6(sp),d1
	bra	do_trap

e_p8_pcm8_get_sysinfo:
	move.w	#$01F9,d0
	bra	do_trap

e_p8_pcm8_operation_mode:
	move.w	#$01FA,d0
	move.l	par1+6(sp),d1
	bra	do_trap

e_p8_pcm8_multiple:
	move.w	#$01FC,d0
	move.l	par1+6(sp),d1
	bra	do_trap

e_p8_mpcm_key_on:
	move.w	par1+8(sp),d0
	addi.w	#$2000,d0
	bra	do_trap

e_p8_mpcm_key_off:
	move.w	par1+8(sp),d0
	addi.w	#$2100,d0
	bra	do_trap

e_p8_mpcm_register_data:
	move.w	#$2200,d0
	add.b	par1+9(sp),d0
	clr.l	d1
	movea.l	par2+6(sp),a1
	lea.l	10(a1),a1
	bra	do_trap

e_p8_mpcm_frequency:
	clr.w	d0
	move.b	par1+9(sp),d0
	addi.w	#$2300,d0
	move.b	par2+9(sp),d1
	bra	do_trap

e_p8_mpcm_pitch:
	move.w	#$2400,d0
	add.b	par1+9(sp),d0
	move.w	par2+8(sp),d1
	bra	do_trap

e_p8_mpcm_vol:
	clr.w	d0
	move.b	par1+9(sp),d0
	addi.w	#$2500,d0
	move.b	par2+9(sp),d1
	bra	do_trap

e_p8_mpcm_pan:
	clr.w	d0
	move.b	par1+9(sp),d0
	addi.w	#$2600,d0
	move.b	par2+9(sp),d1
	bra	do_trap

e_p8_mpcm_type:
	clr.w	d0
	move.b	par1+9(sp),d0
	addi.w	#$2700,d0
	move.b	par2+9(sp),d1
	bra	do_trap

e_p8_mpcm_key_off_mode:
	clr.w	d0
	move.b	par1+9(sp),d0
	addi.w	#$2800,d0
	move.b	par2+9(sp),d1
	bra	do_trap

e_p8_mpcm_se_play:
	clr.w	d0
	move.b	par1+9(sp),d0
	addi.w	#$3000,d0
	move.l	par2+6(sp),d1
	move.l	par3+6(sp),d2
	movea.l	par4+6(sp),a1
	lea.l	10(a1),a1
	bra	do_trap

e_p8_mpcm_se_stop:
	clr.w	d0
	move.b	par1+9(sp),d0
	addi.w	#$3300,d0
	bra	do_trap

e_p8_mpcm_init:
	move.w	#$A002,d0
	bra	do_trap

e_p8_mpcm_vol_tbl:
	move.w	#$A005,d0
	move.l	par1+6(sp),d1
	movea.l	par2+6(sp),a1
	lea.l	10(a1),a1
	bra	do_trap

e_p8_mpcm_se_max:
	move.w	#$A006,d0
	move.l	par1+6(sp),d1
	bra	do_trap

e_p8_check:
	move.l	#'PCMA', d1
	IOCS	_ADPCMMOD
	bra	return_d0

do_trap:
	trap #2
return_d0:
	lea.l	fac(pc),a0
	move.l	d0,6(a0)
	moveq.l	#0,d0
	rts

	.even
fac:
	.dc.w	0
	.dc.l	0
	.dc.l	0
	.end

