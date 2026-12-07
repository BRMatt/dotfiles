---
name: restack
description: Rebase a PR stack onto master safely
---
1. List the stack bottom-up (gh pr list --author @me).
2. For each branch: save old=$(git rev-parse origin/$b); rebase onto its parent.
3. On conflicts in generated files, regenerate (make proto) instead of hand-merging.
4. Compare `git diff $old_base..$old` vs new net diff; report any differences.
5. Run go build ./... and tests for touched packages; confirm test count > 0.
6. git push --force-with-lease=$b:$old. Report CI status once; don't re-post questions.
