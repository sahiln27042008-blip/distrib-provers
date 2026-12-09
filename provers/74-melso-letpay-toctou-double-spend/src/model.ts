export interface WalletState {
  balanceCents: number;
  txCount: number;
  seenKeys: Set<string>;
}

export function concurrentPayBuggy(wallet: WalletState, amountCents: number): number {
  // Two concurrent requests both read balanceCents before either records a tx
  const snap1 = wallet.balanceCents;
  const snap2 = wallet.balanceCents;
  let approved = 0;
  if (snap1 >= amountCents) {
    wallet.balanceCents -= amountCents;
    wallet.txCount++;
    approved++;
  }
  if (snap2 >= amountCents) {
    wallet.balanceCents -= amountCents;
    wallet.txCount++;
    approved++;
  }
  return approved;
}

export function concurrentPayFixed(wallet: WalletState, amountCents: number, idempotencyKey: string): number {
  let approved = 0;
  for (let i = 0; i < 2; i++) {
    if (wallet.seenKeys.has(idempotencyKey)) continue;
    if (wallet.balanceCents >= amountCents) {
      wallet.seenKeys.add(idempotencyKey);
      wallet.balanceCents -= amountCents;
      wallet.txCount++;
      approved++;
    }
  }
  return approved;
}
