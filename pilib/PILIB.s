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
	.dc.b	'pi_opm',0
	.dc.b	'pi_psg',0
	.dc.b	'pi_mid',0
	.dc.b	'pi_mid_ext',0
	.dc.b	'pi_fil',0
	.dc.b	'pi_rev',0
	.dc.b	'pi_cho',0
	.dc.b	'pi_reg',0
	.dc.b	'pi_mid_out',0
	.dc.b	'pi_pcm8_stop',0
	.dc.b	'pi_pcm_stop',0
	.dc.b	'pi_pcm_play',0
	.dc.b	'pi_pcm_upload',0
	.dc.b	'pi_pcm8_play',0
	.dc.b	'pi_pcm8pp_play',0
	.dc.b	'pi_pcm8_status',0
	.dc.b	'pi_pcm8pp_status',0
	.dc.b	'pi_entry',0
	.dc.b	'pi_lock',0
	.dc.b	'pi_unlock',0
	.dc.b	'pi_lock_status',0
	.dc.b	'pi_pcm_cache',0
	.dc.b	'pi_regs',0
	.dc.b	0
	.even
ptr_param:
	.dc.l	p_pi_opm
	.dc.l	p_pi_psg
	.dc.l	p_pi_mid
	.dc.l	p_pi_mid_ext
	.dc.l	p_pi_fil
	.dc.l	p_pi_rev
	.dc.l	p_pi_cho
	.dc.l	p_pi_reg
	.dc.l	p_pi_mid_out
	.dc.l	p_pi_pcm8_stop
	.dc.l	p_pi_pcm_stop
	.dc.l	p_pi_pcm_play
	.dc.l	p_pi_pcm_upload
	.dc.l	p_pi_pcm8_play
	.dc.l	p_pi_pcm8pp_play
	.dc.l	p_pi_pcm8_status
	.dc.l	p_pi_pcm8pp_status
	.dc.l	p_pi_entry
	.dc.l	p_pi_lock
	.dc.l	p_pi_unlock
	.dc.l	p_pi_lock_status
	.dc.l	p_pi_pcm_cache
	.dc.l	p_pi_regs
ptr_exec:
	.dc.l	e_pi_opm
	.dc.l	e_pi_psg
	.dc.l	e_pi_mid
	.dc.l	e_pi_mid_ext
	.dc.l	e_pi_fil
	.dc.l	e_pi_rev
	.dc.l	e_pi_cho
	.dc.l	e_pi_reg
	.dc.l	e_pi_mid_out
	.dc.l	e_pi_pcm8_stop
	.dc.l	e_pi_pcm_stop
	.dc.l	e_pi_pcm_play
	.dc.l	e_pi_pcm_upload
	.dc.l	e_pi_pcm8_play
	.dc.l	e_pi_pcm8pp_play
	.dc.l	e_pi_pcm8_status
	.dc.l	e_pi_pcm8pp_status
	.dc.l	e_pi_entry
	.dc.l	e_pi_lock
	.dc.l	e_pi_unlock
	.dc.l	e_pi_lock_status
	.dc.l	e_pi_pcm_cache
	.dc.l	e_pi_regs

p_pi_opm:
p_pi_psg:
p_pi_mid:
p_pi_mid_ext:
p_pi_pcm8_stop:
p_pi_pcm_stop:
	.dc.w	int_omt
	.dc.w	int_ret

p_pi_fil:
p_pi_lock:
p_pi_rev:
p_pi_cho:
p_pi_mid_out:
	.dc.w	int_val
	.dc.w	int_ret

p_pi_reg:
p_pi_pcm8_status:
	.dc.w	int_val
	.dc.w	int_val
	.dc.w	int_ret

p_pi_pcm_upload:
p_pi_pcm_cache:
p_pi_regs:
	.dc.w	$00ff
	.dc.w	int_val
	.dc.w	int_ret

p_pi_pcm_play:
	.dc.w	$00ff
	.dc.w	int_val
	.dc.w	int_val
	.dc.w	int_ret

p_pi_pcm8pp_status:
	.dc.w	int_val
	.dc.w	int_val
	.dc.w	int_val
	.dc.w	int_ret

p_pi_pcm8_play:
	.dc.w	$00ff
	.dc.w	int_val
	.dc.w	int_val
	.dc.w	int_val
	.dc.w	int_ret

p_pi_pcm8pp_play:
	.dc.w	$00ff
	.dc.w	int_val
	.dc.w	int_val
	.dc.w	int_val
	.dc.w	int_val
	.dc.w	int_ret

e_pi_opm:
p_pi_entry:
p_pi_unlock:
p_pi_lock_status:
	.dc.w	int_ret

	move.w	#$0000,d0
	bra	do_trap

e_pi_psg:
	move.w	#$0001,d0
	bra	do_trap

e_pi_mid:
	move.w	#$0010,d0
	bra	do_trap

e_pi_mid_ext:
	move.w	#$0016,d0
	bra	do_trap

e_pi_fil:
	move.w	par1+8(sp),d1
	move.w	#$0002,d0
	bra	do_trap

e_pi_rev:
	move.w	#$0003,d0
	move.w	par1+8(sp),d1
	bra	do_trap

e_pi_cho:
	move.w	par1+8(sp),d1
	move.w	#$0015,d0
	bra	do_trap

e_pi_reg:
	move.b	par1+9(sp),d1
	move.b	par2+9(sp),d2
	move.w	#$0005,d0
	bra	do_trap

e_pi_mid_out:
	move.l	par1+6(sp),d1
	move.w	#$0006,d0
	bra	do_trap

e_pi_pcm8_stop:
	move.w	#$0007,d0
	bra	do_trap

e_pi_pcm_stop:
	move.w	#$0008,d0
	bra	do_trap

e_pi_pcm_play:
	movea.l	par1+6(sp),a1
	lea.l	10(a1),a1
	move.l	par2+6(sp),d1
	move.l	par3+6(sp),d2
	move.w	#$0009,d0
	bra	do_trap

e_pi_pcm_upload:
	movea.l	par1+6(sp),a0
	lea.l	10(a0),a0
	move.l	par2+6(sp),d1
	move.w	#$0004,d0
	bra	do_trap

e_pi_pcm8_play:
	movea.l	par1+6(sp),a1
	lea.l	10(a1),a1
	move.l	par2+6(sp),d0
	swap	d0
	move.w	#$000a, d0
	move.l	par3+6(sp),d1
	move.l	par4+6(sp),d2
	bra	do_trap

e_pi_pcm8pp_play:
	movea.l	par1+6(sp),a1
	lea.l	10(a1),a1
	move.l	par2+6(sp),d0
	swap	d0
	move.w	#$000e, d0
	move.l	par3+6(sp),d1
	move.l	par4+6(sp),d2
	move.l	par5+6(sp),d3
	bra	do_trap

e_pi_pcm8_status:
	move.l	par1+6(sp),d0
	swap	d0
	move.w	#$0012, d0
	move.l	par2+6(sp),d1
	bra	do_trap

e_pi_pcm8pp_status:
	move.l	par1+6(sp),d0
	swap	d0
	move.w	#$0013, d0
	move.l	par2+6(sp),d1
	move.l	par3+6(sp),d3

e_pi_entry:
	movea.l	#$94,a0
	movea.l	(a0),a0
	lea.l	-$90(a0),a0
	cmp.l	#$50493638,(a0)
	bne.s	notfound
	cmp.l	#$4b455854,4(a0)
	bne.s	notfound
	cmp.b	#$5f,8(a0)
	bne.s	notfound
	moveq.l	#1,d0
	bra.s	entry_done
notfound:
	moveq.l	#0,d0
entry_done:
	lea.l	fac(pc),a0
	move.l	d0,6(a0)
	moveq.l	#0,d0
	rts

e_pi_lock:
	move.w	par1+8(sp),d1
	move.w	#$000b,d0
	bra	do_trap

e_pi_unlock:
	move.w	#$000c,d0
	bra	do_trap

e_pi_lock_status:
	move.w	#$000d,d0
	trap	#5
	and.l	#$0000ffff,d0
	lea.l	fac(pc),a0
	move.l	d0,6(a0)
	moveq.l	#0,d0
	rts

e_pi_pcm_cache:
	movea.l	par1+6(sp),a0
	lea.l	10(a0),a0
	move.l	par2+6(sp),d1
	move.w	#$0011,d0
	bra	do_trap

e_pi_regs:
	movea.l	par1+6(sp),a0
	lea.l	10(a0),a0
	move.l	par2+6(sp),d1
	move.w	#$0017,d0
	bra	do_trap

do_trap:
	trap #5
*return_zero:
*	moveq.l	#0,d0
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

