# x68k-basic-fnc

X68000 のぺけ-BASIC / Ko-BASIC 用の外部関数 (.FNC) 集です。
X-BASIC 系共通の .FNC 形式なので、ぺけ-BASIC でも Ko-BASIC でも
同じファイルが使えます。

常駐ドライバやライブラリの機能を、BASIC から関数呼び出しの
形で使えるようにするラッパーです。

| フォルダ | 関数ファイル | 対象 | 関数数 | 状態 |
|---|---|---|---|---|
| `pilib/` | PILIB.FNC | ras68k-ext / PIlib.x | 23 | 実機確認済み |
| `pcm8a/` | PCM8A.FNC | PCM8A.X (MPCM 含む) | 31 | 実機確認済み |
| `net/` | NET.FNC | TCP/IP ドライバ (joynetd.x / hfsnet) | 3 | 実機・XEiJ検証済み |
| `mem/` | MEM.FNC | メモリ⇔文字列変換 | 8 | 実機確認済み |

## 使い方 (共通)

1. 対象のドライバ/ライブラリを常駐させる
2. .FNC ファイルを BASIC のディレクトリに置く
3. xb.cnf (ぺけ-BASIC) / kob.cnf (Ko-BASIC) に `FUNC=名前` を追加する
   (例: `FUNC=PILIB`)
4. BASIC プログラムから関数を呼ぶ

各関数の詳細はフォルダ内のマニュアルを参照してください。
マニュアルは UTF-8 版と、実機で読める Shift_JIS 版の両方を
入れています。

## 内容

### pilib/ — PILIB.FNC

ras68k-ext (X68000 拡張サウンドインターフェース) のサポート
ライブラリ PIlib.x を呼び出す外部関数。PSG / SCC / OPLL / OPM /
MSM6258 / PCM 再生、フィルタ・リバーブ・コーラス、ロック制御
などを BASIC から操作できます。

- `PILIB.FNC` — 本体
- `PILIB.s` / `fdef.h` — ソース
- `PILIB_manual_20261214.txt` — マニュアル (UTF-8)
- `PILIB_manual_sjis.txt` — マニュアル (Shift_JIS、実機用)
- `sample.kob` — Ko-BASIC サンプル (実機確認済み)
- `pitest.bas` — ぺけ-BASIC 動作確認プログラム

必要環境: ras68k-ext + PIlib.x 常駐。
配布元: http://opmregisters.web.fc2.com/ras68k/

### pcm8a/ — PCM8A.FNC

ADPCM 多重再生ドライバ PCM8A.X の trap #2 サービスを呼び出す
外部関数。PCM8 系 (チャンネル発音・一時停止・モード変更など) と
MPCM 系 (キー発音・音量・PAN・効果音など) の両方を含みます。

- `PCM8A.FNC` — 本体
- `PCM8A.s` / `fdef.h` — ソース
- `PCM8A_manual_20261214.txt` — マニュアル (UTF-8)
- `PCM8A_manual_sjis.txt` — マニュアル (Shift_JIS、実機用)
- `p8test.bas` — ぺけ-BASIC 動作確認プログラム

必要環境: PCM8A.X 常駐。
PCM8A.X 改造版: https://github.com/kg68k/pcm8a

### net/ — NET.FNC

TCP/IP ドライバ (計測技研 inetd.x 互換 API。イーサネット
じょい君用 joynetd.x、XEiJ 用 hfsnet) を呼び出す外部関数。v0.3。
hfsnet (https://github.com/renatus-novus-x/hfsnet) では
XEiJ 0.26.12.08 で動作確認済みで、エミュレータ上でも
ソケット通信と名前解決が使えます。ドライバごとの差異
(joynetd の gethostbyname は etc/hosts のみ、hfsnet は
実DNS解決だが res_query 未実装) はマニュアル第6章参照。
関数は tientry() / ticall() / ticallv() の 3 つで、ドライバの
全コマンドをコマンドコードと引数配列で汎用的に呼び出します。
BASIC からソケット通信 (UDP/TCP) と名前解決 (DNS) が行えます。

- `NET.FNC` — 本体
- `netfnc.c` — ソース
- `NETFNC-REF.txt` — リファレンスマニュアル (UTF-8)
- `NETFNC-REF_sjis.txt` — マニュアル (Shift_JIS、実機用)
- `netfnc_test.bas` — 動作確認プログラム
- `ntpsync.bas` — SNTP 時刻同期サンプル v0.5 (実機・XEiJ検証済み)
- `httpget.bas` — HTTP GET サンプル v0.2 (v0.1 実機検証済み、
  v0.2 は XEiJ + hfsnet で検証済み 2026-12-16)

必要環境: TCP/IP ドライバ (joynetd.x / hfsnet) 常駐。

### mem/ — MEM.FNC

メモリと文字列の変換を行う外部関数。v0.1。
mempoke/mempokz (文字列をメモリへ書く)、mempeek/mempeekz
(メモリを文字列で読む、255上限)、memcpy (重なり可)、
memset、memfind、memlen の 8 関数。
XEiJ 0.26.12.08 で memtest.bas 01〜13 全 PASS 確認済み
(2026-12-16)。実機でも確認済み (2026-12-20)。

- `MEM.FNC` — 本体
- `memfnc.s` / `memfnc.c` — ソース
- `MEMFNC-REF.txt` — リファレンスマニュアル (UTF-8)
- `MEMFNC-REF_sjis.txt` — マニュアル (Shift_JIS、実機用)
- `memtest.bas` — 動作確認プログラム

必要環境: なし (常駐ドライバ不要)。xb.cnf に `FUNC=MEM`。

## ビルド

ソースは HAS060.X + hlk301.x でアセンブル・リンクします。
PCM8A.s は doscall.mac / iocscall.mac / fefunc.h も必要です
(各自の環境のものを使用してください)。
NET.FNC / MEM.FNC は m68k-xelf-gcc (elf2x68k) でビルドします
(例: `m68k-xelf-gcc -o MEM.FNC memfnc.s memfnc.c`)。

## 注意

- PIlib.x / PCM8A.X / TCP/IP ドライバ本体は含まれていません。
  各配布元から入手してください。
- .bas / .kob ファイルは Shift_JIS です。
- 無保証です。十分なテストを行っていない部分があるため、
  不具合があるかもしれません。

## ライセンス

ライセンスは設定していません。自由に使用・改変・再配布して
かまいません。無保証です。本ソフトウェアの使用により生じた
いかなる損害についても、作者は責任を負いません。

## 作者

ShirohSuzuki
