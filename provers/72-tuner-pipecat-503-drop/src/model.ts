export interface CallDeliveryResult {
  delivered: boolean;
  recordingUploadIssued: boolean;
  attempts: number;
  loggedCallId: string | null;
}

export function postCallBuggy(
  callId: string,
  configCallId: string | null,
  statusSeq: number[],
): CallDeliveryResult {
  const status = statusSeq[0] ?? 503;
  if (status === 409) {
    return { delivered: false, recordingUploadIssued: false, attempts: 1, loggedCallId: configCallId };
  }
  if (status >= 200 && status < 300) {
    return { delivered: true, recordingUploadIssued: true, attempts: 1, loggedCallId: configCallId };
  }
  // Bug: zero retries on transient 5xx/timeout, permanently drops call + recording_upload
  // and logs config.call_id (None) instead of payload.call_id.
  return { delivered: false, recordingUploadIssued: false, attempts: 1, loggedCallId: configCallId };
}

export function postCallFixed(
  callId: string,
  statusSeq: number[],
  maxAttempts = 3,
): CallDeliveryResult {
  for (let i = 0; i < Math.min(statusSeq.length, maxAttempts); i++) {
    const status = statusSeq[i];
    if (status === 409) {
      return { delivered: true, recordingUploadIssued: false, attempts: i + 1, loggedCallId: callId };
    }
    if (status >= 200 && status < 300) {
      return { delivered: true, recordingUploadIssued: true, attempts: i + 1, loggedCallId: callId };
    }
    if (status < 500 && status !== 429) {
      return { delivered: false, recordingUploadIssued: false, attempts: i + 1, loggedCallId: callId };
    }
  }
  return { delivered: false, recordingUploadIssued: false, attempts: Math.min(statusSeq.length, maxAttempts), loggedCallId: callId };
}
