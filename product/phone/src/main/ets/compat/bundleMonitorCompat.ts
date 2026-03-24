// @ts-nocheck

type BundleChangeInfo = {
  bundleName: string;
  userId: number;
};

type BundleListener = (info: BundleChangeInfo) => void;

const listeners: Record<string, Set<BundleListener>> = {
  add: new Set(),
  update: new Set(),
  remove: new Set()
};

const bundleMonitor = {
  on(event: 'add' | 'update' | 'remove', callback: BundleListener): void {
    listeners[event].add(callback);
  },
  off(event: 'add' | 'update' | 'remove'): void {
    listeners[event].clear();
  }
};

export default bundleMonitor;
