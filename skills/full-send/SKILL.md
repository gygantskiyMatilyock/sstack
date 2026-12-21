---
name: full-send
description: Trigger this if the user says 'full send'.
---

# Full Send

Complete the task end-to-end unattended, from current state to a merged PR.
Only assume this autonomy when the user explicitly says "full send".

## Permissions granted

- Merge the PR once the merge gate passes.
- Force-push this task's branch with `--force-with-lease` after a rebase.
- Run whatever direct proof or tests the change needs without asking first
  (including browser, simulator/device, app, or dev-server checks). This
  overrides ask-first test rules, not repo rules on *how* to test or what
  permanent CI tests to keep.

Merging is the last action. A full send does not start a release: no TestFlight
build, App Store submission, EAS build, submit, or update, and no production
deploy beyond what the merge itself triggers.

## Steps

1. **Finish the change:** Create a branch if on the default branch. Make the
   smallest change that solves the goal.
2. **Prove it:** Verify every change directly (repro before/after, repo checks,
   or running the app for UI/runtime work). For app and UI work, follow the
   Prove it section of the platform skill (`ios-app`, `expo-app`, `next-app`)
   or the project's `verify-*` skill. Delete temporary repro tests unless they
   clear the repo's testing bar.
3. **Review it:** Run `review-loop` on the diff. Skip it only when the diff
   changes nothing but docs, comments, or formatting.
4. **Open the PR:** Rebase onto the latest default branch and use `file-pr` to
   open a real PR (not a draft) with a short problem/fix summary, a
   Verification note (`Tests kept: none` is fine), and your model/harness
   blurb. Attach screenshots when they help and you have a way to upload them.
5. **Babysit to green:** Once the PR is filed, use `babysit-pr`
   (`watch_pull_request` in T3 Code) to stay active through CI and review bots.
   Prove any fixes before pushing.
6. **Merge:** When the merge gate passes, merge via the repo's normal method
   (never `--admin`). If a merge queue or auto-merge is used, wait until GitHub
   shows the PR as merged.
7. **Report:** Share the PR link, merge commit, proof, and decisions made. Say
   what stays unverified, and whether the merge triggered a deploy.

## Merge gate

All true on the latest commit:

- Proof covers every change in the diff.
- `review-loop` approved the current diff, or step 3 allowed skipping it.
- Required checks are green and review bots finished (each finding fixed or
  dismissed with a reason; ignore bot "needs human review" stamps if confident).
- No human review still requests changes.
- Branch is up to date with the default branch and mergeable (`BEHIND` or
  `DIRTY` means rebase and re-verify).

## Asking the user

If blocked (cannot prove the change, merge gate cannot pass, ambiguous goal,
obsolete PR, or out-of-scope action like prod/data deletion), stop watching the
PR and use the harness question tool with the PR link, blocker, and options
(recommendation first). Decide everything else yourself and list those calls in
the final report.
