/* httpget.bas v0.2 - pure-BASIC HTTP GET via NET.FNC
/* prereq: joynetd.x resident; FUNC=NET and FUNC=IOCSFNC in xb.cnf
/* flow: name lookup (same DNS fallback as ntpsync.bas v0.5)
/* v0.2: hostent IP needs triple lpeek (same fix as ntpsync v0.5)
/*   -> TCP socket(24) -> connect(28) -> write_s(30) -> read_s(29)
/*   -> close(33). HTTP/1.0 so the server closes at end of body.
/* target: example.com:80 / - prints the HTTP status and the body
/* note: read_s blocks waiting for data; break with CTRL+C if stuck
int te,hp,ip,fd,rc,n,i,p,q,b,anc,k,rdl,dp,dns
int st,hs,ln,tot,ci
float fip
dim int hn(2)
dim int sa(3)
dim int ta(5)
dim int rq(15)
dim char rb(63)
dim char ans(511)
/* "example.com" packed big-endian into an int array + NUL
hn(0)=&H6578616D:hn(1)=&H706C652E:hn(2)=&H636F6D00
/* "GET / HTTP/1.0" + CRLF + "Host: example.com" + CRLF
/*   + "User-Agent: peke-BASIC" + CRLF + CRLF = 61 bytes
rq(0)=&H47455420:rq(1)=&H2F204854:rq(2)=&H54502F31:rq(3)=&H2E300D0A
rq(4)=&H486F7374:rq(5)=&H3A206578:rq(6)=&H616D706C:rq(7)=&H652E636F
rq(8)=&H6D0D0A55:rq(9)=&H7365722D:rq(10)=&H4167656E:rq(11)=&H743A2070
rq(12)=&H656B652D:rq(13)=&H42415349:rq(14)=&H430D0A0D:rq(15)=&H0A000000
print "httpget: example.com:80 /"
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
print "example.com = ";int(fip/16777216);".";int(fip/65536) mod 256;".";int(fip/256) mod 256;".";int(fip) mod 256
/* TCP socket: {AF_INET=0, SOCK_STREAM=0, 0} (socket.h) */
ta(0)=0:ta(1)=0:ta(2)=0
fd=ticall(24,ta)
if fd<128 then print "socket failed =";fd:end
/* sockaddr: port 80 in sa(0) (family 0 in the high half, */
/*   same layout as ntpsync's sa(0)=123), then the IP */
sa(0)=80:sa(1)=ip:sa(2)=0:sa(3)=0
ta(0)=fd:ta(1)=_arp(sa):ta(2)=16
rc=ticall(28,ta)
print "connect =";rc
if rc<>0 then print "connect failed":rc=ticallv(33,fd):end
/* send the 61-byte request with write_s(30) */
ta(0)=fd:ta(1)=_arp(rq):ta(2)=61
rc=ticall(30,ta)
print "write_s =";rc
if rc<>61 then print "write_s failed":rc=ticallv(33,fd):end
/* read loop: 64-byte chunks, up to 60 chunks (3840 bytes) */
/* hs tracks CRLFCRLF (0..3, 4 = in body); ln counts the */
/*   first header line so st picks up the 3 status digits */
st=0:hs=0:ln=0:tot=0:n=1
for ci=0 to 59
  if n>0 then {
    ta(0)=fd:ta(1)=_arp(rb):ta(2)=64
    n=ticall(29,ta)
    if n>0 then {
      for i=0 to n-1
        b=rb(i)
        if b<0 then b=b+256
        tot=tot+1
        if ln>=0 then {
          if ln>=9 and ln<=11 and b>=48 and b<=57 then st=st*10+b-48
          if b=10 then ln=-1
          if b<>10 then ln=ln+1
        }
        if hs=4 then print chr$(b);
        if hs<4 then {
          if b=13 and hs=0 then hs=1
          if b=13 and hs=2 then hs=3
          if b=10 and hs=1 then hs=2
          if b=10 and hs=3 then hs=4
          if b<>13 and b<>10 then hs=0
        }
      next
    }
  }
next
rc=ticallv(33,fd)
print
print "status =";st;" bytes =";tot
if n<0 then print "read_s error"
end
