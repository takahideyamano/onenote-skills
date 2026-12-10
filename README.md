# OneNote Skills

[日本語ガイド](README.ja.md) · **[Get all 12 skills](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/OneNote-Skills.zip)** · [Setup only](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/OneNote-Setup.zip) · [v1.2.0](https://github.com/takahideyamano/onenote-skills/releases/tag/v1.2.0)

Pick up a project in a new chat, keep a reading journal or trace a decision back to its source. Use OneNote with Codex, Claude or Microsoft 365 Copilot Cowork. For a single note or lookup, start with [knowledge capture](skills/onenote-knowledge-capture/SKILL.md). No setup is required for one-off work.

## Start here

1. [Install the skills](#installation). Open a new chat. In Codex, try **`$onenote-setup`**. In Claude Code, use **`/onenote-setup`**.
2. Choose a notebook, say what you want to keep and select a mode below. Check who can see the notebook. You don’t need to pick or name any sections.
3. If approval is needed, review the notebook changes together. For automatic recall, review the [personal instructions](skills/onenote-setup/references/continuity.md) separately. You can approve the edit, paste the text yourself or skip it and ask for notes manually.

**Where your notes go**

Setup reuses your operating guide and handoff, even if they share a section. If your connection allows it, setup creates only the missing sections and pages. It chooses names automatically unless you specify your own. If you ask for a new destination, the old pages stay untouched.

| Default section → page | What it contains |
| --- | --- |
| **Documents → 00 Operating Guide** | Where to look, what to keep and what to exclude |
| **Memories → Handoff** | Decisions, progress and next steps for future chats |

Guide-only setup skips **Memories**. Setup adds a **Skills** section only if you explicitly ask to save a specific procedure for reuse.

**How future chats use OneNote**

| Mode | When to read | When to save |
| --- | --- | --- |
| **Auto** | When earlier work would help | After a decision, progress update or next step is confirmed, within your approved scope |
| **Ask before saving** | When earlier work would help | After you approve the change or explicitly ask for that save |
| **Manual** | On request | On request |

**Already have notes?** Update the installed folders, keeping any local edits. In a new chat, try this.

> Use $onenote-setup to review my current setup. Reuse my guide and handoff. Enable automatic recall and saving for the topics I choose.

**Check another chat.** Choose a topic with a harmless next step recorded only in the note. Ask a fresh chat an ordinary question.

> Where did I leave off with my photo project? Give me the next step and its source. Make no changes.

Confirm the assistant actually read the right page. To test Auto separately, agree on a harmless test and state a new decision without asking for a save. Check that it appears once. Setup reports page access, personal settings, recall and saving separately. Each client needs its own access and settings.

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

Download [OneNote-Skills.zip](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/OneNote-Skills.zip), extract it, and open `OneNote-Skills.html`. Pick the skills you want. The ZIP includes complete folders for local use, individual Claude ZIPs, and self-contained Markdown files for single-file imports.

| Client | How to install | Try it |
| --- | --- | --- |
| [Codex](https://learn.chatgpt.com/docs/build-skills) | Copy the chosen folder from `skills/` into `~/.agents/skills/`. | Start a new chat with `$onenote-setup`. |
| [Claude Code](https://code.claude.com/docs/en/skills) | Copy the chosen folder from `skills/` into `~/.claude/skills/`. | Use `/onenote-setup`. |
| [Claude](https://support.claude.com/en/articles/12512198-how-to-create-custom-skills) | In Customize → Skills, upload one ZIP from `Claude/` without extracting that inner ZIP. | Choose `Claude/onenote-setup.zip` for setup. |
| [Microsoft 365 Copilot Cowork](https://learn.microsoft.com/en-us/copilot/cowork/cowork-customize) | If custom skill uploads are available, use Plugins → Add → Upload for each `Cowork/<skill-name>/SKILL.md`. | Choose `Cowork/onenote-setup/SKILL.md` for setup. |

In Windows Explorer, `%USERPROFILE%` opens your home folder. For Codex, the installed path should end in `.agents\skills\onenote-setup\SKILL.md`. When installing from source, use complete folders under `skills/`. The [release](https://github.com/takahideyamano/onenote-skills/releases/tag/v1.2.0) includes the ready-to-upload files.

For setup alone, get the [setup kit](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/OneNote-Setup.zip) and open `OneNote-Start.html` after extraction. You can also get the [Claude ZIP](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/Claude-upload.zip) or [Cowork file](https://github.com/takahideyamano/onenote-skills/releases/download/v1.2.0/SKILL.md) directly.

## Connections and privacy

- Skills use permissions you already have. A [OneNote connection in Codex](https://help.openai.com/en/articles/20001511-using-onenote-in-chatgpt-and-codex) depends on account and workspace availability. Setup asks before switching to a browser. Without a working connection you can get a draft to paste yourself.
- Local folders include an optional [Windows helper](skills/onenote-setup/references/windows.md) for desktop OneNote and Windows PowerShell 5.1. It can list notebooks and sections, read text, create a section or page and append text. Writes require `-AllowWrite`. If scripts are restricted, leave the policy in place. Choose a permitted connector or desktop control when available. The Claude and Cowork uploads contain no scripts.
- [Check who can see your notebook](https://support.microsoft.com/ja-jp/onenote/onenote-help-and-learning/how-to-share-a-onenote-notebook). A new section inherits its sharing. Keep personal memory in a private notebook. Recurring reviews require a scheduler and separate approval.

## Verification

Offline checks cover the package layout, metadata, links, simulated handoffs and Windows helper operations. Run `tests/bridge.tests.ps1` in Windows PowerShell 5.1 where scripts are permitted. The tests use a simulated notebook. Live end-to-end operation in Cowork, cross-device sync and your organization's access policies need verification in your environment.
