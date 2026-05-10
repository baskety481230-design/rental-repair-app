# 賃貸管理 修理依頼アプリ

オーナー向けモバイルアプリ（iOS / Android）と管理会社向けWeb管理画面を、**同一の Flutter コードベース**で実装したポートフォリオ作品です。

> モック実装で完全に動作するため、Firebase の設定をしなくてもすぐに起動できます。実運用には `lib/data/repositories.dart` を Firebase 実装に差し替えてください。

---

## 主な機能

### オーナー向けモバイル
- ホームダッシュボード（対応中の依頼数・未払い・物件数の集約）
- 修理依頼の作成（カテゴリ・緊急度・写真/動画添付）
- 修理依頼の一覧（検索・ステータスフィルタ）
- 修理依頼の詳細（タイムライン、業者情報、関連請求）
- 管理会社との有人チャット（リアルタイム風、自動返信モック付き）
- アプリ内通知センター（ベルアイコン + 未読バッジ）
- 物件一覧・物件詳細（修理履歴・点検履歴・契約情報をまとめて閲覧）
- 契約情報・請求書・点検履歴の閲覧
- ライト / ダーク / システム連動 のテーマ切替

### 管理会社向け Web 管理画面
- サイドバー型ダッシュボード（KPI カード、優先度高い依頼、カテゴリ別件数）
- 修理依頼の一覧・絞り込み・詳細パネル（ステータス更新・業者割当・通知送信）
- オーナー一覧・詳細
- 全オーナーとのチャット管理

---

## 使用技術

| カテゴリ | 採用技術 |
|---|---|
| Framework | **Flutter 3.27+** （Material 3 / Adaptive） |
| 状態管理 | **flutter_riverpod 2.6** |
| ルーティング | **go_router 14** |
| 国際化 / 書式 | intl（日本語ロケール） |
| フォント | Google Fonts（Noto Sans JP） |
| ファイル選択 | file_picker |
| ローカルストレージ | shared_preferences |
| 動作対象 | iOS / Android / Web（同一コードベース） |

---

## ディレクトリ構成

```
lib/
├── main.dart                       エントリポイント
├── app/
│   ├── app.dart                    MaterialApp.router
│   ├── router.dart                 go_router 設定（kIsWeb で初期画面分岐）
│   ├── theme.dart                  Material 3 ライト/ダーク
│   └── constants.dart
├── core/formatters.dart            通貨・日時の整形
├── data/
│   ├── models.dart                 ドメインモデル全種
│   ├── mock_data.dart              ダミーデータ
│   └── repositories.dart           Repository 抽象レイヤ（Firebase 差替対応）
├── providers/providers.dart        Riverpod Provider 一式
├── shared/widgets/app_widgets.dart 再利用 UI コンポーネント
└── features/
    ├── auth/                       ログイン
    ├── shell/                      モバイル底部ナビ + 通知ベル
    ├── dashboard/                  ホーム
    ├── repairs/                    修理依頼 一覧/詳細/新規
    ├── chat/                       チャット 一覧/ルーム
    ├── notifications/              通知センター
    ├── properties/                 物件 一覧/詳細
    ├── contracts/                  契約情報
    ├── invoices/                   請求書
    ├── inspections/                点検履歴
    ├── settings/                   マイページ・設定
    └── admin/                      Web 管理画面（同一コードベース）
```

---

## セットアップ手順

### 1. Flutter SDK のインストール（未インストールの場合）

公式サイト https://docs.flutter.dev/get-started/install からインストール。Windows の場合、PATH に `flutter\bin` を通してください。

```bash
flutter --version
# Flutter 3.27.0 以降であることを確認
```

### 2. プラットフォーム用ディレクトリの生成

このリポジトリには `lib/` のみ含まれています。以下のコマンドで、既存の `pubspec.yaml` と `lib/` を保持したまま、各プラットフォームの雛形を生成します。

```bash
cd C:\Users\seira\Projects\rental_repair_app
flutter create . --org com.example.rentalrepair --platforms=ios,android,web
```

### 3. 依存関係の取得

```bash
flutter pub get
```

### 4. 起動

#### モバイル（オーナー側アプリ）

```bash
flutter run                          # 接続中のデバイス/エミュレータ
flutter run -d emulator-5554         # 特定のデバイス指定
```

#### Web（管理会社側ダッシュボード）

```bash
flutter run -d chrome
```

Web で起動すると、ログイン後に自動的に管理画面 `/admin` にリダイレクトされます。

### 5. ビルド

```bash
flutter build apk --release          # Android
flutter build ios --release          # iOS（Mac 必要）
flutter build web --release          # Web
```

---

## デモログイン

ログイン画面で **任意のメール/パスワード** を入力すると進めます。
- モバイル起動時のデフォルト: `owner@example.com` / `demo1234` （オーナータブ）
- Web 起動時のデフォルト: `admin@example.com` / `demo1234` （管理会社タブ）

「オーナー」「管理会社」タブで切り替えて、それぞれの画面を確認できます。

---

## Firebase への移行ガイド

現状はインメモリのモックですが、本番運用では Firebase に差し替える想定です。以下の手順で移行できます。

### 1. 依存追加

`pubspec.yaml` に以下を追加：

```yaml
dependencies:
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.0
  cloud_firestore: ^5.4.0
  firebase_storage: ^12.3.0
  firebase_messaging: ^15.1.0
```

### 2. Firebase プロジェクト設定

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

これで `lib/firebase_options.dart` が生成されます（**`.gitignore` で除外済み**）。

### 3. main.dart で初期化

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

### 4. リポジトリ実装の差し替え

`lib/data/repositories.dart` の各クラス（`AuthRepository`, `RepairRepository`, `ChatRepository` など）を Firestore / FirebaseAuth / FirebaseStorage で再実装します。

`lib/providers/providers.dart` の Provider はそのまま（インターフェイス維持）。

### 5. Firestore コレクション設計（推奨）

```
users/{userId}                  AppUser
properties/{propertyId}         Property
repairs/{requestId}             RepairRequest（attachments は Storage URL 配列）
repairs/{requestId}/messages/   ChatMessage（サブコレクション）
notifications/{notificationId}  AppNotification
contracts/{contractId}
invoices/{invoiceId}
inspections/{inspectionId}
```

### 6. Storage 構造（推奨）

```
repairs/{requestId}/{uuid}_{filename}    画像・動画
```

クライアントから直接アップロードし、URL を Firestore の `attachments` フィールドに保存。

### 7. セキュリティルール（最小要件）

```
match /repairs/{id} {
  allow read: if request.auth.uid == resource.data.ownerId
              || isAdmin(request.auth.uid);
  allow create: if request.auth != null;
  allow update: if isAdmin(request.auth.uid);
}
```

---

## 情報流出対策（実装済み）

- **API キー / シークレットを一切ハードコードしない**: `--dart-define` で起動時に注入する想定
- **`.gitignore`** で以下を除外:
  - `lib/firebase_options.dart`（Firebase 設定値含む）
  - `**/google-services.json`, `**/GoogleService-Info.plist`
  - `.env*`
  - `**/*.keystore`, `key.properties`
- **Firebase 認証** に依存し、独自パスワード保管はしない設計
- **Firestore Security Rules** で読み書きを `auth.uid` ベースで制限する前提
- 添付ファイルは Firebase Storage の **署名付き URL** で参照する想定（モックでは name のみ保持）
- ログには PII を出力しない（`avoid_print` lint 有効）

---

## ポートフォリオ向けアピールポイント

1. **同一コードベースでクロスプラットフォーム** — モバイル・Webを `kIsWeb` で出し分ける構成
2. **クリーンアーキテクチャ** — Repository / Provider / UI の3層分離で、Firebase 差替が1ファイル変更で済む
3. **Material 3 設計** — `ColorScheme.fromSeed` ベースの統一感ある配色、ライト/ダーク両対応
4. **アクセシブルな UI** — Noto Sans JP・適切なコントラスト・タップ領域
5. **状態管理に Riverpod** — `Provider` / `StreamProvider` / `Notifier` を適材適所
6. **リアルタイム風 UX** — `StreamController` ベースのモックで本番想定と同じインターフェイス
7. **責務の分離** — feature 別ディレクトリで他開発者が触りやすい

---

## 今後の拡張アイデア

- [ ] Firebase Authentication / Firestore / Storage への接続
- [ ] FCM プッシュ通知（モバイル両OS）
- [ ] AI チャットボット（FAQ自動応答）
- [ ] 業者ダッシュボード（3者目のロール）
- [ ] 決済連携（Stripe / 楽天ペイ）
- [ ] PDF 請求書出力
- [ ] スマートロック・IoT センサー連携
- [ ] 多言語対応（英語、中国語、ベトナム語）
- [ ] ユニット / ウィジェット / インテグレーションテスト
- [ ] GitHub Actions による CI/CD

---

## ライセンス

ポートフォリオ用途。商用利用は別途協議。
