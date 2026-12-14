/* pitest.bas - PILIB.FNC (23 func) check 2026-12-14
/* xb.cnf: FUNC=PILIB / PIlib.x must be resident (pi_entry checks)
int e,s0
e=pi_entry()
print "pi_entry=";e;" (expect 1)"
if e=0 then {
	print "PIlib.x not resident - stop"
	end
}
s0=pi_lock_status()
print "lock_status initial   =";s0
pi_lock(1)
print "after pi_lock(1)      =";pi_lock_status();" (expect 1)"
pi_unlock()
print "after pi_unlock()     =";pi_lock_status();" (expect 0)"
if s0<>0 then {
	pi_lock(s0)
	print "lock restored to ";s0
}
pi_fil(1)
pi_rev(5)
pi_cho(1)
print "pi_fil(1)/pi_rev(5)/pi_cho(1) called"
pi_fil(0)
pi_rev(0)
pi_cho(0)
print "effects reset to 0 - done"
end
