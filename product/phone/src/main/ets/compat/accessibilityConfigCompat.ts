// @ts-nocheck

export type DaltonizationColorFilter = 'Normal' | 'Deuteranomaly' | 'Protanomaly' | 'Tritanomaly';
export type ClickResponseTime = 'Short' | 'Medium' | 'Long';
export type RepeatClickInterval = 'Shortest' | 'Short' | 'Medium' | 'Long' | 'Longest';

type Listener<T> = (value: T) => void;

function createSetting<T>(initialValue: T) {
  let currentValue: T = initialValue;
  const listeners: Set<Listener<T>> = new Set();

  return {
    get(): Promise<T> {
      return Promise.resolve(currentValue);
    },
    set(value: T): Promise<void> {
      currentValue = value;
      listeners.forEach((listener) => listener(currentValue));
      return Promise.resolve();
    },
    on(listener: Listener<T>): void {
      listeners.add(listener);
    },
    off(listener?: Listener<T>): void {
      if (listener) {
        listeners.delete(listener);
        return;
      }
      listeners.clear();
    }
  };
}

const configListeners: Set<() => void> = new Set();

const config = {
  highContrastText: createSetting(false),
  invertColor: createSetting(false),
  animationOff: createSetting(false),
  audioMono: createSetting(false),
  mouseKey: createSetting(false),
  shortkey: createSetting(false),
  captions: createSetting(false),
  daltonizationState: createSetting(false),
  ignoreRepeatClick: createSetting(false),
  audioBalance: createSetting(0),
  shortkeyTarget: createSetting(''),
  daltonizationColorFilter: createSetting<DaltonizationColorFilter>('Normal'),
  clickResponseTime: createSetting<ClickResponseTime>('Short'),
  repeatClickInterval: createSetting<RepeatClickInterval>('Shortest'),
  shortkeyMultiTargets: createSetting([] as string[]),
  on(_event: string, callback: () => void): void {
    configListeners.add(callback);
  },
  off(_event: string, callback?: () => void): void {
    if (callback) {
      configListeners.delete(callback);
      return;
    }
    configListeners.clear();
  },
  enableAbility(_name: string, _capabilities: string[]): Promise<void> {
    configListeners.forEach((listener) => listener());
    return Promise.resolve();
  },
  disableAbility(_name: string): Promise<void> {
    configListeners.forEach((listener) => listener());
    return Promise.resolve();
  }
};

export default config;
