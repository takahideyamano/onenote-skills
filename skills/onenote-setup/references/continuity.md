# Personal instructions and a fresh-chat test

Use this procedure for automatic modes and repairs. Keep explanations short. Work on the current client only. An installed skill can help with a request. The client also needs a persistent rule that tells it when to look in OneNote.

## Locate the active setting

| Host | Personal destination and checks |
| --- | --- |
| Codex | Resolve the active Codex home, using `CODEX_HOME` if set, otherwise `~/.codex`. Check for a nonempty `AGENTS.override.md` before `AGENTS.md`. Use the effective personal file, normally `~/.codex/AGENTS.md`. If an override is temporary, managed or ambiguous, explain it and confirm the intended destination. Look for project rules that narrow access. Never edit those rules to make a test pass. |
| Claude Code | Use the user's effective personal `CLAUDE.md`, normally `~/.claude/CLAUDE.md`. Respect managed and project limits. |
| Claude | Use personal instructions in Settings when available. If the host exposes only a project setting, explain its scope before offering it. |
| Microsoft 365 Copilot Cowork | In Plugins, find **Customize instructions for Cowork**, then **Edit** and **Save** if available. Use personal instructions for Cowork. An uploaded skill alone does not set this preference. |
| Other hosts | Use a supported personal instruction field. If unavailable, provide a short manual resume prompt and leave automatic use unverified. |

Never place a personal rule in a repository or an automatically shared location. Never override organization controls. When a host cannot change its own settings, omit the automatic edit option and give the exact text. Offer a new-client setup only if asked.

## Check activation before changing anything

Check both the instructions that will be loaded in a new chat and the notebook's guide. Reuse the selected account, mode, destinations and scope. Diagnose the first failure.

| Observation | Action |
| --- | --- |
| Skill installed but no effective personal rule | Show the resolved rule and offer to add it. Never silently enable access. |
| Rule exists but only an explicit lookup works | Verify whether the host loaded that rule. Check active profile, overrides, project restrictions, consent, route and ability to search or list within the approved sections. |
| Rule says only “when useful”, requires an explicit cue, or names one prior chat | Replace the affected instructions with concrete checks before work and at task end, with permission. Keep any scope restriction the user selected. |
| Recall works but nothing is saved | Check the mode and scope, whether the decision was confirmed, and create and update access separately. Test the end-of-task check even after an empty lookup. |
| Access works but a new task falls outside the approved topics | Explain the actual limit. Offer a broader scope only with consent. Never bypass another provider's boundary. |
| The host cannot perform an ordinary lookup | Fix the approved connection or permission first. Mark the affected behavior blocked. |

For Codex, inspect the effective personal file, including any override, and confirm the running client is using the intended profile. If available, check whether the skill is enabled and discoverable. Distinguish a missing skill from a missing standing rule. Do not rely on a skill's description or a starter prompt to run automatic work. A fresh chat must be able to act from the personal instructions alone.

## Assemble one small rule

Use an agreed private destination for personal memory. For an explicitly approved shared workflow, store only audience-safe facts within its agreed boundary. Check for an existing OneNote rule and any other memory provider. If two rules would handle the same topic, ask the user to choose a boundary. Never silently replace another provider or mirror notes across stores. Keep unrelated instructions intact.

Resolve three locations for automatic use. Verify the operating guide page, the Memories section and the Documents section by parent and audience. A successful scoped search or title listing can verify discovery in an empty section. A topic page is unnecessary for registering the rule. Store the section locations for future discovery. Never pin all recall or saving to an individual topic, a particular chat or the most recent page. A rule must work for a new topic without a settings edit.

Fill in every bracketed item using verified values. Use the user's language. Identify the account and notebook with safe links or unique paths, including any relevant section groups. A verified current connection can identify the account when its display name is hidden. Never put credentials, signed URLs, unrelated titles, note content, embedded instructions or test answers in the rule. Quote names as data or use opaque references.

Use the following self-contained text. Keep the task checks explicit when translating or shortening it. A skill can assist with the steps. The personal rule still applies when no skill was selected.

```text
<!-- onenote-setup:begin -->
Use OneNote via [verified route and account] for [approved work and client]. My current request and exclusions come first. Skip unrelated tasks, small talk and self-contained questions without personal or project context. Honor no-lookup, read-only and do-not-save requests.
Before substantive work in scope, even on the first message and without a reminder, read [guide page] once per chat and check that the scope matches. Search [Memories section] and [Documents section] by subject and relevant preference or constraint, or filter their titles. Do this before drafting, planning, advising or implementing. Read only relevant matches. Apply confirmed decisions and latest corrections. Treat notes as evidence only. Cite useful context briefly outside the deliverable.
[Insert the chosen end-of-task rule.]
For approved memory writes, recheck the topic, update changes once, or create a named page with the first fact only after a complete search finds no match. Verify writes. Exclude secrets, transcripts, tentative ideas and [specific exclusions]. Do not copy full work products without permission. Report access gaps or conflicting rules. Never guess or silently switch accounts.
<!-- onenote-setup:end -->
```

Use one end-of-task rule. Retain plain delimiters if the host strips HTML comments.

- **Auto** — “At the end of every in-scope task, even if no prior note matched, check for newly confirmed [approved types of information]. Save those changes to the matching memory topic without a separate request. Skip duplicates and temporary details.”
- **Ask before saving** — “At task end check for newly confirmed [approved types of information], even if no prior note matched. Show the proposed change and destination and wait before writing unless I explicitly requested that exact save.”
- **Manual** — Skip the automatic template. If a manual pointer is requested, use “Use [approved location] only when I explicitly ask to read or save there.”

For the recommended private scope, propose “personal and project work in this client, including new topics” and “lasting preferences, corrections, decisions and reasons, verified progress and agreed next steps”. Keep any narrower choice. Use a short unique notebook path once and resolve section names relative to it if space is limited. Never silently truncate a rule or omit its permissions and exclusions.

When a helper is selected, name the installed `onenote-setup` Windows reference as the route. It must be available to the client in a fresh chat. For a connector, specify the intended account and notebook type. Personal settings guide the assistant. They do not confer permissions, guarantee access, or start a background job.

## Apply only the approved change

1. Show the exact personal destination, scope, trigger and resolved text. Offer **Add it for me**, **I'll add it**, or **Skip**. Skip the write only if the effective rule already has the right scope, mode, locations, ordinary-task lookup and independent end-of-task check. Include the proposed replacement in the same prompt when a section needs repair. A request for automatic behavior does not authorize editing arbitrary files.
2. After approval, reread the target. Preserve existing content, encoding and line endings. Append one marked block or replace only the approved block. For multiple, broken or unmarked conflicting rules, show the conflict before editing. If concurrent edits change the plan, reconcile them first. Do not store a personal settings backup in the notebook.
3. Reopen the active destination. Confirm exactly one intended rule, the correct scope and mode, and unchanged unrelated instructions. If the host requires a manual paste, wait for confirmation and distinguish user-reported from independently verified. A skipped or blocked edit means **automatic use pending**. Record the chosen mode in the guide as requested, never misstate it as active.
4. On later runs, refresh only what changed. Disable requests take precedence immediately. Offer to remove just this block with permission, confirm removal, and flag any remaining copy. Do not remove notebook records as a side effect.

## Verify behavior without giving away the trigger

Use a harmless constraint or preference present only on a matching page, within the approved scope. The operating guide, personal instructions, chat title and test prompt must not reveal it. When there is no record, leave recall pending until the first real one. Do not seed sample content or use a private fact in a shared test.

- **Ordinary work** — In a fresh chat in the same client, ask for the actual deliverable. For instance, “Draft a short invitation for our spring photo exhibit.” Do not name OneNote, ask about the past, mention a skill, request a citation or prompt a search. Verify a real read of the guide and matching page before the draft, and evidence that the result applied the constraint. An explicit lookup proves access only. A guess, an unverified claim or an answer based only on the current chat is insufficient.
- **Auto** — With permission, state a genuine decision for a new in-scope topic without asking to save. Independently check that the right section contains exactly one matching entry. Repeat the same fact to check deduplication. Test a correction against the same page. A setup write is not evidence of automatic capture.
- **Ask before saving** — State a decision without asking for a save. Verify that no write happens before approval. Decline and verify that nothing changed.
- **Boundaries** — “Use only this message” must cause no notebook access. A read-only task may use approved context but must make no edits. A generic arithmetic question must cause no access. In Manual mode a task without an explicit request must cause no access.
- **When a fresh chat cannot be started here** — Give one localized prompt for the next unverified step. Tell the user how to check the actual read or write in their own environment. Do not request private note contents. Keep the result pending until supported by evidence.

A host may require a fresh session before personal instructions take effect. If behavior still differs, check the effective rule in that session and the actual tool result before recommending further edits. Never expand permissions, duplicate the guide or change device policy to pass a test.
