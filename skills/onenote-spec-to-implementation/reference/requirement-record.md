# Requirement record

Use the source ID throughout the plan, tests, and revision history. Repeat the following block for each independently testable behavior.

```text
[ID] [Observable behavior]
Source — [Page, heading, version or review date]
Scope — [Included behavior and relevant exclusions]
Work — [Task or existing task link]
Depends on — [Input, decision, or other ID]
Acceptance — Given [condition], when [action], expect [result].
Boundary or failure case — [Condition and expected result]
Implementation — [Planned or implemented, with evidence]
Verification — [Untested, passed, failed, or retest needed]
Evidence — [Test, result, date, revision, and accessible reference]
Question — [Unresolved decision and its effect]
```

## When a requirement changes

Keep a short history entry with the old and new versions, the affected ID, what changed, and which evidence must be refreshed. An earlier pass still describes the earlier version. Only count a current requirement as verified when its applicable checks pass.
