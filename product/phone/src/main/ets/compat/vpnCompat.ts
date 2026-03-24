// @ts-nocheck

import vpn from '@ohos.net.vpn';
import VpnConfig from '../model/vpnImpl/VpnConfig';

export async function getSysVpnConfig(vpnId: string): Promise<VpnConfig> {
  return await vpn.getSysVpnConfig(vpnId) as VpnConfig;
}

export async function getSysVpnConfigList(): Promise<VpnConfig[]> {
  const configs = await vpn.getSysVpnConfigList();
  return (configs ?? []) as VpnConfig[];
}

export async function addSysVpnConfig(vpnConfig: VpnConfig): Promise<void> {
  await vpn.addSysVpnConfig(vpnConfig);
}

export async function deleteSysVpnConfig(vpnId: string): Promise<void> {
  await vpn.deleteSysVpnConfig(vpnId);
}
