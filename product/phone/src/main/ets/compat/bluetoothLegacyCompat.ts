// @ts-nocheck

import pbap from '@ohos.bluetooth.pbap';
import map from '@ohos.bluetooth.map';
import bluetoothConnection from '@ohos.bluetooth.connection';
import { connection as kitConnection } from '@kit.ConnectivityKit';

export class PbapServerProfileCompat {
  private profile = pbap.createPbapServerProfile();

  setPhoneBookAccessAuthorization(deviceId: string, authorization: number): void {
    const method = this.profile?.setPhoneBookAccessAuthorization;
    if (typeof method === 'function') {
      method.call(this.profile, deviceId, authorization);
    }
  }

  setShareType(deviceId: string, shareType: number): Promise<void> {
    const method = this.profile?.setShareType;
    if (typeof method === 'function') {
      return Promise.resolve(method.call(this.profile, deviceId, shareType));
    }
    return Promise.resolve();
  }

  getShareType(deviceId: string): Promise<number> {
    const method = this.profile?.getShareType;
    if (typeof method === 'function') {
      return Promise.resolve(method.call(this.profile, deviceId));
    }
    return Promise.resolve(2);
  }
}

export class MapMseProfileCompat {
  private profile = map.createMapMseProfile();

  setMessageAccessAuthorization(deviceId: string, authorization: number): Promise<void> {
    const method = this.profile?.setMessageAccessAuthorization;
    if (typeof method === 'function') {
      return Promise.resolve(method.call(this.profile, deviceId, authorization));
    }
    return Promise.resolve();
  }
}

export function createPbapServerProfile(): PbapServerProfileCompat {
  return new PbapServerProfileCompat();
}

export function createMapMseProfile(): MapMseProfileCompat {
  return new MapMseProfileCompat();
}

export function cancelPairingDevice(deviceId: string): void {
  const kitMethod = kitConnection?.cancelPairingDevice;
  if (typeof kitMethod === 'function') {
    kitMethod.call(kitConnection, deviceId);
    return;
  }
  const bluetoothMethod = bluetoothConnection?.cancelPairingDevice;
  if (typeof bluetoothMethod === 'function') {
    bluetoothMethod.call(bluetoothConnection, deviceId);
  }
}
