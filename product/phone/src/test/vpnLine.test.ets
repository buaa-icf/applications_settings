import { afterEach, describe, expect, it } from '@ohos/hypium'

import VpnLine from '../main/ets/pages/vpn/vpnLine'
import { VpnListItem } from '../main/ets/model/vpnImpl/VpnConfig'
import { VpnConnectModel } from '../main/ets/model/vpnImpl/VpnConnectModel'
import VpnConstant from '../main/ets/model/vpnImpl/VpnConstant'

interface ResourceReference {
  id: number
}

interface VpnLineLike {
  connectState: number
  connectStateLabel: ResourceReference | string
  vpnListItem: VpnListItem | undefined
  onConnectStateChange(): void
  aboutToBeDeleted?(): void
}

interface StateLabelMapping {
  state: number
  resourceId: number
}

const CONNECTED_VPN_ID = 'connected-vpn-id'
const OTHER_VPN_ID = 'other-vpn-id'

const CONNECT_FAILED_RESOURCE_ID = 0x020001a6
const CONNECTED_RESOURCE_ID = 0x020001a7
const CONNECTING_RESOURCE_ID = 0x020001a8
const DISCONNECTED_RESOURCE_ID = 0x020001a9
const DISCONNECTING_RESOURCE_ID = 0x020001aa

const STATE_LABEL_MAPPINGS: Array<StateLabelMapping> = [
  { state: VpnConstant.VPN_STATE_CONNECTING, resourceId: CONNECTING_RESOURCE_ID },
  { state: VpnConstant.VPN_STATE_CONNECTED, resourceId: CONNECTED_RESOURCE_ID },
  { state: VpnConstant.VPN_STATE_DISCONNECTING, resourceId: DISCONNECTING_RESOURCE_ID },
  { state: VpnConstant.VPN_STATE_DISCONNECTED, resourceId: DISCONNECTED_RESOURCE_ID },
  { state: VpnConstant.VPN_STATE_CONNECT_FAILED, resourceId: CONNECT_FAILED_RESOURCE_ID }
]

const createdPages: Array<VpnLineLike> = []

function createVpnListItem(vpnId: string): VpnListItem {
  const item = new VpnListItem()
  item.vpnId = vpnId
  item.vpnName = `vpn-${vpnId}`
  return item
}

function createPage(vpnId: string): VpnLineLike {
  const page = new VpnLine(undefined, new LocalStorage()) as VpnLineLike
  page.vpnListItem = createVpnListItem(vpnId)
  createdPages.push(page)
  return page
}

function setConnectedVpnId(vpnId: string): void {
  VpnConnectModel.getInstance().setConnectState(VpnConstant.VPN_STATE_NONE, vpnId)
}

function getResourceId(resource: ResourceReference | string): number {
  return (resource as ResourceReference).id
}

export default function vpnLineTest() {
  describe('vpnLineTest', () => {
    afterEach(() => {
      while (createdPages.length > 0) {
        createdPages.pop()?.aboutToBeDeleted?.()
      }
    })

    it('maps connect states to the expected labels for the connected vpn item', 0, () => {
      setConnectedVpnId(CONNECTED_VPN_ID)
      const page = createPage(CONNECTED_VPN_ID)

      for (let index = 0; index < STATE_LABEL_MAPPINGS.length; index++) {
        const mapping = STATE_LABEL_MAPPINGS[index]

        page.connectState = mapping.state
        page.onConnectStateChange()

        expect(getResourceId(page.connectStateLabel)).assertEqual(mapping.resourceId)
      }
    })

    it('clears the label when the connected vpn item receives an unsupported state', 0, () => {
      setConnectedVpnId(CONNECTED_VPN_ID)
      const page = createPage(CONNECTED_VPN_ID)

      page.connectStateLabel = 'stale-label'
      page.connectState = -1

      page.onConnectStateChange()

      expect(page.connectStateLabel).assertEqual('')
    })

    it('clears the label when the vpn item is not the connected one', 0, () => {
      setConnectedVpnId(CONNECTED_VPN_ID)
      const page = createPage(OTHER_VPN_ID)

      page.connectStateLabel = 'stale-label'
      page.connectState = VpnConstant.VPN_STATE_CONNECTED

      page.onConnectStateChange()

      expect(page.connectStateLabel).assertEqual('')
    })
  })
}
