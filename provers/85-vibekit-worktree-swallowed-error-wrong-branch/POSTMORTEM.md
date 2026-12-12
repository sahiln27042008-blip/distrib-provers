# VibeKit: swallowed git error runs commands on the wrong branch

Repo: superagent-ai/vibekit at c670afd (2025-11-10), packages/sdk/src/agents/base.ts

## Bugs
1. executeCommand: one try block covers the git repo check and all branch setup. Any failure is
   reported as "Not in a git repository" and the command runs in the main working directory
   (line 363). With worktrees on, a second call with the same branch hits this, because both
   "git worktree add" attempts (line 327) fail.
2. generateCode: same pattern (line 494). If uncommitted changes block the checkout, the agent
   runs on the previous branch.
3. "git worktree add -B <branch> <path> origin/main" (line 327) resets an existing local branch.
   Unpushed commits are dropped from the branch (still recoverable with git reflog).

## Evidence
src/repro.log: the unmodified executeCommand and generateCode source run against real git.
The sandbox is a local stand-in that throws on non-zero exit, as E2B documents. It was not run
on a live E2B instance, and no HTTP fault injection applies to this seam.
src/test-harness.ts and tla/ are a small model of the worktree case, not the real code.

## Fix
- Keep the try/catch around "git rev-parse --git-dir" only. Let branch setup errors propagate.
- Reuse the worktree if it already exists.
- Use -B only when the local branch does not exist, otherwise check out the existing branch.
