# OneNote Skills 日本語ガイド

[English](README.md) · **[12スキル一括版](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/OneNote-Skills.zip)** · [セットアップのみ](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/OneNote-Setup.zip) · [v1.2.0](https://github.com/takahideyamano/onenote-skills/releases/tag/v1.2.0)

「写真展の準備、次は何をするんだっけ？」と新しいチャットで聞くと、前回の決定や次の作業をOneNoteから探せます。Codex、Claude、Microsoft 365 Copilot Coworkに対応しています。メモを1件だけ残したり読んだりする場合は、初期設定を省いて [`onenote-knowledge-capture`](skills/onenote-knowledge-capture/SKILL.md) を使えます。

## はじめに

1. [スキルを登録](#登録方法)し、新しいチャットで「`$onenote-setup` を使ってOneNoteをセットアップしてください」と伝えます。Claude Codeでは `/onenote-setup` で始めます。
2. ノートブックを選んで共有範囲を確認し、用途と次回からの参照・保存方法を伝えます。セクションを選んだり、名前を考えたりする必要はありません。
3. 承認が必要な場合は、ノートブックの変更内容をまとめて確認します。自動参照を使う場合は、[個人用指示](skills/onenote-setup/references/continuity.md)の登録先と文面を別途確認し、登録を承認するか、自分で貼り付けるか、今回は見送るかを選びます。未設定でも、依頼すればメモを参照できます。

**記録の保存先**

既存の運用ガイドと引き継ぎメモは、同じセクションにあってもそのまま使います。作成権限があれば、足りないセクションやページだけを作成します。名前は自動で決まりますが、希望の名前も指定できます。新しい保存先を指定した場合、元のページは変更しません。

| 標準のセクション名 → ページ名 | 記録する内容 |
| --- | --- |
| **ドキュメント → 00 運用ガイド** | 参照先、記録する内容、除外する内容 |
| **メモリ → 引き継ぎメモ** | 決定事項、進捗、次の作業 |

ガイドだけを作る場合は「メモリ」を作成しません。「スキル」セクションを作るのは、繰り返し使う具体的な手順の保存を依頼したときだけです。

**次回からの参照・保存方法**

| 使い方 | 参照するタイミング | 記録するタイミング |
| --- | --- | --- |
| **自動参照・自動保存** | 以前の作業や決定が役立つとき | 許可した範囲で、決定事項や進捗、次の作業が確定したとき |
| **自動参照・保存前に確認** | 以前の作業や決定が役立つとき | 保存内容を承認したとき、またはその内容の保存を依頼したとき |
| **手動** | 依頼したとき | 依頼したとき |

**すでに運用ガイドがある場合**は、独自の変更を残して登録済みのスキルを更新し、新しいチャットで次のように依頼します。

> $onenote-setup で今の設定を点検してください。既存の運用ガイドと引き継ぎメモを再利用し、指定した話題の自動参照と自動保存を設定してください。

**動作確認**には、引き継ぎメモだけに次の作業が書いてある話題を選びます。別の新しいチャットで、たとえば次のように聞いてください。

> 写真展の準備の続きです。次の作業とその根拠を教えてください。今回は変更しないでください。

該当ページを実際に読んだ記録と、回答の内容を確かめます。自動保存も試す場合は、テスト用の決定事項を一つ伝え、保存を頼まなくてもメモに1件だけ追加されるかを確認します。ほかのアプリでも使うには、それぞれでアクセス権と個人用指示の確認が必要です。

## スキル一覧

| 用途 | 登録名 | 依頼の例 |
| --- | --- | --- |
| セットアップ | [`onenote-setup`](skills/onenote-setup/SKILL.md) | 写真の練習記録を、次回も同じノートから再開できるように設定して。 |
| 記録・想起・訂正 | [`onenote-knowledge-capture`](skills/onenote-knowledge-capture/SKILL.md) | このメモから、写真のバックアップ手順とよくある失敗をまとめて。 |
| 調査と比較 | [`onenote-research-documentation`](skills/onenote-research-documentation/SKILL.md) | 旅行候補のページを読み、移動時間と費用を出典付きで比較して。 |
| 管理表とチェックリスト | [`onenote-database-designer`](skills/onenote-database-designer/SKILL.md) | 借りた本を返却期限順に並べ、期限が分からない本は分けて。 |
| 週の振り返り | [`onenote-weekly-project-digest`](skills/onenote-weekly-project-digest/SKILL.md) | 今週の英語学習を先週と比べて、続けたいことを一つ挙げて。 |
| 学期と講座 | [`onenote-organize-my-semester`](skills/onenote-organize-my-semester/SKILL.md) | この講座の案内から、提出期限と次に読む教材が分かる目次を作って。 |
| 会議と相談の準備 | [`onenote-meeting-prep`](skills/onenote-meeting-prep/SKILL.md) | 前回の家族会議のメモから、次の30分で決めることを整理して。 |
| プロジェクトの準備 | [`onenote-set-up-my-project`](skills/onenote-set-up-my-project/SKILL.md) | 初めての写真展に向けて、準備の順番と資料を一つのページにまとめて。 |
| 告知と発信の計画 | [`onenote-plan-marketing-campaigns`](skills/onenote-plan-marketing-campaigns/SKILL.md) | 写真展の案内を、チラシとSNSに分けて公開日から逆算して。 |
| チームの手引き | [`onenote-create-my-team-handbook`](skills/onenote-create-my-team-handbook/SKILL.md) | 読書会の新しい参加者に、参加方法と当日の流れを案内する手引きを作って。 |
| 技術Wiki | [`onenote-build-my-engineering-wiki`](skills/onenote-build-my-engineering-wiki/SKILL.md) | 開発環境の作り方と設計の判断理由をたどれる索引を作って。 |
| 仕様から実装計画へ | [`onenote-spec-to-implementation`](skills/onenote-spec-to-implementation/SKILL.md) | この検索機能の仕様を、実装する作業と受け入れテストに分けて。 |

`onenote-database-designer` はOneNoteの表、チェックリスト、リンクを使って管理表を作ります。自動集計やリレーションには対応していません。テキストだけの環境では見出しと箇条書きで整理します。

## 登録方法

[一括版](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/OneNote-Skills.zip)を展開し、使いたいスキルだけを登録します。同梱の `OneNote-Skills.html` で、用途別の依頼例と登録方法を確認できます。

| 環境 | 手順 |
| --- | --- |
| Codex | `skills/` 内の必要なフォルダーを `~/.agents/skills/` に置き、新しいチャットで `$onenote-setup` と指定します。 |
| Claude Code | 同じフォルダーを `~/.claude/skills/` に置き、`/onenote-setup` で呼び出します。 |
| Claude | Customize → Skills で `Claude/` 内の個別ZIPを展開せずに登録します。 |
| Microsoft 365 Copilot Cowork | カスタムスキルのアップロードが使える場合は、Plugins → Add → Upload から `Cowork/各スキル名/SKILL.md` を1件ずつ登録します。 |

Windowsではエクスプローラーで `%USERPROFILE%` を開くと `~` の場所に移動できます。セットアップだけが必要な場合は、[セットアップ用ZIP](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/OneNote-Setup.zip)を展開して `OneNote-Start.html` を開いてください。[Claude用ZIP](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/Claude-upload.zip) や [Cowork用ファイル](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/SKILL.md) も個別に入手できます。

## 接続とプライバシー

- スキルの登録だけでOneNoteのアクセス権が付与されることはありません。[CodexのOneNote接続](https://help.openai.com/en/articles/20001511-using-onenote-in-chatgpt-and-codex)の利用可否はアカウントや組織の設定によります。ブラウザーに切り替える前に確認します。接続できない場合は貼り付け用の下書きを用意できます。
- ローカル用フォルダーには、デスクトップ版OneNoteとWindows PowerShell 5.1を使う[補助機能](skills/onenote-setup/references/windows.md)が入っています。ノートブックとセクションの一覧取得、テキストの読み取り、セクションやページの作成、追記ができます。スクリプトが制限されている場合は設定を変更せず、許可されたコネクタやアプリ操作機能があればそちらを使います。ClaudeとCoworkへのアップロード用ファイルにスクリプトは含まれません。
- 新しいセクションにもノートブックの[共有設定](https://support.microsoft.com/ja-jp/onenote/onenote-help-and-learning/how-to-share-a-onenote-notebook)が適用されます。個人用の記録には非公開のノートを選んでください。定期レビューには、スケジュール機能と別途の承認が必要です。

## 検証範囲

配布ファイルの構成、スキルの形式、リンクを確認し、模擬ノートでチャット間の引き継ぎとWindows補助機能をテストしました。実際のOneNoteへの一連の読み書き、Coworkでの動作、別端末との同期、組織ごとの利用制限は利用環境での確認が必要です。
