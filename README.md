# OneNote Skills

[Japanese guide](README.ja.md) · **[Download all 12 skills](https://github.com/takahideyamano/onenote-skills/releases/latest/download/OneNote-Skills.zip)** · [Windows helper](https://github.com/takahideyamano/onenote-skills/releases/latest/download/OneNote-Windows-Helper.zip) · [v1.0.0](https://github.com/takahideyamano/onenote-skills/releases/tag/v1.0.0)

Use OneNote with Codex, Claude, or Microsoft 365 Copilot Cowork to keep track of decisions, compare sources, and plan your next steps. When you open a new chat, an assistant with access to the same notebook can pick up where you left off.

## Start here

1. Install **`onenote-setup`** if you want a reusable guide for future chats. Choose a private or shared notebook, decide what the assistant may save, and check the guide before enabling any recurring review.
2. Use **`onenote-knowledge-capture`** to save a note, correct a preference, recall an earlier decision, or resume a topic. It also works without setup.
3. Choose any other skill for a specific task. You can install just that skill.

> **Set up** — Use $onenote-setup to check whether you can read my Learning notebook. Show me a draft of a private guide for future chats. Don't change anything yet.

> **Continue** — Use $onenote-knowledge-capture to read my photography notes. Where did I stop and what should I try next?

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

Download [OneNote-Skills.zip](https://github.com/takahideyamano/onenote-skills/releases/latest/download/OneNote-Skills.zip), extract it, and open `OneNote-Skills.html`. Pick the skills you want. The ZIP includes complete folders for local use, individual Claude ZIPs, and self-contained Markdown files for single-file imports.

| Client | How to install | Try it |
| --- | --- | --- |
| [Codex](https://learn.chatgpt.com/docs/build-skills) | Copy the chosen folder from `skills/` into `~/.agents/skills/`. | Start a new chat with `$onenote-setup`. |
| [Claude Code](https://code.claude.com/docs/en/skills) | Copy the chosen folder from `skills/` into `~/.claude/skills/`. | Use `/onenote-setup`. |
| [Claude](https://support.claude.com/en/articles/12512198-how-to-create-custom-skills) | In Customize → Skills, upload one ZIP from `Claude/` without extracting that inner ZIP. | Choose `Claude/onenote-setup.zip` for setup. |
| [Microsoft 365 Copilot Cowork](https://learn.microsoft.com/en-us/microsoft-365/copilot/cowork/cowork-customize) | If custom skill uploads are available, use Plugins → Add → Upload for each `Cowork/<skill-name>/SKILL.md`. | Choose `Cowork/onenote-setup/SKILL.md` for setup. |

In Windows Explorer, `%USERPROFILE%` opens your home folder. For example, Codex should find `%USERPROFILE%\.agents\skills\onenote-setup\SKILL.md`. If you are using the GitHub source archive, the standard skill folders are under `skills/`. The upload-ready bundles are [release assets](https://github.com/takahideyamano/onenote-skills/releases/latest).

### Setup only

- [Standard setup kit](https://github.com/takahideyamano/onenote-skills/releases/latest/download/OneNote-Setup.zip) contains `onenote-setup`, an offline guide and the [Claude upload](https://github.com/takahideyamano/onenote-skills/releases/latest/download/Claude-upload.zip). The [single setup file](https://github.com/takahideyamano/onenote-skills/releases/latest/download/SKILL.md) is also available.
- [Windows helper kit](https://github.com/takahideyamano/onenote-skills/releases/latest/download/OneNote-Windows-Helper.zip) contains an alternative edition of `onenote-setup` with [desktop instructions](windows/onenote-setup/references/windows.md) and a [PowerShell script](windows/onenote-setup/scripts/OneNoteBridge.ps1) for local Codex or Claude Code. It requires Windows PowerShell 5.1 and desktop OneNote with COM support. Use only one edition of `onenote-setup` per client. The other 11 skills can use the helper when you explicitly select it.

## Access and limits

- Installing a skill grants no OneNote permissions. Each assistant needs access to the same page to resume work there. Without access it can work from material you provide and return an unsaved draft.
- Check [who can see the notebook](https://support.microsoft.com/ja-jp/onenote/onenote-help-and-learning/how-to-share-a-onenote-notebook). Adding a section to a shared notebook does not make it private. Only share material approved for that audience.
- The optional Windows helper reads text and page titles, creates pages, and appends text in a selected existing section. Writes require `-AllowWrite`. It cannot overwrite paragraphs, delete pages, or change sharing. The standard and all-skills kits contain no executable scripts.
- A digest is a one-time report. Recurring reviews require a scheduler and separate approval. Keep private notes, full chats and secrets out of public issues.

## Verification

For v1.0.0, we checked the skill metadata, folder structure, links, and client packages. Offline scenarios covered setup and recall. The Windows helper passed simulated tests for reading, writing, duplicate detection, conflicting revisions and uncertain write results.

The full workflows have not been tested end to end in Microsoft 365 Copilot Cowork or against a live OneNote notebook across devices. This is an independent project.
