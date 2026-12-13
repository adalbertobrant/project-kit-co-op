### 2026-12-13: the improvements of the original 2.0.10, and the proposal of S8 (#79)

- Asked by Brahm: bring the improvements of the original Project Kit,
  just updated to 2.0, into the Co-op kit "without affecting the
  concept of group work created for the co-op". Then: take them from
  the latest version, 2.0.10, and not from 2.0.0.
- The original went from 1.23.1 to 2.0.10 in 76 commits. Each change
  was classified: taken, fitted to a team, left for phase S8, or left
  out. The table, with the reason for each, is in `docs/upstream.md`.
- Decision D-058 (Brahm's): asked how to bring the parts that change
  the structure, Brahm chose "Por etapas, com proposta antes". This
  pull request brings what does not touch a decision of the Co-op kit,
  and phase S8 opens with a proposal of the rest
  (`docs/specs/S-086-original-2.0.md`), each part in its own pull
  request after the owner's yes. D-058 replaces D-040, under which no
  new version of the original was taken. The kit moves to 1.1.0,
  unreleased (D-041).
- Fitted to a team: the required checks go in `coop-kit: main checks`,
  strict when the team has more than one person; the conflict check of
  `check-docs.py` looks for any git conflict marker, since the Co-op kit
  has no update of three ways; the gate's check of `check-all.sh` and
  the in-step check cover the Co-op kit's own copies; the `ocr` CLI
  also left the review of GitLab and Gitea; Gitea keeps
  `actions/checkout` 5, since 6 was never run on a real Gitea runner
  (D-057).
- Left out, with rows S-095 to S-097: the word maker (D-043), the
  original's evaluation of agents, and its fingerprint by path and git
  id, since the Co-op kit's patch-id stays the same through a merge of
  main.
- Waiting for the owner, in S8 (S-087 to S-094): the kit's files apart
  from the project's, the two profiles with the prose check, the
  `kit.py` commands, the test of each change, the records from the pull
  request, the review sized by the change (touches D-044) and the
  guarantees by place (touches D-012). The proposal ends with three
  questions.
