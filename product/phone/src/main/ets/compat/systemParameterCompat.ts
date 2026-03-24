// @ts-nocheck

const store = new Map<string, string>([
  ['const.display.brightness.min', '0'],
  ['const.display.brightness.max', '100'],
  ['const.display.brightness.default', '50'],
  ['const.SystemCapability.Communication.NFC.Core', 'false'],
  ['debug.graphic.overdraw', 'false'],
  ['persist.ace.debug.boundary.enabled', 'false'],
  ['const.product.supportVpn', '']
]);

const parameter = {
  getSync(key: string, defaultValue: string = ''): string {
    if (store.has(key)) {
      return store.get(key) as string;
    }
    return defaultValue;
  },
  set(key: string, value: string): Promise<void> {
    store.set(key, value);
    return Promise.resolve();
  }
};

export default parameter;
