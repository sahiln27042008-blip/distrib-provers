# Prover 82: Hivemind OpenClaw stale-lock double acquire

Target: activeloopai/hivemind, harnesses/openclaw/src/index.ts, tryAcquireOpenclawSkillifyLock(), lines 503-545.

What the code does: acquire() opens the lock file with O_CREAT|O_EXCL. On EEXIST it reads the lock timestamp, and if older than LOCK_MAX_AGE_MS (10 min) it calls fsUnlink(lockPath) then acquire() again.

Bug: the unlink is by path and is not conditional. Two workers that both read the same stale lock can interleave: A reads stale, B reads stale, A unlinks and acquires a fresh lock, B unlinks A fresh lock and acquires too. Both return true, so two skillify workers start for one project key. The comment says race, recheck below, but nothing rechecks.

Evidence:
- src/test-harness.ts: model of the interleaving, buggy holds [A,B], fixed holds [A].
- tla/Hive82.tla: TLC reports Invariant MutualExclusion is violated (tlc-buggy.log).
- tla/Hive82Fixed.tla: TLC reports no error (tlc-fixed.log).
- A forced interleave of the same logic on a real temp directory with real fs calls also ended with both acquiring. That was run by hand, not kept in this folder.

Limits: the interleaving is forced, not observed in production. The window needs a stale lock plus two near-simultaneous callers. No DISTRIB or Wiretrap run, because this seam is a local file and not an HTTP hop. The TLA models are small abstractions of the function.

Fix: make the stale-lock delete conditional on the lock still being the file that was read (for example rename it to a unique name and re-check its timestamp, or use an owner token and compare before delete).

