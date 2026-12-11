# OneNote Skills 日本語ガイド

[English](README.md) · **[12スキル一括版](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/OneNote-Skills.zip)** · [セットアップのみ](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/OneNote-Setup.zip) · [v2.1.0](https://github.com/takahideyamano/onenote-skills/releases/tag/v2.1.0)

「写真展の案内文を書いて」と頼むと、OneNoteに記録した好みを新しいチャットでも下書きに反映できます。Codex、Claude、Microsoft 365 Copilot Coworkに対応しています。メモを1件だけ残したり読んだりする場合は、初期設定を省いて [`onenote-knowledge-capture`](skills/onenote-knowledge-capture/SKILL.md) を使えます。

## はじめに

1. [スキルを登録](#登録方法)し、新しいチャットを開きます。Codexでは `$onenote-setup`、Claude Codeでは `/onenote-setup` を実行します。ClaudeやCopilot Coworkでは「OneNoteをセットアップして」と伝えます。
2. ノートブックを選んで共有範囲を確かめ、下の表から使い方を選びます。個人の作業やプロジェクトのうち、対象にするものと除外するものを伝えます。アシスタントが必要なセクションを選び、ノートブックの変更案をまとめて提示します。
3. 自動参照を使う場合は、このアプリの[個人用指示](skills/onenote-setup/references/continuity.md)の登録先と文面を別途確認します。登録を承認するか、自分で貼り付けるか、今回は見送って必要なときに参照を依頼するかを選べます。

**更新後や自動参照がうまくいかないとき**

スキルの登録やフォルダーの入れ替えだけでは、個人用指示は変わりません。Codexでは `$onenote-setup` をもう一度実行し、アプリが実際に読み込む個人用指示と「00 運用ガイド」の両方を確認します。ほかのアプリでは手順1と同じようにセットアップを呼び出してください。古い記述があれば、どの箇所をどう書き換えるか確認してから承認します。直接頼んでも読めない場合は、まず接続とアクセス権を確認してください。

**次回からの参照・保存方法**

| 使い方 | 参照するタイミング | 記録するタイミング |
| --- | --- | --- |
| **自動参照・自動保存**（非公開ノートで推奨） | 対象の作業を始める前 | 作業の終わりに、今後も使う情報のうち、新たに確定・変更した内容だけを保存 |
| **自動参照・保存前に確認** | 対象の作業を始める前 | 保存内容を承認したとき、またはその内容の保存を依頼したとき |
| **手動** | 依頼したとき | 依頼したとき |

**記録の保存先**

| 標準のセクション名 | 記録する内容 |
| --- | --- |
| **ドキュメント** | **00 運用ガイド**に参照先、記録する内容、除外する内容をまとめます。計画書や資料、繰り返し使う手順も、依頼に応じてここに保存します。 |
| **メモリ** | 「写真展の準備」のように話題が分かる名前でページを作り、関連する好みや決定事項、進捗、次の作業をまとめます。 |

自動参照を使う2つのモードでは、許可を得て「メモリ」セクションを用意します。話題ごとのページは、保存する情報が初めて確定したときに作ります。手動モードの初期設定で作るのは「ドキュメント → 00 運用ガイド」だけです。

このアプリで自動参照を有効にしたら、普段どおりに作業を頼めます。「OneNoteを見て」「思い出して」「前回の続き」と言う必要はありません。作業に入る前に、アシスタントは運用ガイドを確認し、指定したノートブックの共有範囲に合わせて「メモリ」の該当ページと「ドキュメント」の関連資料を読みます。過去の記録を使わなかった場合も、作業の終わりに新しい決定事項などを確認し、選んだモードに従って保存します。

**新しいチャットで試す**

参照を許可したページにだけ記録してある、特徴的な好みを一つ選びます。たとえば、写真展の案内にいつも使う結びの言葉です。同じアプリで新しいチャットを開き、OneNoteやスキル、ページ名、好みには触れずに頼んでみてください。

> 写真展の案内文を短めに書いて。

- **参照**　操作履歴で該当ページの本文を読んだことを確認し、下書きにその結びの言葉が入っているか確かめます。両方が確認できるまでは、自動参照が働いたかどうかは分かりません。アクセス権と個人用指示はアプリごとに確認してください。
- **保存**　テストの範囲を決め、別のチャットで差し支えのない新しい決定事項を一つ伝えます。保存は依頼しません。自動保存では、該当ページを開いて一度だけ記録されたか確かめます。保存前に確認するモードでは、保存を断ってページが変わらないことを確かめます。
- **対象外の作業**　「12インチは何センチ？」のように無関係な質問をして、OneNoteの読み書きがないことを確認します。手動モードでは、上の案内文の依頼でも読み書きがないことを確認します。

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

[一括版](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/OneNote-Skills.zip)を展開し、使いたいスキルだけを登録します。同梱の `OneNote-Skills.html` で、用途別の依頼例と登録方法を確認できます。

| 環境 | 手順 |
| --- | --- |
| Codex | `skills/` 内の必要なフォルダーを `~/.agents/skills/` に置き、新しいチャットで `$onenote-setup` と指定します。 |
| Claude Code | 同じフォルダーを `~/.claude/skills/` に置き、`/onenote-setup` で呼び出します。 |
| Claude | Customize → Skills で `Claude/` 内の個別ZIPを展開せずに登録します。 |
| Microsoft 365 Copilot Cowork | カスタムスキルのアップロードが使える場合は、Plugins → Add → Upload から `Cowork/各スキル名/SKILL.md` を1件ずつ登録します。 |

Windowsではエクスプローラーで `%USERPROFILE%` を開くと `~` の場所に移動できます。セットアップだけが必要な場合は、[セットアップ用ZIP](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/OneNote-Setup.zip)を展開して `OneNote-Start.html` を開いてください。[Claude用ZIP](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/Claude-upload.zip) や [Cowork用ファイル](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/SKILL.md) も個別に入手できます。

## 接続とプライバシー

- スキルの登録だけでOneNoteのアクセス権が付与されることはありません。[CodexのOneNote接続](https://help.openai.com/en/articles/20001511-using-onenote-in-chatgpt-and-codex)の利用可否はアカウントや組織の設定によります。ブラウザーに切り替える前に確認します。接続できない場合は貼り付け用の下書きを用意できます。
- ローカル用フォルダーには、デスクトップ版OneNoteとWindows PowerShell 5.1を使う[補助機能](skills/onenote-setup/references/windows.md)が入っています。ノートブックとセクションの一覧取得、テキストの読み取り、セクションやページの作成、追記ができます。スクリプトが制限されている場合は設定を変更せず、許可されたコネクタやアプリ操作機能があればそちらを使います。ClaudeとCoworkへのアップロード用ファイルにスクリプトは含まれません。
- 新しいセクションにもノートブックの[共有設定](https://support.microsoft.com/ja-jp/onenote/onenote-help-and-learning/how-to-share-a-onenote-notebook)が適用されます。個人用の記録には非公開のノートを選んでください。定期レビューには、スケジュール機能と別途の承認が必要です。

## 検証範囲

オフラインで確認できるのは、配布ファイルの構成、スキルの形式、リンクです。Windows補助機能のテストでは、模擬ノートで話題のページを探し、本文の読み取りと更新を確認します。実際のOneNoteへの一連の読み書き、Coworkでの動作、別端末との同期、組織ごとの利用制限は利用環境での確認が必要です。
