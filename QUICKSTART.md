# クイックスタート

**Flutter SDK インストール済み・依存関係取得済み・Webビルド成功確認済み** の状態です。
すぐに起動できます。

---

## ✅ 完了済み（自動セットアップ）

- Flutter SDK 3.41.9 stable を `C:\Users\seira\flutter\` に展開
- プラットフォーム雛形（Android / Web）を生成
- 全依存パッケージ取得（77 packages）
- `flutter analyze` 通過（エラー・警告ゼロ）
- `flutter test` 通過
- `flutter build web --release` 成功（60.8秒・`build\web\` に出力）

---

## 起動方法

### Web（管理会社向けダッシュボード） — 推奨・即起動

```powershell
# このセッションだけ Flutter を PATH に追加
$env:Path = "C:\Users\seira\flutter\bin;" + $env:Path

cd C:\Users\seira\Projects\rental_repair_app
flutter run -d chrome
```

ブラウザが起動し、ログイン画面が表示されます。
- 自動入力された `admin@example.com` / `demo1234` のまま「サインイン」ボタンをクリック
- 管理画面（サイドバー型ダッシュボード）が表示されます

### モバイル（オーナー向けアプリ）

Android デバイスまたはエミュレータが必要です（Android Studio が別途必要）。

```powershell
flutter run -d <device-id>
```

接続中のデバイス確認: `flutter devices`

### ビルド成果物の閲覧（Web デプロイ用）

```powershell
# 事前にビルド済み: build\web\
cd C:\Users\seira\Projects\rental_repair_app\build\web
python -m http.server 8000
# ブラウザで http://localhost:8000
```

---

## Flutter を恒久的に PATH に追加（推奨）

PowerShell を **管理者権限で起動** して:

```powershell
[Environment]::SetEnvironmentVariable(
  "Path",
  [Environment]::GetEnvironmentVariable("Path", "User") + ";C:\Users\seira\flutter\bin",
  "User"
)
```

新しいシェルから `flutter --version` で確認できます。

---

## ログイン情報

ログイン画面で**任意のメール/パスワード**でサインインできます（デモモード）。

| シーン | デフォルト値 |
|---|---|
| Web 起動時 | `admin@example.com` / `demo1234`（管理会社ロール） |
| モバイル起動時 | `owner@example.com` / `demo1234`（オーナーロール） |

「オーナー」「管理会社」タブで切り替え可能です。

---

## トラブルシューティング

### `flutter pub get` が失敗
```powershell
flutter clean
flutter pub get
```

### `flutter run -d chrome` でブラウザが開かない
Chrome がインストールされていることを確認:
```powershell
flutter doctor -v
```

### Android 用に追加でセットアップしたい
Android Studio をインストール → SDK Manager で Android SDK セットアップ → `flutter doctor` の指示に従う

### iOS で実行したい
Mac 環境必須。Windows では実行不可。

---

## 主な構成

| 項目 | 値 |
|---|---|
| Flutter | 3.41.9 stable |
| Dart | 3.11.5 |
| 依存パッケージ | 77 |
| 対応プラットフォーム | Android / Web |
| Web ビルドサイズ | `build\web\` 参照 |

詳細は [README.md](README.md) を参照。
