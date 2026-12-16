/* memtest.bas v0.1 - MEM.FNC verification (run in XEiJ)
/* prereq: FUNC=MEM and FUNC=IOCSFNC in xb.cnf, mem.fnc
/*   next to BASIC. Every line must print PASS.
/*   A FAIL line shows got vs want; screenshot settles it.
int a,rc,ng,ok
str s
dim int buf(255)
a=_arp(buf)
ng=0
print "MEM.FNC test start"
/* 01 mempoke: count and first/last byte */
rc=mempoke(a,"Hello, X68000!")
ok=0:if rc=14 and bpeek(a)=72 and bpeek(a+13)=33 then ok=1
if ok=1 then print "01 PASS mempoke"
if ok=0 then print "01 FAIL mempoke rc=";rc;" b0=";bpeek(a);" b13=";bpeek(a+13);" want 14/72/33":ng=ng+1
/* 02 mempeek readback */
s=mempeek(a,14)
ok=0:if len(s)=14 and s="Hello, X68000!" then ok=1
if ok=1 then print "02 PASS mempeek"
if ok=0 then print "02 FAIL mempeek len=";len(s);" s=[";s;"]":ng=ng+1
/* 03 mempokz: count includes NUL, NUL written */
rc=mempokz(a+32,"ABC")
ok=0:if rc=4 and bpeek(a+32)=65 and bpeek(a+35)=0 then ok=1
if ok=1 then print "03 PASS mempokz"
if ok=0 then print "03 FAIL mempokz rc=";rc;" b35=";bpeek(a+35);" want 4/0":ng=ng+1
/* 04 mempeekz and memlen on NUL-terminated buffer */
s=mempeekz(a+32,100)
rc=memlen(a+32,100)
ok=0:if s="ABC" and rc=3 then ok=1
if ok=1 then print "04 PASS mempeekz/memlen"
if ok=0 then print "04 FAIL mempeekz s=[";s;"] memlen=";rc;" want ABC/3":ng=ng+1
/* 05 memset: fill range and boundary */
bpoke(a+72,0)
rc=memset(a+64,&H5A,8)
ok=0:if rc=8 and bpeek(a+64)=&H5A and bpeek(a+71)=&H5A and bpeek(a+72)=0 then ok=1
if ok=1 then print "05 PASS memset"
if ok=0 then print "05 FAIL memset rc=";rc;" b64=";bpeek(a+64);" b71=";bpeek(a+71);" b72=";bpeek(a+72):ng=ng+1
/* 06 memcpy readback */
rc=memcpy(a+128,a,14)
s=mempeek(a+128,14)
ok=0:if rc=14 and s="Hello, X68000!" then ok=1
if ok=1 then print "06 PASS memcpy"
if ok=0 then print "06 FAIL memcpy rc=";rc;" s=[";s;"]":ng=ng+1
/* 07 memcpy overlap (memmove semantics) */
rc=mempoke(a+160,"0123456789")
rc=memcpy(a+162,a+160,8)
s=mempeek(a+160,10)
ok=0:if rc=8 and s="0101234567" then ok=1
if ok=1 then print "07 PASS memcpy overlap"
if ok=0 then print "07 FAIL memcpy overlap s=[";s;"] want 0101234567":ng=ng+1
/* 08 memfind: middle / offset 0 / not found / empty / overrun */
rc=mempoke(a+192,"abcXYZabc")
ok=0:if memfind(a+192,9,"XYZ")=3 and memfind(a+192,9,"abc")=0 and memfind(a+192,9,"QQ")=-1 and memfind(a+192,9,"")=-1 and memfind(a+192,4,"XYZ")=-1 then ok=1
if ok=1 then print "08 PASS memfind"
if ok=0 then print "08 FAIL memfind mid=";memfind(a+192,9,"XYZ");" head=";memfind(a+192,9,"abc");" none=";memfind(a+192,9,"QQ"):ng=ng+1
/* 09 mempeek length cap 255 and negative len */
rc=memset(a+256,65,300)
s=mempeek(a+256,300)
ok=0:if rc=300 and len(s)=255 and len(mempeek(a,-5))=0 then ok=1
if ok=1 then print "09 PASS mempeek cap"
if ok=0 then print "09 FAIL mempeek cap len=";len(s);" want 255":ng=ng+1
/* 10 mempeekz cap and memlen cap */
s=mempeekz(a+256,300)
ok=0:if len(s)=255 and memlen(a+256,10)=10 and memlen(a+32,2)=2 then ok=1
if ok=1 then print "10 PASS caps"
if ok=0 then print "10 FAIL caps zlen=";len(s);" memlen10=";memlen(a+256,10);" memlen2=";memlen(a+32,2):ng=ng+1
/* 11 memset byte mask (256+66 -> 66) */
rc=memset(a+400,322,4)
ok=0:if rc=4 and bpeek(a+400)=66 and bpeek(a+403)=66 then ok=1
if ok=1 then print "11 PASS memset mask"
if ok=0 then print "11 FAIL memset mask b=";bpeek(a+400);" want 66":ng=ng+1
/* 12 zero/negative len no-op */
bpoke(a+420,77)
ok=0:if memcpy(a+420,a,0)=0 and memset(a+420,1,-3)=0 and bpeek(a+420)=77 then ok=1
if ok=1 then print "12 PASS zero/negative len"
if ok=0 then print "12 FAIL zero/negative len b=";bpeek(a+420);" want 77":ng=ng+1
/* 13 empty string poke */
ok=0:if mempoke(a+500,"")=0 and mempokz(a+500,"")=1 and bpeek(a+500)=0 then ok=1
if ok=1 then print "13 PASS empty string"
if ok=0 then print "13 FAIL empty string b=";bpeek(a+500):ng=ng+1
print "done: FAIL count =";ng
end
