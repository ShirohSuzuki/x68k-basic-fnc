/* ntpsync.bas v0.5 - pure-BASIC SNTP time sync via NET.FNC
/* prereq: joynetd.x resident; FUNC=NET and FUNC=IOCSFNC in xb.cnf
/* name lookup: gethostbyname(53) first - but joynetd's 53 only
/*   searches etc/hosts, so on a miss this falls back to a real
/*   DNS query via res_query(19) and parses the answer itself
/* v0.5: hostent IP needs triple lpeek (h_addr_list is char**);
/*   v0.4 read the pointer itself as the IP (found via hfsnet)
/* time: socket(24) -> sendto(32) -> recvfrom(31) -> close(33)
/* note: recvfrom waits for the reply; break with CTRL+C if stuck
int te,hp,ip,fd,rc,n,i,p,q,b,anc,k,rdl,dp,dns
int yy,mm,dd,hh,mi,ss
int z,era,doe,yoe,y,doy,mp
float fsec,fjst,days,tod,fip
dim int hn(2)
dim int sa(3)
dim int ta(5)
dim int al(0)
dim char buf(47)
dim char ans(511)
str ds$,ts$,p2$
print "now: ";date$;" ";time$
te=tientry()
if te=0 then print "no driver - is joynetd resident?":end
/* if joynetd has no DNS server (cfg dns= / DHCP), res_query */
/*   cannot work - set 8.8.8.8 for this run via dns_add(14) */
/*   (runtime only; the permanent fix is a dns= line in */
/*   joynetd.cfg) */
dp=ticall(16,ta)
dns=0
if dp<>0 then dns=lpeek(dp)
if dns=0 then {
  print "no DNS server in joynetd - using 8.8.8.8 this run"
  rc=ticallv(14,134744072)
}
/* "ntp.nict.jp" packed big-endian into an int array + NUL */
hn(0)=&H6E74702E:hn(1)=&H6E696374:hn(2)=&H2E6A7000
ip=0
hp=ticall(53,hn)
if hp<>0 then ip=lpeek(lpeek(lpeek(hp+16)))
if ip=0 then {
  /* res_query(19): args {name, class=1, type=1(A), buf, buflen} */
  print "not in hosts - DNS res_query"
  ta(0)=_arp(hn):ta(1)=1:ta(2)=1:ta(3)=_arp(ans):ta(4)=512
  n=ticall(19,ta)
  print "res_query =";n
  if n>12 then {
    anc=ans(6)*256+ans(7)
    /* skip the question name (labels or a compression pointer) */
    p=12:q=0
    for i=0 to 63
      if q=0 then b=ans(p)
      if q=0 and b=0 then p=p+1:q=1
      if q=0 and b>=192 then p=p+2:q=1
      if q=0 and b>0 and b<192 then p=p+1+b
    next
    p=p+4
    /* walk the answer records looking for an A record */
    for k=0 to anc-1
      if ip=0 then {
        q=0
        for i=0 to 63
          if q=0 then b=ans(p)
          if q=0 and b=0 then p=p+1:q=1
          if q=0 and b>=192 then p=p+2:q=1
          if q=0 and b>0 and b<192 then p=p+1+b
        next
        rdl=ans(p+8)*256+ans(p+9)
        if ans(p)*256+ans(p+1)=1 and ans(p+2)*256+ans(p+3)=1 and rdl=4 then {
          fip=ans(p+10)*16777216.0+ans(p+11)*65536.0+ans(p+12)*256.0+ans(p+13)
          if fip>=2147483648.0 then fip=fip-4294967296.0
          ip=int(fip)
        }
        p=p+10+rdl
      }
    next
  }
}
if ip=0 then print "name lookup failed (hosts and DNS)":end
fip=ip:if fip<0 then fip=fip+4294967296.0
print "ntp.nict.jp = ";int(fip/16777216);".";int(fip/65536) mod 256;".";int(fip/256) mod 256;".";int(fip) mod 256
ta(0)=0:ta(1)=1:ta(2)=0
fd=ticall(24,ta)
if fd<128 then print "socket failed =";fd:end
for i=0 to 47:buf(i)=0:next
buf(0)=&H23
sa(0)=123:sa(1)=ip:sa(2)=0:sa(3)=0
ta(0)=fd:ta(1)=_arp(buf):ta(2)=48:ta(3)=0:ta(4)=_arp(sa):ta(5)=16
rc=ticall(32,ta)
print "sendto =";rc
if rc<>48 then print "sendto failed":rc=ticallv(33,fd):end
al(0)=16
ta(0)=fd:ta(1)=_arp(buf):ta(2)=48:ta(3)=0:ta(4)=_arp(sa):ta(5)=_arp(al)
n=ticall(31,ta)
print "recvfrom =";n
rc=ticallv(33,fd)
if n<>48 then print "recvfrom failed":end
/* transmit timestamp: bytes 40..43, seconds since 1900 */
/* (float math: the value exceeds signed int range) */
fsec=buf(40)*16777216.0+buf(41)*65536.0+buf(42)*256.0+buf(43)
fjst=fsec-2208988800.0+32400.0
days=int(fjst/86400)
tod=fjst-days*86400
hh=int(tod/3600):mi=int((tod-hh*3600)/60):ss=int(tod-hh*3600-mi*60)
/* civil date from days since 1970-01-01 */
z=days+719468
era=int(z/146097)
doe=z-era*146097
yoe=int((doe-int(doe/1460)+int(doe/36524)-int(doe/146096))/365)
y=yoe+era*400
doy=doe-(365*yoe+int(yoe/4)-int(yoe/100))
mp=int((5*doy+2)/153)
dd=doy-int((153*mp+2)/5)+1
mm=mp+3:if mp>=10 then mm=mp-9
yy=y:if mm<=2 then yy=y+1
ds$=str$(yy)+"/"
p2$=str$(mm):if mm<10 then p2$="0"+p2$
ds$=ds$+p2$+"/"
p2$=str$(dd):if dd<10 then p2$="0"+p2$
ds$=ds$+p2$
p2$=str$(hh):if hh<10 then p2$="0"+p2$
ts$=p2$+":"
p2$=str$(mi):if mi<10 then p2$="0"+p2$
ts$=ts$+p2$+":"
p2$=str$(ss):if ss<10 then p2$="0"+p2$
ts$=ts$+p2$
date$=ds$
time$=ts$
print "set: ";date$;" ";time$
end
