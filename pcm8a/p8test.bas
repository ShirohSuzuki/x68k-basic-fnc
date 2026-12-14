/* p8test.bas - PCM8A.FNC check 2026-12-14
/* xb.cnf: FUNC=PCM8A / PCM8A.X must be resident
int e
e=p8_check()
print "p8_check=";e;" (expect 102)"
if e<>102 then {
	print "PCM8A.X not resident - stop"
	end
}
print "get_sysinfo    =";p8_pcm8_get_sysinfo()
print "operation_mode =";p8_pcm8_operation_mode(-1)
print "length(0)      =";p8_pcm8_length(0)
p8_mpcm_vol(0,10)
p8_mpcm_pan(0,3)
p8_mpcm_frequency(0,4)
p8_mpcm_pitch(0,4096)
print "mpcm vol/pan/frequency/pitch called"
p8_mpcm_key_off(255)
print "mpcm_key_off(255) called - done"
end
