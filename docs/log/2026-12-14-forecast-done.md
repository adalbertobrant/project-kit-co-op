### 2026-12-14: the forecast of a finished plan (#90)

- After S8 closed, every phase of the roadmap shows "Done in" instead of
  an estimate. The forecast found no estimated days and counted the
  whole plan as left, so the state report gave 2027-01-05.
- With no estimate left, the forecast is now today when every phase is
  done. The fix is in the kit's `dashboard.py` and in this project's
  copy, with a test in `tools/test-kit.sh`.

### 2026-12-14: the decisions assumed are confirmed (#90)

- Brahm confirmed the five decisions still assumed: D-053, D-054, D-055,
  D-056 and D-062. Each is now `Current`, with his confirmation in its
  page. No decision of the project is left assumed.
