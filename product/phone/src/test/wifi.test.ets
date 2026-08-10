import { afterEach, describe, expect, it } from '@ohos/hypium'

import { createWifiPage } from './wifiRouteCapture'
import '../main/ets/pages/wifi'

interface WifiScanInfoLike {
  ssid: string
  bssid: string
  rssi: number
  band: number
  frequency: number
  timestamp: number
  securityType: number
}

interface WiFiMenuModelLike {
  settingIcon: string
  settingSummary: number
  settingTitle?: string
  settingValue: string
  settingArrow?: string
  settingArrowStyle: string
  settingUri: string
  apInfo: WifiScanInfoLike
}

interface WifiPageLike {
  isWiFiEnabled: boolean
  connectedWiFi: WiFiMenuModelLike
  isNeedRenderConnectedWiFi(): boolean
  aboutToBeDeleted?(): void
}

const createdPages: Array<WifiPageLike> = []

function createConnectedWiFi(): WiFiMenuModelLike {
  return {
    settingIcon: '',
    settingSummary: 0,
    settingTitle: 'Connected WiFi',
    settingValue: '',
    settingArrow: '/res/image/ic_settings_arrow.svg',
    settingArrowStyle: '',
    settingUri: '',
    apInfo: {
      ssid: 'Connected WiFi',
      bssid: '',
      rssi: -40,
      band: 0,
      frequency: 0,
      timestamp: 0,
      securityType: 1
    }
  }
}

function createPage(): WifiPageLike {
  const page = createWifiPage() as WifiPageLike
  createdPages.push(page)
  return page
}

export default function wifiTest() {
  describe('wifiTest', () => {
    afterEach(() => {
      while (createdPages.length > 0) {
        createdPages.pop()?.aboutToBeDeleted?.()
      }
    })

    it('returns false when wifi is disabled even if connected wifi metadata is present', 0, () => {
      const page = createPage()
      page.isWiFiEnabled = false
      page.connectedWiFi = createConnectedWiFi()

      expect(page.isNeedRenderConnectedWiFi()).assertFalse()
    })

    it('returns false when connected wifi title is missing', 0, () => {
      const page = createPage()
      const connectedWiFi = createConnectedWiFi()
      connectedWiFi.settingTitle = undefined
      page.isWiFiEnabled = true
      page.connectedWiFi = connectedWiFi

      expect(page.isNeedRenderConnectedWiFi()).assertFalse()
    })

    it('returns false when title or arrow text is empty', 0, () => {
      const page = createPage()
      const emptyTitleConnectedWiFi = createConnectedWiFi()
      emptyTitleConnectedWiFi.settingTitle = ''
      page.isWiFiEnabled = true
      page.connectedWiFi = emptyTitleConnectedWiFi

      expect(page.isNeedRenderConnectedWiFi()).assertFalse()

      const emptyArrowConnectedWiFi = createConnectedWiFi()
      emptyArrowConnectedWiFi.settingArrow = ''
      page.connectedWiFi = emptyArrowConnectedWiFi

      expect(page.isNeedRenderConnectedWiFi()).assertFalse()
    })

    it('returns true when wifi is enabled and connected wifi title and arrow are populated', 0, () => {
      const page = createPage()
      page.isWiFiEnabled = true
      page.connectedWiFi = createConnectedWiFi()

      expect(page.isNeedRenderConnectedWiFi()).assertTrue()
    })

    it('returns false when the connected wifi arrow is missing', 0, () => {
      const page = createPage()
      const connectedWiFi = createConnectedWiFi()
      connectedWiFi.settingArrow = undefined
      page.isWiFiEnabled = true
      page.connectedWiFi = connectedWiFi

      expect(page.isNeedRenderConnectedWiFi()).assertFalse()
    })
  })
}
