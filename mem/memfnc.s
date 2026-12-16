| MEM.FNC v0.1 - .FNC header, tables and entry wrappers (GNU as, m68k)
|
| Same shape as NET.FNC v0.3 (../netfnc.s): 16-longword info table in
| the .header section, token/parm/entry tables, result FAC with type
| word 0. String argument/return handling follows the bundled
| DOSFNC.HAS (refs/XB/FNCSRC): a string arg is a char* to
| NUL-terminated bytes in the arg slot value (slot+6), and a string
| return puts a char* to a NUL-terminated buffer in FAC+6.
| Token names have no '$' even for string returns (DOSFNC registers
| 'curdir'/'getenv' plain; parm return word 0x8003 declares str).
|
| Entry calling convention:
|   sp+0  return address (jsr)
|   sp+4  u16 arg count
|   sp+6  arg0: u16 type, 8-byte value (value long at sp+12)
|   sp+16 arg1: u16 type, 8-byte value (value long at sp+22)
|   sp+26 arg2: u16 type, 8-byte value (value long at sp+32)
| Return: D0 = 0, A0 -> 10-byte result FAC {u16 0; 8-byte value},
| int or char* in the low long at FAC+6.

	.section .header,"a"
	.globl	fnc_info
fnc_info:
	.long	fnc_boot
	.long	fnc_run
	.long	fnc_end
	.long	fnc_exit
	.long	fnc_break
	.long	fnc_ctrld
	.long	0
	.long	0
	.long	fnc_tokens
	.long	fnc_parms
	.long	fnc_entries
	.long	0
	.long	0
	.long	0
	.long	0
	.long	0

	.section .rodata
fnc_tokens:
	.ascii	"mempoke\0mempokz\0mempeek\0mempeekz\0memcpy\0memset\0memfind\0memlen\0\0"
	.balign	4

	| mempoke(addr:int, s:str) -> int
fnc_parm_mempoke:
	.short	0x0002, 0x0008, 0x8001
	| mempokz(addr:int, s:str) -> int
fnc_parm_mempokz:
	.short	0x0002, 0x0008, 0x8001
	| mempeek(addr:int, len:int) -> str   (called without $)
fnc_parm_mempeek:
	.short	0x0002, 0x0002, 0x8003
	| mempeekz(addr:int, maxlen:int) -> str   (called without $)
fnc_parm_mempeekz:
	.short	0x0002, 0x0002, 0x8003
	| memcpy(dst:int, src:int, len:int) -> int
fnc_parm_memcpy:
	.short	0x0002, 0x0002, 0x0002, 0x8001
	| memset(addr:int, byte:int, len:int) -> int
fnc_parm_memset:
	.short	0x0002, 0x0002, 0x0002, 0x8001
	| memfind(addr:int, len:int, s:str) -> int
fnc_parm_memfind:
	.short	0x0002, 0x0002, 0x0008, 0x8001
	| memlen(addr:int, maxlen:int) -> int
fnc_parm_memlen:
	.short	0x0002, 0x0002, 0x8001

	.balign	4
fnc_parms:
	.long	fnc_parm_mempoke
	.long	fnc_parm_mempokz
	.long	fnc_parm_mempeek
	.long	fnc_parm_mempeekz
	.long	fnc_parm_memcpy
	.long	fnc_parm_memset
	.long	fnc_parm_memfind
	.long	fnc_parm_memlen

fnc_entries:
	.long	entry_mempoke
	.long	entry_mempokz
	.long	entry_mempeek
	.long	entry_mempeekz
	.long	entry_memcpy
	.long	entry_memset
	.long	entry_memfind
	.long	entry_memlen

	.section .bss
	.globl	memfnc_res
memfnc_res:
	.space	10

	.text
	.globl	fnc_boot
	.globl	fnc_run
	.globl	fnc_end
	.globl	fnc_exit
	.globl	fnc_break
	.globl	fnc_ctrld
fnc_boot:
	rts
fnc_run:
	rts
fnc_end:
	rts
fnc_exit:
	rts
fnc_break:
	rts
fnc_ctrld:
	rts

	| 2-arg int-return entries: arg0 -> d0, arg1 -> d1
	.macro	ENTRY2_INT name, impl
	.globl	\name
\name:
	move.l	%sp@(12),%d0
	move.l	%sp@(22),%d1
	move.l	%d1,%sp@-
	move.l	%d0,%sp@-
	jsr	\impl
	addq.l	#8,%sp
	lea	memfnc_res,%a0
	clr.w	%a0@
	clr.l	%a0@(2)
	move.l	%d0,%a0@(6)
	moveq	#0,%d0
	rts
	.endm

	| 2-arg str-return entries: impl returns char* in d0
	.macro	ENTRY2_STR name, impl
	.globl	\name
\name:
	move.l	%sp@(12),%d0
	move.l	%sp@(22),%d1
	move.l	%d1,%sp@-
	move.l	%d0,%sp@-
	jsr	\impl
	addq.l	#8,%sp
	lea	memfnc_res,%a0
	clr.w	%a0@
	clr.l	%a0@(2)
	move.l	%d0,%a0@(6)
	moveq	#0,%d0
	rts
	.endm

	| 3-arg int-return entries: arg0 -> d0, arg1 -> d1, arg2 -> d2
	.macro	ENTRY3_INT name, impl
	.globl	\name
\name:
	move.l	%sp@(12),%d0
	move.l	%sp@(22),%d1
	move.l	%sp@(32),%d2
	move.l	%d2,%sp@-
	move.l	%d1,%sp@-
	move.l	%d0,%sp@-
	jsr	\impl
	lea	%sp@(12),%sp
	lea	memfnc_res,%a0
	clr.w	%a0@
	clr.l	%a0@(2)
	move.l	%d0,%a0@(6)
	moveq	#0,%d0
	rts
	.endm

	ENTRY2_INT entry_mempoke, fnc_mempoke_impl
	ENTRY2_INT entry_mempokz, fnc_mempokz_impl
	ENTRY2_STR entry_mempeek, fnc_mempeek_impl
	ENTRY2_STR entry_mempeekz, fnc_mempeekz_impl
	ENTRY3_INT entry_memcpy, fnc_memcpy_impl
	ENTRY3_INT entry_memset, fnc_memset_impl
	ENTRY3_INT entry_memfind, fnc_memfind_impl
	ENTRY2_INT entry_memlen, fnc_memlen_impl
