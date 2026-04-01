import wifiTest from './wifi.test'
import vpnLineTest from './vpnLine.test'
import ipsecVpnEditTest from './ipsecVpnEdit.test'
import accessibilityScreenTouchTest from './accessibilityScreenTouch.test'
import AccessibilitySettingModelTest from './AccessibilitySettingModel.test'

export default function testsuite() {
  AccessibilitySettingModelTest()
  accessibilityScreenTouchTest()
  ipsecVpnEditTest()
  vpnLineTest()
  wifiTest()
}