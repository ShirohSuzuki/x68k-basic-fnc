/*
 * NET.FNC v0.3 - minimal .FNC bridge: peke-BASIC -> joynetd (Keisoku inetd API)
 *
 * Functions (see NETFNC.md for the design):
 *   tientry()                -> int   driver entry address, or 0 if not found
 *   ticall(cmd, int args[])  -> int   ti_entry(cmd, args) result (D0)
 *   ticallv(cmd, val)        -> int   ti_entry(cmd, (void *)val) result (D0)
 *     (v0.1: value variant - A0 carries the value itself, for commands
 *     like close_s(33) whose argument is a value, not an array pointer)
 *
 * .FNC ABI (primary sources, recovered 2026-11-29 from the peke-BASIC
 * distribution XB.LZH itself - refs/XB/: FNCSRC/*.HAS are the bundled
 * FNCs' sources, XB2.HAS is peke-BASIC's runtime, XB.HAS its converter):
 *   - File is an .X loaded with DOS EXEC mode 3. The load image starts
 *     with an info table of SIXTEEN longwords: 8 event entry ptrs,
 *     tokentbl ptr, parmtbl ptr, entrytbl ptr, then 5 zero longs
 *     (IOCSFNC.HAS / the real binaries agree). It lives in the .header
 *     section, which x68k.ld places first in .text.
 *   - A function entry is jsr'd with the stack: retaddr, u16 argc,
 *     then per arg {u16 type; 8-byte value} (int value in the low 32
 *     bits, i.e. at slot+6). The caller cleans the stack.
 *   - Return: D0 = 0 on success, A0 -> {u16 type; 8-byte value}
 *     result FAC (int value again at +6); D0 != 0 with A1 -> error
 *     message on failure. **The result FAC type word must be 0**:
 *     the bundled FNCs' fac is `.dc.w 0`, and peke-BASIC's runtime
 *     getters do `tst.w (a0); bne error49` ("no return value in
 *     func~endfunc"); the expected type comes from the parm table's
 *     return word, not from the FAC. v0.1/v0.2 wrote type=1 here
 *     (MicroPython loader model) and every call failed with error 49
 *     on the real machine - tientry() was just the first call.
 *   - parmtbl IDs (dumped from the real bundled binaries):
 *     0x02 = int value, 0x82 = int optional, 0x08 = str value,
 *     0x88 = str optional, 1-dim arrays = 0x30|type (int 0x32,
 *     char 0x34, str 0x38 - DOSFNC files), 0x7f = any-type 1/2-dim
 *     array, 0xff = same but optional (IOCSFNC iocs/_arp),
 *     0x1f = pointer to any-type variable (_vrp);
 *     return 0x8001 = int, 0x8003 = str, 0xffff = void.
 *     (v0.1 wrongly used 0x12 = pointer-to-int, i.e. a reference
 *     scalar like mspos(); peke-BASIC rejected `ticall(0, a())`
 *     at conversion with "weird argument in function" -
 *     real-machine report 2026-11-29. v0.2's 0x0032 is confirmed
 *     by DOSFNC's own files() parm table.)
 *   - An array argument's value is a pointer to the array HEADER
 *     (X-BASIC array layout: long size; short dim-1; short unitsz;
 *     short sub-max = 10 bytes for 1-dim, +6 more for 2-dim), with
 *     the data right after it - confirmed by IOCSFNC's own e_arp /
 *     dim_data code (`move.w 4(a0)` reads dim-1, `lea 10(a0)` gives
 *     the data). That is also why IOCSFNC needs _arp() to get a data
 *     address. fnc_ticall_impl therefore skips the 10-byte header so
 *     the driver sees A0 = &args[0].
 *   - BASIC source syntax: an array is passed to an external function
 *     by its bare name (`ticall(24, sa)`), NOT as `sa()` - the `()`
 *     in the XBFNC.DOC function specs is just notation for "array".
 *
 * Driver search/dispatch is libsocket's own __sock_search_ti_entry()
 * (the same code ntpsync.x uses): it walks the memory-block chain for
 * a resident program starting with "TCP/IP", takes entry = addr+8, and
 * returns a wrapper handling the plain jsr / SUPER_JSR / FAST_API trap
 * cases. So this .FNC needs joynetd.x (or inetd.x) resident first.
 *
 * UNVERIFIED (real-machine test needed, see netfnc_test.bas):
 *   - The 10-byte header skip: that peke-BASIC's array header layout
 *     matches X-BASIC's (and hence modx68kxarray.h). tientry() needs
 *     no array, so it tests the load/entry/return path alone;
 *     ticall(0,...) (get_version) ignores its argument, so it tests
 *     the 2-arg call; ticall(24,...) (socket) is the first call that
 *     really reads the array - if the header size is wrong, socket
 *     reads shifted values and will not return an fd in 128..159.
 */

typedef long (*ti_func_t)(long, void *);
extern ti_func_t __sock_search_ti_entry(void);

static ti_func_t ti_func = 0;
static int ti_failed = 0;

static ti_func_t get_ti_func(void)
{
    if (!ti_func && !ti_failed) {
        ti_func = __sock_search_ti_entry();
        if (!ti_func)
            ti_failed = 1;
    }
    return ti_func;
}

/* tientry(): driver entry address, or 0 */
long fnc_tientry_impl(void)
{
    return (long)get_ti_func();
}

/* ticall(cmd, args): ti_entry(cmd, &args[0]); -1 if no driver.
 * The value handed over by BASIC for an array argument points at the
 * array header (10 bytes for a 1-dim array, see the header comment);
 * the driver wants the data itself, so skip the header. */
long fnc_ticall_impl(long cmd, long *args)
{
    ti_func_t f = get_ti_func();
    if (!f)
        return -1;
    return f(cmd, (void *)((char *)args + 10));
}

/* ticallv(cmd, val): ti_entry(cmd, (void *)val); -1 if no driver.
 * For commands whose argument is a value, not an array pointer:
 * close_s(33) takes the fd as the A0 value itself (B-Pack socket.c:
 * func (_TI_close_s, (long *)a)). */
long fnc_ticallv_impl(long cmd, long val)
{
    ti_func_t f = get_ti_func();
    if (!f)
        return -1;
    return f(cmd, (void *)val);
}

/* Never executed as a .FNC (DOS EXEC mode 3 only loads it), but the
 * C runtime entry point needs a main to link. */
int main(void)
{
    return 0;
}
