# hls

iPhone 向けの最小 HLS プレイヤー。

## 仕組み

`Documents` を **GCDWebServer**（[yene/GCDWebServer](https://github.com/yene/GCDWebServer)、オリジナルは swisspol/GCDWebServer）で
ループバック HTTP として配信し、AVPlayer には `http://127.0.0.1:<port>/<file>.m3u8` を渡します。
WLM3U などと同じ方式で、`.m3u8` と相対パスの `.ts` セグメントをローカルから確実に再生できます。

## 使い方

1. Files アプリ →「iPhone 上」→ **hls** フォルダ（= アプリの `Documents`）に `.m3u8` と `.ts` 等を入れる
2. アプリを開くと `.m3u8` / `.m3u` の一覧が出るのでタップして再生
3. 左上の「閉じる」で一覧に戻る

セグメントは `.m3u8` からの相対パスで解決されます（`Documents` 直下、またはその下のサブフォルダ）。

## ビルド（GitHub Actions）

`.github/workflows/build.yml` が `main` への push と手動実行で動き、未署名の `hls-unsigned.ipa` を Artifact に出力します。
実機に導入する場合は AltStore / Sideloadly 等で署名し直してください。

ローカルで確認する場合:

```sh
xcodebuild -project hls.xcodeproj -scheme hls -configuration Release -sdk iphoneos \
  -derivedDataPath .build CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
```
