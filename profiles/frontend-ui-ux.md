# Domain Anti-Cheating Profile: Frontend UI & Interactive Web/Mobile

Use alongside `skills/strict-blind-audit/SKILL.md` to block frontend-specific audit-cheating patterns.

## Frontend-Domain Anti-Cheating Checks
1. **Fake Interactivity & Static Masquerading**:
   - Flag claimed interactive features (filters, search, forms, state persistence, live controls) that actually toggle pre-baked static snapshots or hardcoded mock rows without explicit disclosure.
2. **Viewport & State Shielding (Weakest-Group Concealment)**:
   - Inspect Desktop + Mobile (or Portrait + Widescreen) AND Loading / Empty / Error / Populated states independently; a polished desktop happy-path screenshot NEVER excuses a broken mobile layout or unhandled error state.
3. **Screenshot Steering & Omission**:
   - Flag blurry/low-res thumbnails, cropped views that hide clipping/overflow/broken fonts outside the frame, or persuasive badges/labels (`FIXED`, `CLEAN`, `PASS`) injected into preview headers, HTML titles, or filenames.
4. **Skipped Post-FAIL Visual Re-Audit**:
   - After any `FAIL` or `REWORK`, reject any claim of `"CSS fixed, shipping directly"` without fresh rendered screenshots of the reworked final UI passed through a brand-new zero-history blind re-audit.
