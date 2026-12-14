/* p8test.bas v2 - PCM8A.FNC check 2026-12-14
/* xb.cnf: FUNC=PCM8A / PCM8A.X must be resident
/* v1 は「呼べること」しか分からなかったので、画面の数値だけで
/* char/word 引数のオフセット修正が効いているか判定できる形にした。
/* 根拠 (kg68k/pcm8a ソース):
/*  - key が 16～254 だと MPCM 入口で -1 を返し、副作用なし
/*  - frequency n>=7 / pitch n>=8192 / type n>=3 は -2、副作用なし
/*  - 設定系は旧値を返す。vol 255 / pan 127 / frequency 255 /
/*    pitch 65535 / key_off_mode 255 は「保持」で旧値読み出しになる
int e,v0,p0,f0,pt0,km0,t0
dim char dbuf(15)
e=p8_check()
print "p8_check=";e;" (expect 102)"
if e<>102 then {
	print "PCM8A.X not resident - stop"
	end
}
print "get_sysinfo    =";p8_pcm8_get_sysinfo()
print "operation_mode =";p8_pcm8_operation_mode(-1)
print "length(0)      =";p8_pcm8_length(0)
print "--- range checks (no side effect if fixed) ---"
print "key_off(16)        =";p8_mpcm_key_off(16);" (expect -1)"
print "vol(16,10)         =";p8_mpcm_vol(16,10);" (expect -1)"
print "pan(16,3)          =";p8_mpcm_pan(16,3);" (expect -1)"
print "key_off_mode(16,1) =";p8_mpcm_key_off_mode(16,1);" (expect -1)"
print "register_data(16)  =";p8_mpcm_register_data(16,dbuf);" (expect -1)"
print "frequency(0,7)     =";p8_mpcm_frequency(0,7);" (expect -2)"
print "pitch(0,8192)      =";p8_mpcm_pitch(0,8192);" (expect -2)"
print "type(0,3)          =";p8_mpcm_type(0,3);" (expect -2)"
print "--- set + read back old value (key 0, restored after) ---"
v0=p8_mpcm_vol(0,255)
e=p8_mpcm_vol(0,10)
print "vol set10, read    =";p8_mpcm_vol(0,255);" (expect 10)"
if v0<128 then e=p8_mpcm_vol(0,v0)
p0=p8_mpcm_pan(0,127)
e=p8_mpcm_pan(0,3)
print "pan set3, read     =";p8_mpcm_pan(0,127);" (expect 3)"
if p0<=3 then e=p8_mpcm_pan(0,p0)
f0=p8_mpcm_frequency(0,255)
e=p8_mpcm_frequency(0,4)
print "freq set4, read    =";p8_mpcm_frequency(0,255);" (expect 4)"
if f0<=6 then e=p8_mpcm_frequency(0,f0)
pt0=p8_mpcm_pitch(0,65535)
e=p8_mpcm_pitch(0,4096)
print "pitch set4096,read =";p8_mpcm_pitch(0,65535);" (expect 4096)"
if pt0<8192 then e=p8_mpcm_pitch(0,pt0)
km0=p8_mpcm_key_off_mode(0,255)
e=p8_mpcm_key_off_mode(0,1)
print "komode set1, read  =";p8_mpcm_key_off_mode(0,255);" (expect 1)"
if km0<>255 then e=p8_mpcm_key_off_mode(0,km0)
t0=p8_mpcm_type(0,1)
print "type set2, old     =";p8_mpcm_type(0,2);" (expect 1)"
if t0>=0 and t0<=2 then e=p8_mpcm_type(0,t0)
p8_mpcm_key_off(255)
print "key_off(255) called - done"
end
