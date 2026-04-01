import { afterEach, describe, expect, it } from '@ohos/hypium'

import IpsecVpnEdit from '../main/ets/pages/vpn/ipsecVpnEdit'
import { IpsecVpnConfig } from '../main/ets/model/vpnImpl/VpnConfig'
import { VpnCertItem, VpnConfigModel } from '../main/ets/model/vpnImpl/VpnConfigModel'
import { VpnTypeModel } from '../main/ets/model/vpnImpl/VpnTypeModel'

interface SheetInfoLike {
  title: string
  action: () => void
}

interface TestResourceManagerLike {
  getStringSync(resource: ResourceStr | undefined): string
}

interface TestUiAbilityContextLike {
  resourceManager?: TestResourceManagerLike
}

type GetContextFunction = () => TestUiAbilityContextLike

interface GlobalObjectLike {
  getContext?: GetContextFunction
}

interface VpnConfigModelStaticLike {
  instance: VpnConfigModel
}

interface IpsecVpnEditLike {
  vpnConfig: IpsecVpnConfig
  onSaveBtnEnableChange: Function
  ipsecIdentifierVisibility: Visibility
  caServerCertVisibility: Visibility
  caSheetTitles: Array<string>
  caSheetInfos: Array<SheetInfoLike>
  caSheetSelectedId: number
  userCertSheetTitles: Array<string>
  userCertSheetInfos: Array<SheetInfoLike>
  userCertSheetSelectedId: number
  serverCertSheetTitles: Array<string>
  serverCertSheetInfos: Array<SheetInfoLike>
  serverCertSheetSelectedId: number
  initCertList(): void
  onNonNullableParamChange(): void
  updateIpsecIdentifierVisibility(): void
  updateCaServerCertVisibility(): void
  aboutToBeDeleted?(): void
}

class IpsecVpnEditParams extends LocalStorage {
  vpnConfig: IpsecVpnConfig
  onSaveBtnEnableChange: (enabled: boolean) => void = (_enabled: boolean): void => {
  }

  constructor(vpnConfig: IpsecVpnConfig) {
    super()
    this.vpnConfig = vpnConfig
  }
}

const VISIBLE_IPSEC_IDENTIFIER_TYPES: Array<number> = [
  VpnTypeModel.TYPE_IKEV2_IPSEC_MSCHAPv2,
  VpnTypeModel.TYPE_IKEV2_IPSEC_PSK,
  VpnTypeModel.TYPE_IKEV2_IPSEC_RSA,
  VpnTypeModel.TYPE_L2TP_IPSEC_PSK,
  VpnTypeModel.TYPE_IPSEC_XAUTH_PSK
]

const HIDDEN_IPSEC_IDENTIFIER_TYPES: Array<number> = [
  0,
  VpnTypeModel.TYPE_L2TP_IPSEC_RSA,
  VpnTypeModel.TYPE_IPSEC_XAUTH_RSA,
  VpnTypeModel.TYPE_IPSEC_HYBRID_RSA,
  VpnTypeModel.TYPE_OPENVPN
]

const VISIBLE_CA_SERVER_CERT_TYPES: Array<number> = [
  VpnTypeModel.TYPE_IKEV2_IPSEC_MSCHAPv2,
  VpnTypeModel.TYPE_IKEV2_IPSEC_RSA,
  VpnTypeModel.TYPE_L2TP_IPSEC_RSA,
  VpnTypeModel.TYPE_IPSEC_XAUTH_RSA,
  VpnTypeModel.TYPE_IPSEC_HYBRID_RSA
]

const HIDDEN_CA_SERVER_CERT_TYPES: Array<number> = [
  0,
  VpnTypeModel.TYPE_IKEV2_IPSEC_PSK,
  VpnTypeModel.TYPE_L2TP_IPSEC_PSK,
  VpnTypeModel.TYPE_IPSEC_XAUTH_PSK,
  VpnTypeModel.TYPE_OPENVPN
]

const DEFAULT_CA_CERT_TITLE = 'do-not-verify-server'
const DEFAULT_USER_CERT_TITLE = 'not-specified'
const DEFAULT_SERVER_CERT_TITLE = 'from-server'

const CA_CERT_LIST: Array<VpnCertItem> = [
  new VpnCertItem('corp-ca', 'uri://corp-ca'),
  new VpnCertItem('backup-ca', 'uri://backup-ca')
]

const SYSTEM_APP_CERT_LIST: Array<VpnCertItem> = [
  new VpnCertItem('client-cert', 'uri://client-cert'),
  new VpnCertItem('server-cert', 'uri://server-cert')
]

const globalObject = new Function('return this')() as GlobalObjectLike
const vpnConfigModelClass = VpnConfigModel as Object as VpnConfigModelStaticLike
const originalGetContext = globalObject.getContext
const originalVpnConfigModelInstance = VpnConfigModel.getInstance()

const createdPages: Array<IpsecVpnEditLike> = []

class CertListCallState {
  caListCallCount: number = 0
  systemAppCertListCallCount: number = 0
}

class TestResourceManager implements TestResourceManagerLike {
  private resourceValues: Array<string>
  private resourceValueIndex: number = 0

  constructor(resourceValues: Array<string>) {
    this.resourceValues = resourceValues
  }

  getStringSync(_resource: ResourceStr | undefined): string {
    const value = this.resourceValues[this.resourceValueIndex]
    this.resourceValueIndex += 1
    return value ?? ''
  }
}

class TestUiAbilityContext implements TestUiAbilityContextLike {
  resourceManager?: TestResourceManagerLike

  constructor(resourceManager: TestResourceManagerLike) {
    this.resourceManager = resourceManager
  }
}

class TestVpnConfigModel extends VpnConfigModel {
  private certListCallState: CertListCallState

  constructor(certListCallState: CertListCallState) {
    super()
    this.certListCallState = certListCallState
  }

  async getCAList(callback: Function): Promise<void> {
    this.certListCallState.caListCallCount += 1
    callback(0, CA_CERT_LIST)
  }

  async getSystemAppCertList(callback: Function): Promise<void> {
    this.certListCallState.systemAppCertListCallCount += 1
    callback(0, SYSTEM_APP_CERT_LIST)
  }
}

function createPage(vpnType: number): IpsecVpnEditLike {
  const vpnConfig = new IpsecVpnConfig()
  vpnConfig.vpnType = vpnType
  const params = new IpsecVpnEditParams(vpnConfig)
  const page = new IpsecVpnEdit(undefined, params) as IpsecVpnEditLike
  createdPages.push(page)
  return page
}

function restoreInitCertListDependencies(): void {
  globalObject.getContext = originalGetContext
  vpnConfigModelClass.instance = originalVpnConfigModelInstance
}

function installInitCertListDependencies(): CertListCallState {
  const resourceValues: Array<string> = [
    DEFAULT_CA_CERT_TITLE,
    DEFAULT_CA_CERT_TITLE,
    DEFAULT_USER_CERT_TITLE,
    DEFAULT_USER_CERT_TITLE,
    DEFAULT_SERVER_CERT_TITLE,
    DEFAULT_CA_CERT_TITLE
  ]
  const certListCallState = new CertListCallState()
  const resourceManager = new TestResourceManager(resourceValues)
  const context = new TestUiAbilityContext(resourceManager)
  globalObject.getContext = (): TestUiAbilityContextLike => context
  vpnConfigModelClass.instance = new TestVpnConfigModel(certListCallState)
  return certListCallState
}

export default function ipsecVpnEditTest() {
  describe('ipsecVpnEditTest', () => {
    afterEach(() => {
      restoreInitCertListDependencies()
      while (createdPages.length > 0) {
        createdPages.pop()?.aboutToBeDeleted?.()
      }
    })

    it('shows ipsec identifier only for supported vpn types', 0, () => {
      for (let index = 0; index < VISIBLE_IPSEC_IDENTIFIER_TYPES.length; index++) {
        const page = createPage(VISIBLE_IPSEC_IDENTIFIER_TYPES[index])

        page.ipsecIdentifierVisibility = Visibility.None
        page.updateIpsecIdentifierVisibility()

        expect(page.ipsecIdentifierVisibility).assertEqual(Visibility.Visible)
      }
    })

    it('hides ipsec identifier for unsupported vpn types', 0, () => {
      for (let index = 0; index < HIDDEN_IPSEC_IDENTIFIER_TYPES.length; index++) {
        const page = createPage(HIDDEN_IPSEC_IDENTIFIER_TYPES[index])

        page.ipsecIdentifierVisibility = Visibility.Visible
        page.updateIpsecIdentifierVisibility()

        expect(page.ipsecIdentifierVisibility).assertEqual(Visibility.None)
      }
    })

    it('shows ca and server cert selector only for supported vpn types', 0, () => {
      for (let index = 0; index < VISIBLE_CA_SERVER_CERT_TYPES.length; index++) {
        const page = createPage(VISIBLE_CA_SERVER_CERT_TYPES[index])

        page.caServerCertVisibility = Visibility.None
        page.updateCaServerCertVisibility()

        expect(page.caServerCertVisibility).assertEqual(Visibility.Visible)
      }
    })

    it('hides ca and server cert selector for unsupported vpn types', 0, () => {
      for (let index = 0; index < HIDDEN_CA_SERVER_CERT_TYPES.length; index++) {
        const page = createPage(HIDDEN_CA_SERVER_CERT_TYPES[index])

        page.caServerCertVisibility = Visibility.Visible
        page.updateCaServerCertVisibility()

        expect(page.caServerCertVisibility).assertEqual(Visibility.None)
      }
    })

    it('initializes certificate sheets from model lists and restores selected ids', 0, () => {
      const certListCallState = installInitCertListDependencies()
      const page = createPage(VpnTypeModel.TYPE_IKEV2_IPSEC_RSA)
      page.vpnConfig.ipsecCaCertConfig = CA_CERT_LIST[1].certUri
      page.vpnConfig.ipsecPublicUserCertConfig = SYSTEM_APP_CERT_LIST[1].certUri
      page.vpnConfig.ipsecPublicServerCertConfig = SYSTEM_APP_CERT_LIST[0].certUri

      page.initCertList()

      expect(certListCallState.caListCallCount).assertEqual(1)
      expect(certListCallState.systemAppCertListCallCount).assertEqual(2)
      expect(page.caSheetTitles).assertDeepEquals([DEFAULT_CA_CERT_TITLE, 'corp-ca', 'backup-ca'])
      expect(page.userCertSheetTitles).assertDeepEquals([DEFAULT_USER_CERT_TITLE, 'client-cert', 'server-cert'])
      expect(page.serverCertSheetTitles).assertDeepEquals([DEFAULT_SERVER_CERT_TITLE, 'client-cert', 'server-cert'])
      expect(page.caSheetInfos[0].title).assertEqual(DEFAULT_CA_CERT_TITLE)
      expect(page.userCertSheetInfos[0].title).assertEqual(DEFAULT_USER_CERT_TITLE)
      expect(page.serverCertSheetInfos[0].title).assertEqual(DEFAULT_CA_CERT_TITLE)
      expect(page.caSheetSelectedId).assertEqual(2)
      expect(page.userCertSheetSelectedId).assertEqual(2)
      expect(page.serverCertSheetSelectedId).assertEqual(1)
    })

    it('updates vpn config and selected ids when certificate options are selected', 0, () => {
      installInitCertListDependencies()
      const page = createPage(VpnTypeModel.TYPE_IKEV2_IPSEC_RSA)
      let nonNullableParamChangeCount = 0
      page.onSaveBtnEnableChange = (_enabled: boolean): void => {
        nonNullableParamChangeCount += 1
      }

      page.initCertList()

      page.caSheetInfos[1].action()
      expect(page.vpnConfig.ipsecCaCertConfig).assertEqual(CA_CERT_LIST[0].certUri)
      expect(page.caSheetSelectedId).assertEqual(1)

      page.caSheetInfos[0].action()
      expect(page.vpnConfig.ipsecCaCertConfig).assertEqual('')
      expect(page.caSheetSelectedId).assertEqual(0)

      page.userCertSheetInfos[2].action()
      expect(page.vpnConfig.ipsecPublicUserCertConfig).assertEqual(SYSTEM_APP_CERT_LIST[1].certUri)
      expect(page.userCertSheetSelectedId).assertEqual(2)

      page.userCertSheetInfos[0].action()
      expect(page.vpnConfig.ipsecPublicUserCertConfig).assertEqual('')
      expect(page.userCertSheetSelectedId).assertEqual(0)

      page.serverCertSheetInfos[1].action()
      expect(page.vpnConfig.ipsecPublicServerCertConfig).assertEqual(SYSTEM_APP_CERT_LIST[0].certUri)
      expect(page.serverCertSheetSelectedId).assertEqual(1)

      page.serverCertSheetInfos[0].action()
      expect(page.vpnConfig.ipsecPublicServerCertConfig).assertEqual('')
      expect(page.serverCertSheetSelectedId).assertEqual(0)
      expect(nonNullableParamChangeCount).assertEqual(6)
    })
  })
}
