# A date filter for a personal photo library

## Input

“Update the plan only. My OneNote page Photo app / Search calls this R2. Revision 1 passed a test for a single date. Revision 2 now requires inclusive date ranges and a Clear button to restore the full list. It says nothing about photos without capture dates. Give me a draft here.”

## Output

**Not saved to OneNote**

### R2 — Filter by capture date

Source — Photo app / Search, revision 2

**Work**

- Extend the existing single-day filter to accept start and end dates.
- Add a Clear action that restores the original list.

**Acceptance checks**

- Given photos from May 3, 4, and 5, select May 3 through May 4. Expect only the May 3 and May 4 photos.
- Select May 4 as both endpoints. Expect only the May 4 photos.
- Clear the filter. Expect the full original list.

**Open question**

Should photos without capture dates appear while a range is active? This affects the expected results for undated photos.

**Evidence and progress**

Revision 1 passed the single-day check according to the supplied note. Revision 2 needs a new run, including the single-day case. One requirement is in scope and zero have been verified against revision 2. This draft makes no code changes.
