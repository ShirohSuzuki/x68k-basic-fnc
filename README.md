# x68k-basic-fnc

ぺけ-BASIC / Ko-BASIC 用の外部関数 (.FNC) 集です。
X-BASIC 系共通の .FNC 形式なので、ぺけ-BASIC でも Ko-BASIC でも
同じファイルが使えます。

## 内容

### pilib/ — PILIB.FNC

ras68k-ext (X68000 拡張サウンドインターフェース) のサポート
ライブラリ PIlib.x を呼び出す外部関数。23 関数。

- `PILIB.FNC` — 本体
- `PILIB.s` / `fdef.h` — ソース
- `PILIB_manual_20261214.txt` — マニュアル (UTF-8)
- `PILIB_manual_sjis.txt` — マニュアル (Shift_JIS、実機用)
- `sample.kob` — Ko-BASIC サンプル (実機確認済み)
- `pitest.bas` — ぺけ-BASIC 動作確認プログラム

使い方: PIlib.x を常駐させ、xb.cnf / kob.cnf に `FUNC=PILIB`
を追加してください。詳細はマニュアル参照。

### pcm8a/ — PCM8A.FNC

ADPCM 多重再生ドライバ PCM8A.X の trap #2 サービスを呼び出す
外部関数。31 関数 (MPCM 系含む)。

- `PCM8A.FNC` — 本体
- `PCM8A.s` / `fdef.h` — ソース
- `PCM8A_manual_20261214.txt` — マニュアル (UTF-8)
- `PCM8A_manual_sjis.txt` — マニュアル (Shift_JIS、実機用)
- `p8test.bas` — ぺけ-BASIC 動作確認プログラム

使い方: PCM8A.X を常駐させ、xb.cnf / kob.cnf に `FUNC=PCM8A`
を追加してください。詳細はマニュアル参照。

### net/ — NET.FNC

TCP/IP ドライバ (計測技研 inetd.x 互換 API。イーサネット
じょい君用 joynetd.x 等) を呼び出す外部関数。v0.3、実機検証済み。
関数は tientry() / ticall() / ticallv() の 3 つで、ドライバの
全コマンドを汎用的に呼び出します。

- `NET.FNC` — 本体
- `netfnc.c` — ソース
- `NETFNC-REF.txt` — リファレンスマニュアル (UTF-8)
- `NETFNC-REF_sjis.txt` — マニュアル (Shift_JIS、実機用)
- `netfnc_test.bas` — 動作確認プログラム
- `ntpsync.bas` — SNTP 時刻同期サンプル (実機検証済み)
- `httpget.bas` — HTTP GET サンプル (実機検証済み)

使い方: TCP/IP ドライバを常駐させ、xb.cnf / kob.cnf に
`FUNC=NET` を追加してください。詳細はマニュアル参照。

## ビルド

ソースは HAS060.X + hlk301.x でアセンブル・リンクします。
PCM8A.s は doscall.mac / iocscall.mac / fefunc.h も必要です
(各自の環境のものを使用してください)。

## 注意

- PIlib.x / PCM8A.X 本体は含まれていません。各配布元から
  入手してください。
  - ras68k-ext: http://opmregisters.web.fc2.com/ras68k/
  - PCM8A.X 改造版: https://github.com/kg68k/pcm8a
- .bas / .kob ファイルは Shift_JIS です。
