# VLAI Robotics: Dexmo API Retries Double-Charging Tokens & Replaying Arm Trajectories

- **Target:** VLAI Robotics (documented Dexmo API + ROS 2 FollowJointTrajectory)
- **DISTRIB Invariants:** IDEMPOTENCY, CONSERVATION

Run `npm test` for the deterministic prover, and `tla/VlaiDexmoRetry.tla` / `tla/VlaiDexmoRetryFixed.tla` with TLC.
