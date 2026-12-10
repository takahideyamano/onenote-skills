# OneNote Skills 日本語ガイド

[English](README.md) · **[12スキル一括版](https://github.com/takahideyamano/onenote-skills/releases/latest/download/OneNote-Skills.zip)** · [Windows補助版](https://github.com/takahideyamano/onenote-skills/releases/latest/download/OneNote-Windows-Helper.zip) · [v1.0.0](https://github.com/takahideyamano/onenote-skills/releases/tag/v1.0.0)

OneNoteのメモをもとに、旅行先を比較したり、読書の続きを確認したり、プロジェクトの次の作業を整理したりできます。Codex、Claude、Microsoft 365 Copilot Coworkで使える12種類のスキルから、必要なものを選んでください。

## 最初に使うスキル

**初期設定と設定変更には `onenote-setup` を使います。**

> $onenote-setup を使って、OneNoteをセットアップしてください。個人用ノート「学びの記録」で別のAIに引き継ぎたいです。まず保存先と設定案を見せてください。

「ガイドだけを作る」「選んだ情報を別のチャットにも引き継ぐ」から選べます。個人用指示の変更や定期実行は別に確認します。

**日常の記録と再開には `onenote-knowledge-capture` を使います。**

> $onenote-knowledge-capture を使って、「読書メモ」に『星空入門』を第3章まで読んだと残してください。次は第4章の星図からです。

次回は「OneNoteの『読書メモ』で、『星空入門』をどこまで読んだか教えて」と頼めます。単発のメモや個別スキルの利用にセットアップは必須ではありません。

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

[一括版](https://github.com/takahideyamano/onenote-skills/releases/latest/download/OneNote-Skills.zip)を展開し、使いたいスキルだけを登録します。同梱の `OneNote-Skills.html` で、用途別の依頼例と登録方法を確認できます。

| 環境 | 手順 |
| --- | --- |
| Codex | `skills/` 内の必要なフォルダーを `~/.agents/skills/` に置き、新しいチャットで `$onenote-setup` と指定します。 |
| Claude Code | 同じフォルダーを `~/.claude/skills/` に置き、`/onenote-setup` で呼び出します。 |
| Claude | Customize → Skills で `Claude/` 内の個別ZIPを展開せずに登録します。 |
| Microsoft 365 Copilot Cowork | カスタムスキルのアップロードが使える場合は、Plugins → Add → Upload から `Cowork/各スキル名/SKILL.md` を1件ずつ登録します。 |

Windowsではエクスプローラーで `%USERPROFILE%` を開くと `~` の場所に移動できます。セットアップだけが必要な場合は、[標準版](https://github.com/takahideyamano/onenote-skills/releases/latest/download/OneNote-Setup.zip)、[Claude用ZIP](https://github.com/takahideyamano/onenote-skills/releases/latest/download/Claude-upload.zip)、[単独のSKILL.md](https://github.com/takahideyamano/onenote-skills/releases/latest/download/SKILL.md)を選べます。

WindowsのCodexやClaude Codeでデスクトップ版OneNoteを直接操作するには、[Windows補助版](https://github.com/takahideyamano/onenote-skills/releases/latest/download/OneNote-Windows-Helper.zip)を利用できます。標準版と補助版の `onenote-setup` は同じ環境に重複登録しないでください。他の11スキルを併用するときは「読み書きには `onenote-setup` のWindows補助版を使って」と指定します。補助版は既存セクションでの一覧取得、テキスト読み取り、ページ作成、追記に対応します。

## アクセス権と検証範囲

スキルを登録しても、OneNoteのアクセス権は増えません。別のAIで引き継ぐには、そのAIが同じノートを読める必要があります。共有ノート内のセクションは共有相手から見えるので、個人の記録には非公開のノートを使ってください。未接続なら手動で貼り付ける原稿を作成できます。

v1.0.0では、スキルの形式と配布ファイルの構成、未接続時のセットアップ案や記録の参照、Windows補助版の模擬データによる読み書きを確認しました。実際のノートへの一連の書き込み、Copilot Coworkでの動作、別端末との同期は未検証です。
