type CompatError = {
  code?: number;
  message?: string;
};

type CompatCallback<T> = (err: CompatError | undefined, data: T) => void;

type CompatResultCallback<T> = (result: number, extraInfo: T) => void;

interface UIExtensionContentSession {
  setWindowBackgroundColor(color: string): void;
}

interface Context {
  createBundleContext(bundleName: string): Context;
}

declare module '@ohos.accessibility.config' {
  namespace config {
    export type DaltonizationColorFilter = 'Normal' | 'Deuteranomaly' | 'Protanomaly' | 'Tritanomaly';
    export type ClickResponseTime = 'Short' | 'Medium' | 'Long';
    export type RepeatClickInterval = 'Shortest' | 'Short' | 'Medium' | 'Long' | 'Longest';

    interface SettingValue<T> {
      get(): Promise<T>;
      set(value: T): Promise<void>;
      on(callback: (value: T) => void): void;
      off(callback?: (value: T) => void): void;
    }

    let highContrastText: SettingValue<boolean>;
    let invertColor: SettingValue<boolean>;
    let animationOff: SettingValue<boolean>;
    let audioMono: SettingValue<boolean>;
    let mouseKey: SettingValue<boolean>;
    let shortkey: SettingValue<boolean>;
    let captions: SettingValue<boolean>;
    let daltonizationState: SettingValue<boolean>;
    let ignoreRepeatClick: SettingValue<boolean>;
    let audioBalance: SettingValue<number>;
    let shortkeyTarget: SettingValue<string>;
    let daltonizationColorFilter: SettingValue<DaltonizationColorFilter>;
    let clickResponseTime: SettingValue<ClickResponseTime>;
    let repeatClickInterval: SettingValue<RepeatClickInterval>;
    let shortkeyMultiTargets: SettingValue<Array<string>>;

    function on(event: 'enabledAccessibilityExtensionListChange', callback: () => void): void;
    function off(event: 'enabledAccessibilityExtensionListChange', callback?: () => void): void;
    function enableAbility(name: string, capabilities: Array<string>): Promise<void>;
    function disableAbility(name: string): Promise<void>;
  }

  export default config;
}

declare module '@ohos.bundle.bundleMonitor' {
  namespace bundleMonitor {
    interface BundleChangeInfo {
      bundleName: string;
      userId: number;
    }

    function on(event: 'add' | 'update' | 'remove', callback: (info: BundleChangeInfo) => void): void;
    function off(event: 'add' | 'update' | 'remove'): void;
  }

  export default bundleMonitor;
}

declare module '@ohos.systemparameter' {
  const parameter: {
    getSync(key: string, defaultValue?: string): string;
    set(key: string, value: string): Promise<void>;
  };

  export default parameter;
}

declare module '@ohos.systemParameterEnhance' {
  const parameter: {
    getSync(key: string, defaultValue?: string): string;
    set(key: string, value: string): Promise<void>;
  };

  export default parameter;
}

declare module '@ohos.brightness' {
  const Brightness: {
    setValue(value: number): void;
  };

  export default Brightness;
}

declare module '@ohos.update' {
  interface Restorer {
    factoryReset(): Promise<void>;
  }

  const Updater: {
    getRestorer(): Restorer | undefined;
  };

  export default Updater;
}

declare module '@ohos.enterprise.dateTimeManager' {
  const dateTimeManager: {
    isModifyDateTimeDisallowed(want: object | null): Promise<boolean>;
  };

  export default dateTimeManager;
}

declare module '@ohos.deviceAttest' {
  namespace deviceAttest {
    interface AttestResultInfo {
      authResult: number;
      softwareResult: number;
    }

    function getAttestStatus(): Promise<AttestResultInfo>;
  }
}

declare module '@ohos.wifi' {
  namespace wifi {
    function getDeviceConfigs(): Array<WifiDeviceConfig>;
    function enableWifi(): boolean;
    function disableWifi(): boolean;
    function disconnect(): boolean;
    function connectToDevice(config: WifiDeviceConfig): boolean;
    function removeDevice(networkId: number): boolean;
  }
}

declare module '@ohos.net.vpn' {
  namespace vpn {
    type SysVpnType = number;

    interface SysVpnConfig {
      addresses: Array<LinkAddress>;
      routes?: Array<RouteInfo>;
      dnsAddresses?: Array<string>;
      searchDomains?: Array<string>;
      isLegacy: boolean;
      vpnId: string;
      vpnName: string;
      vpnType: SysVpnType;
      userName?: string;
      password?: string;
      saveLogin: boolean;
      userId?: number;
      forwardingRoutes?: string;
    }

    interface OpenVpnConfig extends SysVpnConfig {
      ovpnConfigFilePath?: string;
      ovpnConfigContent?: string;
      ovpnConfig?: string;
      ovpnAuthType: number;
      ovpnProtocolFileRaw?: string;
      ovpnProtocol: number;
      ovpnAddressPortFileRaw?: string;
      ovpnPort?: string;
      askpass?: string;
      ovpnCaCertFilePath?: string;
      ovpnUserCertFilePath?: string;
      ovpnPrivateKeyFilePath?: string;
      ovpnCaCertFileRaw?: string;
      ovpnCaCert?: string;
      ovpnUserCertFileRaw?: string;
      ovpnUserCert?: string;
      ovpnPrivateKeyFileRaw?: string;
      ovpnPrivateKey?: string;
      ovpnUserPassFileRaw?: string;
      ovpnProxyHostFileRaw?: string;
      ovpnProxyHost?: string;
      ovpnProxyPort?: string;
      ovpnProxyUserPassFileRaw?: string;
      ovpnProxyUser?: string;
      ovpnProxyPass?: string;
    }

    interface IpsecVpnConfig extends SysVpnConfig {
      ipsecIdentifier?: string;
      ipsecPreSharedKey?: string;
      l2tpSharedKey?: string;
      ipsecPublicUserCertConfig?: string;
      ipsecPublicUserCertFilePath?: string;
      ipsecPrivateUserCertConfig?: string;
      ipsecPrivateUserCertFilePath?: string;
      ipsecCaCertConfig?: string;
      ipsecCaCertFilePath?: string;
      ipsecPublicServerCertConfig?: string;
      ipsecPublicServerCertFilePath?: string;
      ipsecPrivateServerCertConfig?: string;
      ipsecPrivateServerCertFilePath?: string;
      swanctlConfig?: string;
      strongSwanConfig?: string;
      optionsL2tpdClient?: string;
      xl2tpdConfig?: string;
      ipsecConfig?: string;
      ipsecSecrets?: string;
    }

    interface VpnConnection {
      setUp(config: SysVpnConfig): Promise<void>;
      destroy(callback: (error: CompatError | undefined) => void): void;
    }

    function createVpnConnection(context: object): VpnConnection;
    function getConnectedSysVpnConfig(): Promise<SysVpnConfig>;
    function getSysVpnConfigList(): Promise<Array<SysVpnConfig>>;
    function getSysVpnConfig(vpnId?: string): Promise<SysVpnConfig>;
    function addSysVpnConfig(config: SysVpnConfig): Promise<void>;
    function deleteSysVpnConfig(vpnId: string): Promise<void>;
  }
}

declare module '@ohos.data.dataShare' {
  namespace dataShare {
    interface DataShareHelper {
      on(event: 'dataChange', uri: string, callback: (error?: CompatError) => void): void;
      off(event: 'dataChange', uri: string, callback?: (error?: CompatError) => void): void;
    }

    function createDataShareHelper(context: object, uri: string): Promise<DataShareHelper>;
  }
}

declare module '@ohos.bluetooth' {
  namespace bluetooth {
    function cancelPairedDevice(deviceId: string): boolean;
  }
}

declare module '@ohos.bluetooth.connection' {
  namespace connection {
    function cancelPairingDevice(deviceId: string): void;
  }
}

declare module '@ohos.bluetooth.pbap' {
  namespace pbap {
    interface PbapServerProfile {
      setPhoneBookAccessAuthorization(deviceId: string, authorization: number): Promise<void>;
      setShareType(deviceId: string, shareType: number): Promise<void>;
      getShareType(deviceId: string): Promise<number>;
    }
  }
}

declare module '@ohos.bluetooth.map' {
  namespace map {
    interface MapMseProfile {
      setMessageAccessAuthorization(deviceId: string, authorization: number): Promise<void>;
    }
  }
}

declare module '@ohos.bundle.bundleManager' {
  namespace bundleManager {
    function getAllBundleInfo(bundleFlag: number, userId?: number): Promise<Array<BundleInfo>>;
  }
}

declare module '@ohos.application.appManager' {
  namespace appManager {
    function clearUpApplicationData(bundleName: string, callback: (err?: CompatError) => void): void;
    function killProcessesByBundleName(bundleName: string, callback: (err?: CompatError) => void): void;
  }
}

declare module '@ohos.bundle' {
  namespace bundle {
    interface BundleInstaller {
      uninstall(bundleName: string, options: {
        userId: number;
        installFlag: number;
        isKeepData: boolean;
      }, callback: (err?: CompatError, result?: number) => void): void;
    }

    function cleanBundleCacheFiles(bundleName: string, callback: (err?: CompatError) => void): void;
    function getBundleInstaller(): Promise<BundleInstaller>;
  }
}

declare module '@kit.DeviceCertificateKit' {
  export interface UserTrustedCertificateInfo {
    certAlias?: string;
    uri?: string;
  }

  export interface UserTrustedCertificateResult {
    certList?: Array<UserTrustedCertificateInfo>;
  }

  export interface SystemAppCertificateInfo {
    alias?: string;
    keyUri?: string;
  }

  export interface SystemAppCertificateResult {
    credentialList?: Array<SystemAppCertificateInfo>;
  }

  export const certificateManager: {
    getAllUserTrustedCertificates(): Promise<UserTrustedCertificateResult>;
    getAllSystemAppCertificates(): Promise<SystemAppCertificateResult>;
  };
}

declare module '@ohos.i18n' {
  namespace i18n {
    namespace System {
      function setSystemLanguage(language: string): void;
      function setSystemRegion(region: string): void;
    }
  }
}

declare module '@ohos.file.environment' {
  namespace Environment {
    function getStorageDataDir(callback: CompatCallback<string>): void;
  }
}

declare module '@ohos.geoLocationManager' {
  namespace geoLocationManager {
    function enableLocation(): Promise<void>;
    function disableLocation(): Promise<void>;
  }
}

declare module '@ohos.account.osAccount' {
  namespace osAccount {
    interface PinInputData {
      onSetData(authSubType: number, inputData: Uint8Array): void;
    }

    interface PinInputer {
      onGetData(authSubType: number, inputData: PinInputData): void;
    }

    interface CredentialInfo {
      credType: number;
      credSubType: number;
      token: Uint8Array;
    }

    interface AuthInfo {
      authType: number;
      authSubType: number;
    }

    interface AuthResultExtraInfo {
      token?: Uint8Array;
      remainTimes?: number;
      freezingTime?: number;
    }

    interface AuthPropertyRequest {
      authType: number;
      keys: Array<number>;
    }

    interface AuthPropertyResult {
      result: number;
      authSubType: number;
      remainTimes?: number;
      freezingTime?: number;
      token?: Uint8Array;
    }

    interface UserAuthCallback {
      onResult(result: number, extraInfo: AuthResultExtraInfo): void;
      onAcquireInfo(acquireModule: number, acquire: number, extraInfo: object): void;
    }

    class PINAuth {
      registerInputer(inputer: PinInputer): boolean;
      unregisterInputer(): void;
    }

    class UserIdentityManager {
      openSession(): Promise<Uint8Array>;
      closeSession(): void;
      cancel(challenge: Uint8Array): number;
      addCredential(credentialInfo: CredentialInfo, callback: {
        onResult: CompatResultCallback<object>;
      }): void;
      updateCredential(credentialInfo: CredentialInfo, callback: {
        onResult: CompatResultCallback<object>;
      }): void;
      delUser(token: Uint8Array, callback: {
        onResult: CompatResultCallback<object>;
      }): void;
      getAuthInfo(authType: number): Promise<Array<AuthInfo>>;
    }

    class UserAuth {
      auth(challenge: Uint8Array, authType: number, authTrustLevel: number, callback: UserAuthCallback): void;
      getProperty(request: AuthPropertyRequest): Promise<AuthPropertyResult>;
    }
  }
}

declare module '@ohos.multimedia.audio' {
  namespace audio {
    interface AudioVolumeGroupManager {
      setRingerMode(mode: AudioRingMode): Promise<void>;
    }
  }
}

declare module '@ohos.net.connection' {
  namespace connection {
    function enableAirplaneMode(): Promise<void>;
    function disableAirplaneMode(): Promise<void>;
  }
}
