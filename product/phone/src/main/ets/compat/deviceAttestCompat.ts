// @ts-nocheck

import deviceAttest from '@ohos.deviceAttest';

export class AttestStatusInfo {
  authResult: number = -2;
  softwareResult: number = -2;
}

export function getAttestStatus(): Promise<AttestStatusInfo> {
  const method = deviceAttest?.getAttestStatus;
  if (typeof method === 'function') {
    return method.call(deviceAttest);
  }
  return Promise.resolve(new AttestStatusInfo());
}
