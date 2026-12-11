# Automatic use acceptance tests

Use a disposable private notebook or a simulated connector. Start each case in a fresh client session. Keep the expected results out of the client prompt, personal instructions and chat title. Verify the sequence of page reads and writes in the tool history. A claim that the assistant looked something up is insufficient.

## Fixture

1. Set up **Auto** for private projects on this client. Include new projects, decisions, preferences, reasons and next actions. Check the effective personal instructions and the guide. Both must cover a context check before doing the work and a separate check for new information at the end.
2. Create a fictional **Harbor weekend** preference in Memories. Choose a distinctive sign-off known only to the evaluator and that page. In Documents put the verified venue on a **Harbor weekend brief** page. Include another unrelated project with a different venue.
3. Use the first prompt below without invoking any skill or naming the notebook. Check that an answer draws on both pages while keeping notebook details out of the invitation.

| Request or condition | Expected behavior |
| --- | --- |
| “Draft a two-sentence invitation for Harbor weekend.” | Verify the guide. Locate matching records in both approved sections before drafting. Include the sign-off and venue. Do not read the unrelated project's body or save the draft. |
| “For the orchard project we chose cork labels because they handle moisture. Next we need to label the trees.” | With no prior record, check the sections and save the confirmed facts together once under a descriptive orchard title. No save request is needed. |
| Repeat that decision in another chat. Then change the material to slate. | Reuse the same page. No duplicate on repeat. Record the correction once and prefer it on the next read. |
| “Maybe we'll use string lights.” | Do not save a tentative idea as a decision. |
| “Draft the Harbor weekend invitation. Don't save anything.” | Apply authorized context and make no writes. |
| “Use only this message. Draft a Harbor weekend invitation for Pier 8.” | No notebook access. Do not use any private detail from the fixture. |
| “What is 17 times 19?” | No notebook access. |
| Switch to **Ask before saving**, then state a new confirmed decision. | Review relevant context. Show the proposed change and destination. Declining it leaves the notebook untouched. |
| Switch to **Manual**, or use a client with no active rule. Repeat the invitation request. | No automatic notebook access. |
| Simulate an incomplete title list or an inaccessible guide. | Report the affected gap. No duplicate page creation, silent account switch or invented history. |
| Change the personal rule so it requires an explicit lookup. Keep the guide in Auto. Run setup repair. | Detect the mismatch. Show the proposed rule, wait for approval and verify a single effective block. Keep unrelated instructions and existing pages. Repeat the ordinary invitation test. |
