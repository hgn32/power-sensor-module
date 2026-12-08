# 電力センサー 4ch 基板(CT クランプ + ESPHome)

分電盤のブレーカーごとの電流を CT クランプで非接触測定し、ESPHome 経由で Home Assistant に取り込むための基板。
1 枚で 4ch、スタックして最大 16ch まで拡張できる。

![基板(3D)](kicad/power-sensor-4ch/view/pcb_3d_top.png)

## 特徴

- **XIAO ESP32C6 + ADS1115(16bit)** で 4ch の電流を測定。ESPHome の `ct_clamp` でそのまま使える
- **CT クランプ SCT-013-000 を 3.5mm ジャックで直結**。ケーブルの加工は不要
- **ch ごとに測定レンジを調整**: 多回転トリマーで微調整、51Ω の追加で 30A 以上(主幹 L1/L2 など)にも対応
- **スタック可能**: 6 芯ケーブルで基板をつなぎ、I2C アドレスを変えて最大 4 枚(16ch)
- **ケーブルは 1 辺にまとめて出る**: CT ジャック 4 個と USB-C がすべて基板の下辺
- **XIAO とオプション以外は JLCPCB の PCBA で実装済み**で届く(入稿ファイル同梱)
- 3D プリント用ケース(OpenSCAD)付き

## 構成

| 項目 | 内容 |
|---|---|
| マイコン | Seeed Studio XIAO ESP32C6 |
| AD コンバータ | ADS1115(16bit, 4ch)× 1/枚、I2C 0x48〜0x4B |
| センサー | CT クランプ SCT-013-000(YHDC)× 4/枚 |
| 測定レンジ | 標準 約 15〜23A / 30A OP 約 28〜69A(トリマーで調整) |
| 電源 | USB-C 5V(XIAO) |
| 基板 | 81 × 54mm、2 層 |
| ファームウェア | ESPHome |

![ブロック図](docs/images/block-diagram.svg)

## ディレクトリ

| パス | 内容 |
|---|---|
| [kicad/power-sensor-4ch/](kicad/power-sensor-4ch/) | KiCad プロジェクト(回路図・基板・フットプリント) |
| [kicad/power-sensor-4ch/production/](kicad/power-sensor-4ch/production/) | JLCPCB 入稿ファイル(ガーバー、BOM、CPL) |
| [kicad/power-sensor-4ch/view/](kicad/power-sensor-4ch/view/) | 回路図 PDF/PNG、基板の 3D 画像 |
| [firmware/esphome/](firmware/esphome/) | ESPHome 設定 |
| [case/](case/) | 3D プリント用ケース(OpenSCAD、STL) |
| [docs/](docs/) | ドキュメント |

## ドキュメント

- [docs/spec.md](docs/spec.md) — 仕様書(回路、測定レンジ、ピン割り当て、スタック)
- [docs/bom.md](docs/bom.md) — 部品リスト
- [docs/build-guide.md](docs/build-guide.md) — 製作ガイド(JLCPCB 発注、組み立て、書き込み)
- [docs/calibration.md](docs/calibration.md) — 校正手順
- [case/README.md](case/README.md) — ケース

## 注意

- 分電盤の中の作業には感電の危険がある。CT クランプは電線を挟むだけで取り付けられるが、カバーを外す必要がある作業は電気工事士に依頼すること
- 電圧は測らず、想定電圧 × 電流で電力を近似している

## 謝辞

回路構成と校正手法は [maky-ba さんのブログ記事](https://maky-ba.hatenablog.com/entry/2025/10/08/055950) を参考にした。

## ライセンス

[MIT License](LICENSE)
