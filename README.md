# Android 開発用 ワンコマンド・インストールツールキット

ゲーム開発中に「APKをUSBで転送 → スマホで手動インストール」を毎回やるのは大変です。
このツールキットを使うと、**PCから1コマンドでビルド済みAPKをインストール（＆起動）**できます。

ファイルをスマホへコピーする必要も、スマホ側でタップする必要もなくなります。

---

## 1. 一度だけやる準備（ここがセキュリティの正体）

Androidは安全のため、初期状態ではPCからの操作・インストールを禁止しています。
以下を有効にすると「PCに主導権を渡す」ことができます。

### ① 開発者向けオプションを有効化
1. スマホの **設定 → デバイス情報** を開く
2. **ビルド番号** を **7回連続でタップ**
3. 「これでデベロッパーになりました」と表示されればOK

### ② USBデバッグを有効化
1. **設定 → システム → 開発者向けオプション** を開く
2. **USBデバッグ** をオンにする

### ③ PCを許可する（最重要）
1. USBケーブルでスマホとPCを接続する
2. スマホに **「このパソコンからのUSBデバッグを許可しますか？」** と表示される
3. **「このパソコンを常に許可する」にチェック** を入れて **「許可」** をタップ

> このダイアログを許可しないと、PC側で何をしても弾かれます。
> 一度許可すれば、次回からは自動でつながります。

---

## 2. PC側に `adb` を入れる

`adb`（Android Debug Bridge）は Google公式の「Platform Tools」に含まれています。

### Windows
```powershell
winget install Google.PlatformTools
```
または https://developer.android.com/tools/releases/platform-tools からZIPをダウンロードして解凍し、
そのフォルダにPATHを通します。

### Mac
```bash
brew install android-platform-tools
```

### Linux (Debian / Ubuntu)
```bash
sudo apt install android-tools-adb
```

### 接続確認
スマホをUSB接続した状態で:
```bash
adb devices
```
`device` と表示されればOK（`unauthorized` の場合は手順①〜③の③をやり直し）。

---

## 3. 使い方（毎回これだけ）

### Mac / Linux
```bash
./scripts/install-apk.sh path/to/your-game.apk
```

### Windows
```bat
scripts\install-apk.bat path\to\your-game.apk
```

これだけで「上書きインストール」まで完了します。

### インストール後に自動でアプリを起動したい
パッケージ名（例: `com.yourcompany.yourgame`）を2つ目の引数に渡します。

```bash
./scripts/install-apk.sh path/to/your-game.apk com.yourcompany.yourgame
```

> パッケージ名が分からない場合は、APKに対して次を実行すると調べられます:
> ```bash
> aapt dump badging your-game.apk | grep package
> ```

---

## 4. ビルドと連結して「全自動」にする

ビルドコマンドの後ろに `&&` でつなぐと、**ビルド → インストール → 起動** が一気に走ります。

```bash
# 例: Gradle でビルドして、できたAPKを即インストール＆起動
./gradlew assembleDebug && \
  ./scripts/install-apk.sh app/build/outputs/apk/debug/app-debug.apk com.yourcompany.yourgame
```

毎回これを打つのが面倒なら、`Makefile` やシェルのエイリアスに登録しておくと便利です。

---

## 5. USBケーブルを無くしたい（無線接続・任意）

Android 11以降なら、最初の1回だけUSB接続すれば、その後はWi-Fiで無線インストールできます。

```bash
# スマホとPCが同じWi-Fiにある状態で、USB接続したまま:
adb tcpip 5555
adb connect <スマホのIPアドレス>:5555
# 以降はUSBを抜いてもOK
```
スマホのIPアドレスは「設定 → Wi-Fi → 接続中のネットワーク詳細」で確認できます。

---

## よくあるトラブル

| 症状 | 対処 |
| --- | --- |
| `adb devices` に何も出ない | USBケーブルが「充電専用」かも。データ転送対応のケーブルに変える |
| `unauthorized` と出る | スマホの許可ダイアログで「許可」を押す。出ない場合はUSBデバッグをオフ→オンで再表示 |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | 署名違いの同名アプリが入っている。`adb uninstall <パッケージ名>` してから入れ直す |
| `adb: command not found` | PATHが通っていない。手順2をやり直す |
