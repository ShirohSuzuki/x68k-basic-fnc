/*
 * MEM.FNC v0.1 - memory <-> string conversion for peke-BASIC/X-BASIC
 *
 * Functions:
 *   mempoke(addr, s)        -> int  copy string bytes to addr (no NUL),
 *                                   return byte count
 *   mempokz(addr, s)        -> int  same plus trailing NUL,
 *                                   return byte count including NUL
 *   mempeek(addr, len)     -> str  len bytes at addr as string
 *                                   (len capped at 255, len<=0 -> "")
 *   mempeekz(addr, maxlen) -> str  bytes at addr until NUL or maxlen
 *                                   (capped at 255), without the NUL
 *   memcpy(dst, src, len)   -> int  copy len bytes (memmove semantics),
 *                                   return len
 *   memset(addr, byte, len) -> int  fill len bytes with byte&0xFF,
 *                                   return len
 *   memfind(addr, len, s)   -> int  offset of first match of s in
 *                                   addr..addr+len-1, or -1
 *   memlen(addr, maxlen)    -> int  length of NUL-terminated string
 *                                   at addr, capped at maxlen
 *
 * .FNC ABI: same as NET.FNC v0.3 (see ../netfnc.c header for the full
 * notes recovered from XB.LZH). The string-specific parts, verified
 * 2026-12-16 against the bundled DOSFNC source
 * (refs/XB/FNCSRC/DOSFNC.HAS), which has both string arguments
 * (chgdir/_system/setenv) and string returns (curdir/getenv):
 *   - A string argument (parmid 0x0008) arrives as a char* in the
 *     arg slot's value long (slot+6), pointing at NUL-terminated
 *     bytes. DOSFNC e_chgdir passes par1+6(sp) straight to DOS
 *     _CHDIR, and e_system copies bytes from par1+6(sp) until NUL.
 *     There is no length field; length is strlen().
 *   - A string return (parmid 0x8003) hands back the result FAC
 *     {u16 type=0; ...; long at +6 = char*} pointing at a
 *     NUL-terminated buffer owned by the .FNC (DOSFNC return_a1:
 *     move.l a1,6(a0), with a1 -> its static strbuf of 256 bytes).
 *     The runtime copies the string out, so the buffer only has to
 *     survive until the next call. Consequence: a returned string
 *     cannot contain an embedded NUL byte - it would truncate
 *     there. mempeek inherits this limitation.
 *   - Token names carry no '$' even for string-returning functions:
 *     DOSFNC registers 'curdir'/'getenv' plain, and the string
 *     return is declared by the parm table's 0x8003 word. BASIC
 *     source calls them without '$' too (mempeek(...)), matching
 *     the user's preference; whether the $-less call converts and
 *     runs is UNVERIFIED until the XEiJ test.
 *
 * Build: m68k-xelf-gcc -o mem.fnc memfnc.s memfnc.c
 * (no -lsocket needed; nothing here touches the network stack.)
 *
 * UNVERIFIED as of v0.1: everything, until memtest.bas runs in XEiJ.
 * The int/array paths follow NET.FNC (real-machine verified); the
 * string argument/return paths follow DOSFNC.HAS as above.
 */

/* Return buffer for mempeek/mempeekz (255 chars + NUL), mirroring
 * DOSFNC's static strbuf. */
static char memfnc_strbuf[256];

static long str_len(const char *s)
{
    long n = 0;
    while (s[n])
        n++;
    return n;
}

/* mempoke(addr, s): copy string bytes (no NUL), return count */
long fnc_mempoke_impl(long addr, const char *s)
{
    char *d = (char *)addr;
    long n = 0;
    while (s[n]) {
        d[n] = s[n];
        n++;
    }
    return n;
}

/* mempokz(addr, s): copy string bytes plus NUL, return count+1 */
long fnc_mempokz_impl(long addr, const char *s)
{
    char *d = (char *)addr;
    long n = fnc_mempoke_impl(addr, s);
    d[n] = 0;
    return n + 1;
}

/* mempeek(addr, len): len bytes as string, capped at 255.
 * Embedded NUL bytes truncate the result on the BASIC side
 * (see header note); the buffer is always NUL-terminated here. */
char *fnc_mempeek_impl(long addr, long len)
{
    const char *s = (const char *)addr;
    long i;
    if (len < 0)
        len = 0;
    if (len > 255)
        len = 255;
    for (i = 0; i < len; i++)
        memfnc_strbuf[i] = s[i];
    memfnc_strbuf[len] = 0;
    return memfnc_strbuf;
}

/* mempeekz(addr, maxlen): bytes until NUL or maxlen (cap 255) */
char *fnc_mempeekz_impl(long addr, long maxlen)
{
    const char *s = (const char *)addr;
    long n = 0;
    if (maxlen < 0)
        maxlen = 0;
    if (maxlen > 255)
        maxlen = 255;
    while (n < maxlen && s[n]) {
        memfnc_strbuf[n] = s[n];
        n++;
    }
    memfnc_strbuf[n] = 0;
    return memfnc_strbuf;
}

/* memcpy(dst, src, len): memmove semantics, return len (0 if len<=0) */
long fnc_memcpy_impl(long dst, long src, long len)
{
    char *d = (char *)dst;
    const char *s = (const char *)src;
    long i;
    if (len <= 0)
        return 0;
    if (d > s && d < s + len) {
        for (i = len - 1; i >= 0; i--)
            d[i] = s[i];
    } else {
        for (i = 0; i < len; i++)
            d[i] = s[i];
    }
    return len;
}

/* memset(addr, byte, len): fill with byte&0xFF, return len */
long fnc_memset_impl(long addr, long byte, long len)
{
    char *d = (char *)addr;
    long i;
    if (len <= 0)
        return 0;
    for (i = 0; i < len; i++)
        d[i] = (char)(byte & 0xFF);
    return len;
}

/* memfind(addr, len, s): offset of first match, or -1.
 * Empty needle returns -1 (not 0), by design. */
long fnc_memfind_impl(long addr, long len, const char *s)
{
    const char *p = (const char *)addr;
    long n = str_len(s);
    long i, j;
    if (n == 0 || len < n)
        return -1;
    for (i = 0; i + n <= len; i++) {
        for (j = 0; j < n; j++) {
            if (p[i + j] != s[j])
                break;
        }
        if (j == n)
            return i;
    }
    return -1;
}

/* memlen(addr, maxlen): strlen capped at maxlen (0 if maxlen<=0) */
long fnc_memlen_impl(long addr, long maxlen)
{
    const char *s = (const char *)addr;
    long n = 0;
    if (maxlen <= 0)
        return 0;
    while (n < maxlen && s[n])
        n++;
    return n;
}

/* Never executed as a .FNC (DOS EXEC mode 3 only loads it), but the
 * C runtime entry point needs a main to link. */
int main(void)
{
    return 0;
}
