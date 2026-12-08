# CLAUDE.md

このファイルは Claude Code がこのリポジトリで作業する際のガイド。

## プロジェクト概要

CT クランプで分電盤の電流を測り、ESPHome 経由で Home Assistant に取り込む 4ch 基板(XIAO ESP32C6 + ADS1115、スタックで最大 16ch)。仕様は [docs/spec.md](docs/spec.md)。

## 構成

- `kicad/power-sensor-4ch/` — KiCad 10 プロジェクト。フットプリントは `ps4ch.pretty/`、シンボルは `ProPrj_pow-easyedapro.kicad_sym`
- `kicad/power-sensor-4ch/production/` — JLCPCB 入稿ファイル(ガーバー zip、BOM_JLCPCB.csv、CPL_JLCPCB.csv、BOM_hand_solder.csv)
- `firmware/esphome/` — ESPHome 設定(`power-sensor-4ch.yaml` + チャンネル定義 `ct-channel.yaml`)
- `case/` — OpenSCAD ケースと STL
- `docs/` — 仕様書、BOM、製作ガイド、校正手順

## KiCad

- コマンドラインは `kicad-cli`(ERC: `sch erc`、DRC: `pcb drc --schematic-parity`、出力: `pcb export gerbers/drill/pos`、`pcb render`)
- 基板を変更したら ERC/DRC を通し、`production/` と `view/` の画像を作り直す
- CPL のトリマー(R9〜R12)は JLC の部品モデルに合わせて、座標を 2 番ピン、回転を KiCad + 180° に補正している。作り直すときも同じ補正を入れる
- DNP(J2/J3、R5〜R8、R24〜R26、U1)は JLC の BOM/CPL に入れない

## ESPHome / 校正

- 校正値(`cal_v` / `cal_a`)は個体ごとに実測で決める値。設定を触るときは、校正値がハードコードされている前提を忘れないこと([docs/calibration.md](docs/calibration.md))
- ADS1115 の gain は 4.096 固定(1.65V バイアスのため)

## ドキュメント

- 一般公開向けに書く。個人の設置環境や設計の経緯(いつ何を変えたか)は書かない
- 図(ブロック図など)は Draw.io で再編集できる SVG(`content` 属性に mxfile を埋め込む)で作り、Markdown から `![説明](図.svg)` で埋め込む
