# hls

iPhone 向けの最小 HLS プレイヤー。

## 使い方

1. Files アプリ → 「iPhone 上」→ **hls** フォルダ（= アプリの `Documents`）に `.m3u8` / `.m3u` を入れる
2. アプリを開くと一覧が出るのでタップして再生
3. 左上の「閉じる」で一覧に戻る

相対パスのメディアセグメント（`.ts` など）を使う場合は、`.m3u8` と同じフォルダに置いてください。

## ビルド（GitHub Actions）

`.github/workflows/build.yml` が `main` への push と手動実行で動き、未署名の `hls-unsigned.ipa` を Artifact に出力します。
実機に導入する場合は AltStore / Sideloadly 等で署名し直してください。

ローカルで確認する場合:

```sh
xcodebuild -project hls.xcodeproj -target hls -configuration Release -sdk iphoneos \
  -derivedDataPath .build CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
```
