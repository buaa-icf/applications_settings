import { afterEach, describe, expect, it } from '@ohos/hypium'

import OpenVpnEdit from '../main/ets/pages/vpn/openVpnEdit'
import { OpenVpnConfig } from '../main/ets/model/vpnImpl/VpnConfig'
import { VpnCertItem, VpnConfigModel } from '../main/ets/model/vpnImpl/VpnConfigModel'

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

interface OpenVpnEditLike {
  vpnConfig: OpenVpnConfig
  caSheetTitles: Array<string>
  caSheetInfos: Array<SheetInfoLike>
  caSheetSelectedId: number
  userCertSheetTitles: Array<string>
  userCertSheetInfos: Array<SheetInfoLike>
  userCertSheetSelectedId: number
  initCertList(): void
  aboutToBeDeleted?(): void
}

class OpenVpnEditParams extends LocalStorage {
  vpnConfig: OpenVpnConfig
  onSaveBtnEnableChange: (enabled: boolean) => void = (_enabled: boolean): void => {
  }

  constructor(vpnConfig: OpenVpnConfig) {
    super()
    this.vpnConfig = vpnConfig
  }
}

const DEFAULT_CA_CERT_TITLE = 'do-not-verify-server'
const DEFAULT_USER_CERT_TITLE = 'not-specified'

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

const createdPages: Array<OpenVpnEditLike> = []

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

function createPage(): OpenVpnEditLike {
  const vpnConfig = new OpenVpnConfig()
  const params = new OpenVpnEditParams(vpnConfig)
  const page = new OpenVpnEdit(undefined, params) as OpenVpnEditLike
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
    DEFAULT_USER_CERT_TITLE
  ]
  const certListCallState = new CertListCallState()
  const resourceManager = new TestResourceManager(resourceValues)
  const context = new TestUiAbilityContext(resourceManager)
  globalObject.getContext = (): TestUiAbilityContextLike => context
  vpnConfigModelClass.instance = new TestVpnConfigModel(certListCallState)
  return certListCallState
}

function wrapCaCert(certUri: string): string {
  return `<ca>\n${certUri}\n</ca>`
}

function wrapUserCert(certUri: string): string {
  return `<cert>\n${certUri}\n</cert>`
}

export default function openVpnEditTest() {
  describe('openVpnEditTest', () => {
    afterEach(() => {
      restoreInitCertListDependencies()
      while (createdPages.length > 0) {
        createdPages.pop()?.aboutToBeDeleted?.()
      }
    })

    it('initializes certificate sheets from model lists', 0, () => {
      const certListCallState = installInitCertListDependencies()
      const page = createPage()

      page.initCertList()

      expect(certListCallState.caListCallCount).assertEqual(1)
      expect(certListCallState.systemAppCertListCallCount).assertEqual(1)
      expect(page.caSheetTitles).assertDeepEquals([DEFAULT_CA_CERT_TITLE, 'corp-ca', 'backup-ca'])
      expect(page.userCertSheetTitles).assertDeepEquals([DEFAULT_USER_CERT_TITLE, 'client-cert', 'server-cert'])
      expect(page.caSheetInfos[0].title).assertEqual(DEFAULT_CA_CERT_TITLE)
      expect(page.userCertSheetInfos[0].title).assertEqual(DEFAULT_USER_CERT_TITLE)
      expect(page.caSheetSelectedId).assertEqual(0)
      expect(page.userCertSheetSelectedId).assertEqual(0)
    })

    it('updates vpn config and selected ids when certificate options are selected', 0, () => {
      installInitCertListDependencies()
      const page = createPage()

      page.initCertList()

      page.caSheetInfos[1].action()
      expect(page.vpnConfig.ovpnCaCert).assertEqual(wrapCaCert(CA_CERT_LIST[0].certUri))
      expect(page.caSheetSelectedId).assertEqual(1)

      page.caSheetInfos[0].action()
      expect(page.vpnConfig.ovpnCaCert).assertEqual('')
      expect(page.caSheetSelectedId).assertEqual(0)

      page.userCertSheetInfos[2].action()
      expect(page.vpnConfig.ovpnUserCert).assertEqual(wrapUserCert(SYSTEM_APP_CERT_LIST[1].certUri))
      expect(page.userCertSheetSelectedId).assertEqual(2)

      page.userCertSheetInfos[0].action()
      expect(page.vpnConfig.ovpnUserCert).assertEqual('')
      expect(page.userCertSheetSelectedId).assertEqual(0)
    })

    it('restores selected ids for preconfigured certificates', 0, () => {
      installInitCertListDependencies()
      const page = createPage()
      page.vpnConfig.ovpnCaCert = wrapCaCert(CA_CERT_LIST[0].certUri)
      page.vpnConfig.ovpnUserCert = wrapUserCert(SYSTEM_APP_CERT_LIST[0].certUri)

      page.initCertList()

      expect(page.caSheetSelectedId).assertEqual(1)
      expect(page.userCertSheetSelectedId).assertEqual(1)
    })
  })
}
