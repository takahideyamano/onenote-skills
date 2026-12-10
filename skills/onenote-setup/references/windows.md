# Connect to the Windows OneNote app

This optional route works on a local Windows host with desktop OneNote, its COM interface and Windows PowerShell 5.1. Use a permitted OneNote connector or direct app controls when preferred. Do not assume a remote or cloud session can see the local desktop.

## Check before launching

1. Confirm the user chose local app access, the host can run local tools, and the device permits this helper. The user can also choose an approved connector or manual setup. Do not prompt for a browser login when they specifically chose the desktop app.
2. In **Windows PowerShell 5.1**, check `$PSVersionTable.PSVersion` and `Get-ExecutionPolicy`. Use `Get-ExecutionPolicy -List` only for diagnosis. If the policy is Restricted, the helper cannot be run. If a required signature, application control or administrative rule blocks execution, stop this route. Do not change or bypass a policy, remove file protections, or copy the script into a command. Tell the user which approved alternative remains.
3. When allowed, run `diagnose` first. It probes COM and the open notebook hierarchy without returning notebook names or page data. An empty list means no usable notebook was discovered. Ask the user to open the intended notebook in the desktop app, then try discovery again. No access to the app is established if this check fails.
4. Use `list-notebooks` and `list-sections` within the approved scope. Offer notebook choices only. Resolve section paths internally using the setup layout. Scope each query to the chosen account and notebook as far as the interface permits. Notebook names and COM IDs cannot prove account ownership, privacy, cloud sync or write access. When multiple accounts are open, do not enumerate across them without permission. Prefer a precise supplied destination when discovery would reveal unrelated names.

Do not transmit notebook metadata to another service or place it in diagnostic logs. Use page contents only for the authorized task. A connector and desktop COM use different identifiers. If the route changes, locate the approved destination again.

## Run a request

Use the bundled [OneNoteBridge.ps1](../scripts/OneNoteBridge.ps1) from the directory containing `SKILL.md`. Serialize a single UTF-8 JSON object of at most 256 KiB to a new, unpredictable file in a user-private, unsynced local directory on a fixed drive outside source control. Keep contents out of command arguments and shell history. The following path is illustrative. Replace it with that private path. Remove only temporary files you created.

```powershell
powershell.exe -NoProfile -NonInteractive -STA -File ".\scripts\OneNoteBridge.ps1" -Request "C:\ApprovedTemp\request.json"
```

Use `-AllowWrite` only for an approved `create-section`, `create` or `append` request. A successful diagnostic does not authorize a write. Do not send a test write as a permission probe. Run one action at a time. All examples below use fictional identifiers.

## Discover and verify

```json
{"action":"diagnose"}
```

On success check `comAvailable`, `hierarchyReadable` and `notebookCount`. Report only the capability.

```json
{"action":"list-notebooks"}
```

Choose a `notebookId` from `notebooks` using the displayed `name`. Never infer a private notebook from a name.

```json
{"action":"list-sections","notebookId":"B"}
```

Use `sections` with `name`, parent `groups` and `sectionId`. Resolve duplicate names through verified parent IDs, group paths and guide links. Show choices only if ambiguity remains. If the user supplied both exact names, a shorter route is available.

```json
{"action":"find","notebook":"Learning journal","section":"Memories"}
```

Use the resulting `notebookId` and `sectionId` only for a unique match. If a name is a description, offer real candidates. Do not repeatedly ask for the exact spelling.

```json
{"action":"list","notebookId":"B","sectionId":"S"}
```

For topic recall, run `list` in the approved Memories section. Match the subject, project name and known aliases against `title`. Check only relevant candidates with `read`. Use the verified `pageId` for subsequent changes. Resolve ambiguity before writing. Never treat a failed or partial list as an empty section.

For example, a question about a photography practice session can match “Photography practice”. Use that page for a new decision about the same practice. For another subject, check titles again. If the list is complete and there is no match, use `create` with the first approved fact and a descriptive topic title. An empty list during setup needs no write. Use Documents for the guide, reusable procedures and actual deliverables.

```json
{"action":"verify","notebookId":"B","sectionId":"S","pageId":"P"}
```

Omit `pageId` to check a section. A true `verified` confirms hierarchy membership only. It does not verify page content, sharing or permissions.

```json
{"action":"read","notebookId":"B","sectionId":"S","pageId":"P"}
```

Use the returned `title`, `text` and `revision`. If `linkAvailable` is true, use `link` only for the approved audience. Otherwise give the verified page path. Text extraction may omit ink, attachments or images. Read only the guide and relevant records. Desktop links may be local to the device.

## Write within the approved scope

```json
{"action":"create-section","notebookId":"B","notebook":"Learning journal","section":"Documents"}
```

Use an existing open notebook's exact current name and ID. Create only one new root-level section with a plain name, up to 80 characters. No paths, group targets or file extensions. Confirm that the resulting section will have the intended audience. Plan names and handle occupied defaults as described in the setup skill. Send one request per missing section under the same approved plan. Refresh the hierarchy before each request. Retain the verified section IDs for Documents and Memories. Resolve each page ID inside its own section. Verify the parent before writing. The desktop API can open an existing section in a race. After a successful check, confirm the returned hierarchy and inspect existing pages before continuing. Never claim exclusive creation.

```json
{"action":"create","notebookId":"B","sectionId":"S","title":"Photography practice","recordKey":"photo-session-01","text":"Evening flower photos were blurry.\nTry a tripod next time."}
```

```json
{"action":"append","notebookId":"B","sectionId":"S","pageId":"P","revision":"2026-04-08T01:23:45.000Z","recordKey":"photo-session-02","text":"Compare two photos of the same flower with and without a tripod."}
```

Use the exact revision from a fresh read. A timestamp can stay the same after an append. Inspect the text and the record key too. A title allows 180 characters, text 32,000 and the key 1–80 ASCII letters, digits or characters from `._:-`. Use a stable key for the same change. The helper adds `YYYY-MM-DD [recordKey]` automatically. Do not add a matching header inside the body. Keep the date of the event if it differs from the recording date.

## Recover without losing or duplicating work

Check the process exit code, JSON `ok`, and the actual returned fields. Page writes return `pageId`, `revision`, `unchanged` and an optional link. A missing link alone does not indicate a failed write. An identical record sets `unchanged` to true. Read the right page back after every write. A local read does not prove synchronization.

| Result | What to do |
| --- | --- |
| Script blocked or COM unavailable | Skip this method. Use an approved independent route or a labeled draft. |
| Missing or ambiguous name, notebook mismatch, section name collision | Recheck permitted titles, IDs and parents. Reuse a verified match and resume the plan. Ask only if the target remains ambiguous or the approved path must change. |
| `TITLE_ALREADY_EXISTS` | Read the existing page and reconcile. |
| `STALE_REVISION` | Reread the page and recompute the change. |
| `RECORD_KEY_CONFLICT` or `MULTIPLE_RECORDS` | Inspect the conflicting records. Do not make up a new key to force the write. |
| Locked, read-only, unknown layout or insufficient access | Stop the affected operation. Provide the missing change as an unsaved draft. |
| Timeout, missing output, verification failure or `mayHaveWritten=true` | Treat the result as uncertain. Rediscover the section or page and check the contents. Do not automatically retry, switch routes, or delete anything. |

The helper cannot overwrite paragraphs, delete content, change access or set schedules. A dated correction can supersede text but cannot erase it.

[Microsoft OneNote desktop interface](https://learn.microsoft.com/en-us/office/client-developer/onenote/application-interface-onenote) · [Windows PowerShell execution policies](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1)
