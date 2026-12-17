# Ambient Lite 開発用

Minecraft Java Edition 1.21.1・26.4向けのIrisシェーダーパックです。オーバーワールドの影、空、霧、水面を描画します。1.2.0では1.1.0の色と水面表現、120ブロックの影の範囲を保ち、影マップとブルームの描画負荷を下げました。

## ビルド

PowerShell 7でルートから実行します。

```powershell
pwsh -NoProfile -File ./tools/Build-ShaderPack.ps1
```

`VERSION` のバージョンで、Irisにそのまま読み込める `dist/Ambient-Lite-<version>.zip` が作成されます。ZIPをMinecraftインスタンスの `shaderpacks` に置き、ビデオ設定のシェーダーパック画面から選択します。

## 実機確認

### Minecraft 26.4

Java 25、Fabric Loader 0.20.1、Iris 1.12.4、Sodium 0.9.4の構成で、実機検証済みの1.2.0 ZIPを使用できます。Windows 11とRadeon 680Mで、Vulkan・DXGI表示・VSyncを有効にしてオーバーワールドの空、遠景の霧、水面の反射を確認しました。静止した夕景では1600×900で60 FPSを表示しました。

### Minecraft 1.21.1

Minecraft Java Edition 1.21.1、Fabric Loader 0.16.14、Iris 1.8.8、Sodium 0.6.13で確認しました。Ryzen 7 6800HとRadeon 680M、1920×1080、描画距離10チャンク、シミュレーション距離6チャンク、VSyncオフ・FPS上限なしの条件で、1.1.0と1.2.0を同じセッションで比較しました。

| 場面 | 1.1.0 平均FPS | 1.2.0 平均FPS | 1.2.0 フレーム時間 P99 |
|---|---:|---:|---:|
| 夕景 | 150.3 | 172.8 | 6.97 ms |
| 昼の水辺 | 126.1 | 137.1 | 8.81 ms |
| 雨天 | 133.8 | 157.2 | 7.56 ms |
| 夜景 | 135.2 | 148.1 | 8.10 ms |
| 午後の影 | 128.2 | 140.8 | 8.34 ms |
| 水辺を移動 | 111.3 | 137.0 | 10.22 ms |
