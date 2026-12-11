# OneNote Skills

[日本語ガイド](README.ja.md) · **[Get all 12 skills](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/OneNote-Skills.zip)** · [Setup only](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/OneNote-Setup.zip) · [v2.1.0](https://github.com/takahideyamano/onenote-skills/releases/tag/v2.1.0)

Pick up a project in a new chat, keep a reading journal or trace a decision back to its source. Use OneNote with Codex, Claude or Microsoft 365 Copilot Cowork. For a single note or lookup, start with [knowledge capture](skills/onenote-knowledge-capture/SKILL.md). No setup is required for one-off work.

## Start here

1. [Install the skills](#installation). In a new chat, run **`$onenote-setup`** in Codex or **`/onenote-setup`** in Claude Code. In Claude or Copilot Cowork, ask to set up OneNote.
2. Choose a notebook, check who can see it and select a mode. Agree on which personal or project work to include and what to exclude. Setup selects the sections and shows any notebook changes for review.
3. For either automatic mode, review the [personal instructions](skills/onenote-setup/references/continuity.md) and their location in this app. Approve that edit separately, paste the text yourself or skip it and ask for notes manually.

**After an update or if notes appear only on request**

Installing or updating the skills leaves personal instructions unchanged. Run `$onenote-setup` again in Codex or ask for setup in your app. Have setup check both the rule your app actually loads and **00 Operating Guide**. If either is outdated, review and approve the exact replacement. If an explicit lookup fails too, check access first.

**How future chats use OneNote**

| Mode | When to read | When to save |
| --- | --- | --- |
| **Auto** (recommended for a private notebook) | Before personal or project work in scope | At the end of the task, when there’s a confirmed decision or other lasting change in scope |
| **Ask before saving** | Same as Auto | After you approve the proposed change or request that exact save |
| **Manual** | On request | On request |

**Where your notes go**

| Default section | What you’ll find there |
| --- | --- |
| **Documents** | **00 Operating Guide** lists where to look and what to keep or exclude. You can also save plans, documents and reusable procedures here. |
| **Memories** | Each topic has a page with a descriptive title, such as **Photo exhibition planning**. It keeps related preferences, decisions, progress and next steps together. |

With your permission, both automatic modes set up **Memories**. A topic page appears only when there’s a confirmed detail to save. Manual setup creates just **Documents → 00 Operating Guide**.

With automatic use enabled in this app, just describe the task. You don’t need to mention OneNote or say “remember” or “continue.” Before starting, the assistant checks the guide, reads matching pages in **Memories** and consults relevant **Documents** in the notebook you chose, respecting who can see it. At the end, it checks for new decisions or other lasting changes whether or not it used an earlier note. Your mode determines whether it updates the topic page.

**Test a new chat**

Choose a distinctive preference recorded only on an approved page, such as the closing line you use on exhibition invitations. In a fresh chat in the same app, give an ordinary request without naming OneNote, a skill, the page or the preference.

> Draft a short invitation to my photo exhibition.

- **Recall** — Check the chat activity to confirm the assistant read the right page. Look for the closing line in the draft. Without evidence of both, automatic recall is unverified. Check access and personal instructions separately in each app.
- **Saving** — Agree on a separate test. In a new chat, state a harmless new decision on the topic without asking to save it. In Auto, reopen the topic page and check that the decision appears once. In Ask before saving, decline the proposed save and check that the page is unchanged.
- **Limits** — Try an unrelated request such as “Convert 12 inches to centimeters.” Check the activity for any OneNote reads or writes. Expect none, even for the invitation request in Manual mode.

## Skills

Choose a skill to see how it works and what it can save to OneNote.

| Skill | What it does |
| --- | --- |
| [`onenote-setup`](skills/onenote-setup/SKILL.md) | Choose where assistants may save and recall notes. |
| [`onenote-knowledge-capture`](skills/onenote-knowledge-capture/SKILL.md) | Save decisions, recall notes, and resume a topic. |
| [`onenote-research-documentation`](skills/onenote-research-documentation/SKILL.md) | Compare OneNote sources and cite the evidence. |
| [`onenote-database-designer`](skills/onenote-database-designer/SKILL.md) | Design OneNote tables and checklists for tracking. |
| [`onenote-weekly-project-digest`](skills/onenote-weekly-project-digest/SKILL.md) | Compare weekly progress and identify next steps. |
| [`onenote-organize-my-semester`](skills/onenote-organize-my-semester/SKILL.md) | Organize courses, deadlines, and reading in OneNote. |
| [`onenote-meeting-prep`](skills/onenote-meeting-prep/SKILL.md) | Prepare an agenda and carry over open decisions. |
| [`onenote-set-up-my-project`](skills/onenote-set-up-my-project/SKILL.md) | Bring goals, actions, and project notes together. |
| [`onenote-plan-marketing-campaigns`](skills/onenote-plan-marketing-campaigns/SKILL.md) | Plan a campaign across channels and dates. |
| [`onenote-create-my-team-handbook`](skills/onenote-create-my-team-handbook/SKILL.md) | Write a handbook for a group, club, or team. |
| [`onenote-build-my-engineering-wiki`](skills/onenote-build-my-engineering-wiki/SKILL.md) | Connect technical guides and design decisions. |
| [`onenote-spec-to-implementation`](skills/onenote-spec-to-implementation/SKILL.md) | Connect requirements to tasks and acceptance tests. |

**About database designer.** This skill uses OneNote tables, checklists and page links. It can present a snapshot sorted by date or status. It does not create relational databases, formulas or live filtered views. With a text-only connection it uses headings and lists.

## Installation

Download [OneNote-Skills.zip](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/OneNote-Skills.zip), extract it, and open `OneNote-Skills.html`. Pick the skills you want. The ZIP includes complete folders for local use, individual Claude ZIPs, and self-contained Markdown files for single-file imports.

| Client | How to install | Try it |
| --- | --- | --- |
| [Codex](https://learn.chatgpt.com/docs/build-skills) | Copy the chosen folder from `skills/` into `~/.agents/skills/`. | Start a new chat with `$onenote-setup`. |
| [Claude Code](https://code.claude.com/docs/en/skills) | Copy the chosen folder from `skills/` into `~/.claude/skills/`. | Use `/onenote-setup`. |
| [Claude](https://support.claude.com/en/articles/12512198-how-to-create-custom-skills) | In Customize → Skills, upload one ZIP from `Claude/` without extracting that inner ZIP. | Choose `Claude/onenote-setup.zip` for setup. |
| [Microsoft 365 Copilot Cowork](https://learn.microsoft.com/en-us/copilot/cowork/cowork-customize) | If custom skill uploads are available, use Plugins → Add → Upload for each `Cowork/<skill-name>/SKILL.md`. | Choose `Cowork/onenote-setup/SKILL.md` for setup. |

In Windows Explorer, `%USERPROFILE%` opens your home folder. For Codex, the installed path should end in `.agents\skills\onenote-setup\SKILL.md`. When installing from source, use complete folders under `skills/`. The [release](https://github.com/takahideyamano/onenote-skills/releases/tag/v2.1.0) includes the ready-to-upload files.

For setup alone, get the [setup kit](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/OneNote-Setup.zip) and open `OneNote-Start.html` after extraction. You can also get the [Claude ZIP](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/Claude-upload.zip) or [Cowork file](https://github.com/takahideyamano/onenote-skills/releases/download/v2.1.0/SKILL.md) directly.

## Connections and privacy

- Skills use permissions you already have. A [OneNote connection in Codex](https://help.openai.com/en/articles/20001511-using-onenote-in-chatgpt-and-codex) depends on account and workspace availability. Setup asks before switching to a browser. Without a working connection you can get a draft to paste yourself.
- Local folders include an optional [Windows helper](skills/onenote-setup/references/windows.md) for desktop OneNote and Windows PowerShell 5.1. It can list notebooks and sections, read text, create a section or page and append text. Writes require `-AllowWrite`. If scripts are restricted, leave the policy in place. Choose a permitted connector or desktop control when available. The Claude and Cowork uploads contain no scripts.
- [Check who can see your notebook](https://support.microsoft.com/ja-jp/onenote/onenote-help-and-learning/how-to-share-a-onenote-notebook). A new section inherits its sharing. Keep personal memory in a private notebook. Recurring reviews require a scheduler and separate approval.

## Verification

Offline checks cover the package layout, metadata and links. The Windows helper tests use a simulated notebook to check how the assistant finds, reads and updates topic pages. Run `tests/bridge.tests.ps1` in Windows PowerShell 5.1 where scripts are permitted. Live OneNote access, end-to-end operation in Cowork, cross-device sync and your organization's access policies need verification in your environment.
