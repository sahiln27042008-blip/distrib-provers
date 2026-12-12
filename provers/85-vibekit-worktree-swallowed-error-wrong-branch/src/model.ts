// Deterministic model of VibeKit executeCommand branch setup with worktrees enabled.
export type State = { worktree: boolean; unpushed: number };

export function call(s: State, fixed: boolean): { state: State; ranOn: "feat" | "main" } {
  if (!s.worktree) {
    // buggy: "worktree add -B feat origin/main" resets an existing local branch
    return { state: { worktree: true, unpushed: fixed ? s.unpushed : 0 }, ranOn: "feat" };
  }
  // buggy: second add fails, error is swallowed, command runs in the main directory
  return { state: s, ranOn: fixed ? "feat" : "main" };
}
