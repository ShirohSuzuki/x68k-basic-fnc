/* netfnc_test.bas - NET.FNC v0.3 load/call test
/* prerequisite: joynetd.x resident, FUNC=NET in xb.cnf
/*   (net.fnc on the FUNC path), run from peke-BASIC
/* step 1: tientry() - driver entry address, 0 = not found
/* step 2: ticall(0, a) - get_version (ignores its argument)
/* step 3: ticall(24, sa) - socket; 128..159 = fd (array OK)
/*   B-Pack values first: AF_INET=0, SOCK_DGRAM=1 (tcpipdrv.h)
/*   libc values second: AF_INET=2, SOCK_DGRAM=1 (ntpsync.c uses these)
/* step 4: ticallv(33, fd) - close_s; 0 = closed (value, not array)
/*   (v0.1 new: close_s takes the fd as the A0 value itself,
/*   so it cannot go through ticall - see NETFNC.md sec.5)
int te,ver,fd,cl
dim int a(0)
dim int sa(2)
te=tientry()
print "tientry() =";te
if te=0 then print "no driver - is joynetd resident?":end
ver=ticall(0,a)
print "ticall(0) get_version =";ver
sa(0)=0:sa(1)=1:sa(2)=0
fd=ticall(24,sa)
print "ticall(24) socket {0,1,0} =";fd
if fd<128 then sa(0)=2:sa(1)=1:sa(2)=0:fd=ticall(24,sa):print "ticall(24) socket {2,1,0} =";fd
if fd<128 then print "socket failed both ways - report both numbers":end
print "socket OK - array passing works"
cl=ticallv(33,fd)
print "ticallv(33) close_s =";cl
if cl=0 then print "close OK - NTP 5 calls complete":end
print "close failed - report the number"
end
