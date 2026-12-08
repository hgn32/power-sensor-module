# 製作ガイド(発注 → 組み立て → 設置)

## 1. JLCPCB に発注する

入稿ファイル: [kicad/power-sensor-4ch/production/](../kicad/power-sensor-4ch/production/)

| ファイル | 用途 |
|---|---|
| gerber_power-sensor-4ch.zip | 基板(ガーバー + ドリル) |
| BOM_JLCPCB.csv | 実装部品リスト(LCSC 部品番号付き) |
| CPL_JLCPCB.csv | 部品の座標・回転 |

### 基板の設定

| 項目 | 設定 |
|---|---|
| Layers | 2 |
| PCB Thickness | 1.6mm |
| PCB Color | Green |
| Surface Finish | LeadFree HASL(Economic PCBA は OSP 非対応) |
| その他 | 既定のまま |

### PCB Assembly の設定

| 項目 | 設定 |
|---|---|
| PCBA Type | Economic(この基板は片面実装・BGA なしなので Economic で十分。Standard より安い) |
| Assembly Side | Top Side |
| Tooling holes | Added by JLCPCB |
| Parts Selection | By Customer |

1. BOM と CPL をアップロードし、「Process BOM & CPL」で全部品(13 種)が照合されることを確認する
2. 配置ビューアーで向きを確認する
   - **トリマー(R9〜R12)**: 本体がシルクの枠(縦長)に収まっていること
   - **3.5mm ジャック**: 差し込み口が基板の下辺を向いていること
   - **LED**: カソード側がシルクの閉じた側に合っていること
3. Product Description(通関用)は「Sensor / Controller / Precision Instrument → Current Sensor」が近い

> CPL のトリマーは、JLC の部品モデルに合わせて座標を 2 番ピン(本体の中心)、回転を KiCad + 180° にしてある。
> 基板を編集して CPL を作り直す場合は、同じ補正を入れて配置ビューアーで確認すること。

### 届いた状態

XIAO とオプション部品以外は実装済みで届く。自分で付ける部品は [bom.md](bom.md) の「自分で取り付ける部品」を参照。

## 2. 組み立て

### 単体(4ch)で使う場合

1. XIAO ESP32C6 にピンヘッダ(1×7 × 2)をはんだ付けし、基板の U1 に USB-C が基板の下辺を向く向きで差し込んではんだ付けする
2. 30A 以上を測る ch があれば、その ch の R5〜R8(30A OP)に 51Ω を付ける(SMD 1206 でもリード抵抗でもよい)
3. USB-C をつなぎ、緑の LED(PWR)が点灯することを確認する

### スタック(8〜16ch)で使う場合

1 枚目は単体と同じ。2 枚目以降は次のようにする。

1. **XIAO は付けない**(電源と I2C はバスから受け取る)
2. **I2C アドレスを変える**: R23(0Ω、0x48)を外し、R24〜R26 のどれか 1 つに 0Ω を付ける(またははんだでブリッジ)

   | 基板 | 付ける抵抗 | アドレス |
   |---|---|---|
   | 1 枚目 | R23(出荷時のまま) | 0x48 |
   | 2 枚目 | R24 | 0x49 |
   | 3 枚目 | R25 | 0x4A |
   | 4 枚目 | R26 | 0x4B |

3. **バスをつなぐ**: 前の基板の J3(OUT)と次の基板の J2(IN)を 6 芯ケーブルでつなぐ。ピンは同じ番号どうし(3V3 / GND / SDA / GND / SCL / GND)
4. ESPHome 設定に ADS1115 とチャンネルを追加する([firmware/esphome/power-sensor-4ch.yaml](../firmware/esphome/power-sensor-4ch.yaml) 冒頭のコメント参照)

## 3. ファームウェアを書き込む

1. `firmware/esphome/secrets.yaml.example` を `secrets.yaml` にコピーし、Wi-Fi などの値を書き換える
2. 設定を確認して書き込む(初回は USB-C で書き込み、2 回目以降は OTA でもよい)

   ```bash
   cd firmware/esphome
   esphome config power-sensor-4ch.yaml
   esphome run power-sensor-4ch.yaml
   ```

3. ログで I2C スキャンの結果に ADS1115 のアドレス(0x48 など)が出ることを確認する
4. Home Assistant の ESPHome 統合でデバイスを追加する

## 4. 校正と設置

1. CT クランプを測りたい回路の電線(1 本)に取り付け、3.5mm プラグを基板の CH1〜CH4 に挿す
2. トリマーとソフトウェアの校正を行う([calibration.md](calibration.md))
3. ケースを使う場合は [case/](../case/) の STL を印刷して組み込む

> 分電盤の作業(CT クランプの取り付け)は、感電の危険がない範囲で行うこと。カバーを外す必要がある作業は電気工事士に依頼する。
