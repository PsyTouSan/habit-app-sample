[English](README.en.md) | 日本語

# 習慣化アプリサンプル ayumion

勉強や運動など、続けたい行動を習慣にするための Flutter アプリです。
YouTube チャンネル「**さいころん / Psy: Kolon**」で紹介している、制作過程のサンプルコードです。

## 制作過程の動画

制作過程に関する動画を以下に示します。


- 【Flutter × AI】AIなら誰でもアプリを作れるという考えは甘い？　習慣化アプリをサンプルに試してみる【仕様決定編】
  - https://youtu.be/hSsUEIWLjVU

- 【Flutter × AI】習慣化アプリ完成！？ テストでAIを制御するやり方を試してみた！【実装編】
  - https://youtu.be/-M2AzNFQ-mo


## このアプリについて

短い動画や SNS のように、すぐ強い刺激が得られるものに慣れて、地道な作業に手を付けにくくなった人を想定しています。
モチベーションに頼らず、次の一手をあらかじめ決めておくことで、「まず手を付ける」ための判断を減らします。

- **目標を段階に分ける**：最終的に目指す姿（メインターゲット）と、その途中にあるハードルの低い姿（サブターゲット）を決め、それぞれに実際に行う一手（アクション）を設定します。
- **サボっても責めない**：やらなかった日に罰は与えません。未完了が続いたときは、目標のほうを少し下げて、また手を付けられる状態に戻します（救済）。
- **進み具合が分かる**：連続回数、達成割合、カレンダー上の実施状況を自動で計算して表示します。
- **リマインダー**：アクションを始める少し前に、端末内の通知でお知らせします。
- **5言語対応**：英語、日本語、アラビア語、スペイン語、ポルトガル語。アラビア語では画面の左右が反転します。

データはすべて端末内に保存します。外部サーバーとの通信やアカウント登録はありません。

## AI を活用した開発について

このアプリは、次の AI ツールを使って開発しました。

- Claude（Anthropic）
- Cursor
- Grok（xAI）

AI に渡した主な指示は [prompts/](prompts/) に残しています。読み方と開発の流れは [prompts/README.md](prompts/README.md) にまとめています。

## 使用技術

| 分類 | 内容 |
| --- | --- |
| フレームワーク | Flutter 3.41 / Dart 3.11 |
| 状態管理 | Riverpod（hooks_riverpod / riverpod_generator）、flutter_hooks |
| データクラス | freezed / json_serializable |
| ローカル DB | drift |
| 画面遷移 | go_router |
| 通知 | flutter_local_notifications |
| テスト | flutter_test、Patrol（通知の結合テスト） |

設計はクリーンアーキテクチャをもとにしており、機能（集約）ごとに `domain / application / infrastructure / presentation` の4層に分けています。

## フォルダ構成

```
.
├── ayumion/        Flutter アプリ本体
│   ├── lib/
│   │   ├── app/        起動、画面遷移、テーマ、DB
│   │   ├── features/   機能ごとのコード（main_target / scheduled_session / user）
│   │   ├── shared/     機能をまたぐドメインと基盤
│   │   └── l10n/       翻訳ファイル
│   ├── test/           単体テスト・ウィジェットテスト
│   └── patrol_test/    実機・エミュレーターでの結合テスト
├── docs/           要求仕様、ドメイン設計、ER 図、UI、技術仕様
└── prompts/        開発時に AI へ渡した指示の記録
```

## 動かし方

[Flutter](https://docs.flutter.dev/get-started/install) 3.41 以上をインストールしてから、次を実行します。

```sh
cd ayumion
flutter pub get
flutter run
```

自動生成コード（`*.g.dart`、`*.freezed.dart`）もリポジトリに含めているため、そのまま実行できます。モデルを変更したときは、次で作り直してください。

```sh
dart run build_runner build --delete-conflicting-outputs
```

テストは次で実行できます。

```sh
flutter test
```

## ドキュメント

アプリの仕様は [docs/](docs/) にまとめています。

- [要求仕様](docs/習慣化アプリ開発要求仕様設計.md)
- [ドメイン設計](docs/習慣化アプリ開発ドメイン設計.md)
- [ER 図](docs/習慣化アプリ開発ER.md)
- [UI](docs/習慣化アプリ開発UI.md)
- [技術仕様](docs/習慣化アプリ開発技術仕様.md)

## Issue と Pull Request について

このリポジトリは、動画の参考資料としてサンプルを公開するためのものです。Issue と Pull Request は受け付けていません。
ライセンスの範囲内で、フォークや改変は自由に行っていただけます。

## ライセンス

[MIT License](LICENSE) © 2026 さいころん / Psy: Kolon
