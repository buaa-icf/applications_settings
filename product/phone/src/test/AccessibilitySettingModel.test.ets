import { afterAll, beforeEach, describe, expect, it } from '@ohos/hypium'

import { AccessibilitySettingModel } from '../main/ets/model/accessibilityImpl/AccessibilitySettingModel'
import config, {
  ClickResponseTime,
  DaltonizationColorFilter,
  RepeatClickInterval
} from '../main/ets/compat/accessibilityConfigCompat'

async function waitForAsyncQueue(): Promise<void> {
  await Promise.resolve()
  await Promise.resolve()
}

function createRejectedSetPromise(): Promise<void> {
  return new Promise<void>((resolve, reject) => {
    reject(new Error('mock set failure'))
  })
}

class RejectedSetting<T> {
  private currentValue: T

  constructor(currentValue: T) {
    this.currentValue = currentValue
  }

  get(): Promise<T> {
    return Promise.resolve(this.currentValue)
  }

  set(_value: T): Promise<void> {
    return createRejectedSetPromise()
  }

  on(_listener: (value: T) => void): void {
  }

  off(_listener?: (value: T) => void): void {
  }
}

async function resetConfigState(): Promise<void> {
  await config.highContrastText.set(false)
  await config.invertColor.set(false)
  await config.animationOff.set(false)
  await config.audioMono.set(false)
  await config.mouseKey.set(false)
  await config.shortkey.set(false)
  await config.captions.set(false)
  await config.daltonizationState.set(false)
  await config.ignoreRepeatClick.set(false)
  await config.audioBalance.set(0)
  await config.shortkeyTarget.set('')
  await config.daltonizationColorFilter.set('Normal')
  await config.clickResponseTime.set('Short')
  await config.repeatClickInterval.set('Shortest')
  await config.shortkeyMultiTargets.set([])
}

export default function AccessibilitySettingModelTest() {
  describe('AccessibilitySettingModelTest', () => {
    beforeEach(async () => {
      await resetConfigState()
    })

    afterAll(async () => {
      await resetConfigState()
    })

    it('sets boolean accessibility switches by config key', 0, async () => {
      AccessibilitySettingModel.accessibilityConfigSetting('highContrastText', true)
      AccessibilitySettingModel.accessibilityConfigSetting('invertColor', true)
      AccessibilitySettingModel.accessibilityConfigSetting('animationOff', true)
      AccessibilitySettingModel.accessibilityConfigSetting('audioMono', true)
      AccessibilitySettingModel.accessibilityConfigSetting('mouseKey', true)
      AccessibilitySettingModel.accessibilityConfigSetting('shortKey', true)
      AccessibilitySettingModel.accessibilityConfigSetting('captions', true)
      AccessibilitySettingModel.accessibilityConfigSetting('daltonizationState', true)
      AccessibilitySettingModel.accessibilityConfigSetting('ignoreRepeatClick', true)
      await waitForAsyncQueue()

      expect(await config.highContrastText.get()).assertTrue()
      expect(await config.invertColor.get()).assertTrue()
      expect(await config.animationOff.get()).assertTrue()
      expect(await config.audioMono.get()).assertTrue()
      expect(await config.mouseKey.get()).assertTrue()
      expect(await config.shortkey.get()).assertTrue()
      expect(await config.captions.get()).assertTrue()
      expect(await config.daltonizationState.get()).assertTrue()
      expect(await config.ignoreRepeatClick.get()).assertTrue()

      AccessibilitySettingModel.accessibilityConfigSetting('highContrastText', false)
      AccessibilitySettingModel.accessibilityConfigSetting('invertColor', false)
      AccessibilitySettingModel.accessibilityConfigSetting('animationOff', false)
      AccessibilitySettingModel.accessibilityConfigSetting('audioMono', false)
      AccessibilitySettingModel.accessibilityConfigSetting('mouseKey', false)
      AccessibilitySettingModel.accessibilityConfigSetting('shortKey', false)
      AccessibilitySettingModel.accessibilityConfigSetting('captions', false)
      AccessibilitySettingModel.accessibilityConfigSetting('daltonizationState', false)
      AccessibilitySettingModel.accessibilityConfigSetting('ignoreRepeatClick', false)
      await waitForAsyncQueue()

      expect(await config.highContrastText.get()).assertFalse()
      expect(await config.invertColor.get()).assertFalse()
      expect(await config.animationOff.get()).assertFalse()
      expect(await config.audioMono.get()).assertFalse()
      expect(await config.mouseKey.get()).assertFalse()
      expect(await config.shortkey.get()).assertFalse()
      expect(await config.captions.get()).assertFalse()
      expect(await config.daltonizationState.get()).assertFalse()
      expect(await config.ignoreRepeatClick.get()).assertFalse()
    })

    it('ignores unknown accessibility switch keys', 0, async () => {
      AccessibilitySettingModel.accessibilityConfigSetting('unknownConfig', true)
      await waitForAsyncQueue()

      expect(await config.highContrastText.get()).assertFalse()
      expect(await config.ignoreRepeatClick.get()).assertFalse()
    })

    it('updates audio balance and short key target', 0, async () => {
      AccessibilitySettingModel.accessibilityAudioBalanceSetting(35)
      AccessibilitySettingModel.accessibilityShortKeyStateSet('com.ohos.accessibility')
      await waitForAsyncQueue()

      expect(await config.audioBalance.get()).assertEqual(35)
      expect(await config.shortkeyTarget.get()).assertEqual('com.ohos.accessibility')
    })

    it('updates enum based accessibility settings', 0, async () => {
      const colorFilter: DaltonizationColorFilter = 'Protanomaly'
      const clickResponseTime: ClickResponseTime = 'Long'
      const repeatClickInterval: RepeatClickInterval = 'Medium'

      AccessibilitySettingModel.accessibilityColorCorrectionSet(colorFilter)
      AccessibilitySettingModel.accessibilityClickResponseTimeSet(clickResponseTime)
      AccessibilitySettingModel.accessibilityIgnoreRepeatClickTimeSet(repeatClickInterval)
      await waitForAsyncQueue()

      expect(await config.daltonizationColorFilter.get()).assertEqual(colorFilter)
      expect(await config.clickResponseTime.get()).assertEqual(clickResponseTime)
      expect(await config.repeatClickInterval.get()).assertEqual(repeatClickInterval)
    })

    it('updates multi target short key list', 0, async () => {
      const targetList: Array<string> = ['screenReader', 'magnification', 'caption']

      AccessibilitySettingModel.accessibilityShortKeyMultiTargetsSet(targetList)
      await waitForAsyncQueue()

      expect(await config.shortkeyMultiTargets.get()).assertDeepEquals(targetList)
    })

    it('keeps boolean switch state unchanged when setter rejects', 0, async () => {
      const originalHighContrastText = config.highContrastText
      const originalInvertColor = config.invertColor
      const originalAnimationOff = config.animationOff
      const originalAudioMono = config.audioMono
      const originalMouseKey = config.mouseKey
      const originalShortKey = config.shortkey
      const originalCaptions = config.captions
      const originalDaltonizationState = config.daltonizationState
      const originalIgnoreRepeatClick = config.ignoreRepeatClick

      config.highContrastText = new RejectedSetting<boolean>(false)
      config.invertColor = new RejectedSetting<boolean>(false)
      config.animationOff = new RejectedSetting<boolean>(false)
      config.audioMono = new RejectedSetting<boolean>(false)
      config.mouseKey = new RejectedSetting<boolean>(false)
      config.shortkey = new RejectedSetting<boolean>(false)
      config.captions = new RejectedSetting<boolean>(false)
      config.daltonizationState = new RejectedSetting<boolean>(false)
      config.ignoreRepeatClick = new RejectedSetting<boolean>(false)

      try {
        AccessibilitySettingModel.accessibilityConfigSetting('highContrastText', true)
        AccessibilitySettingModel.accessibilityConfigSetting('invertColor', true)
        AccessibilitySettingModel.accessibilityConfigSetting('animationOff', true)
        AccessibilitySettingModel.accessibilityConfigSetting('audioMono', true)
        AccessibilitySettingModel.accessibilityConfigSetting('mouseKey', true)
        AccessibilitySettingModel.accessibilityConfigSetting('shortKey', true)
        AccessibilitySettingModel.accessibilityConfigSetting('captions', true)
        AccessibilitySettingModel.accessibilityConfigSetting('daltonizationState', true)
        AccessibilitySettingModel.accessibilityConfigSetting('ignoreRepeatClick', true)
        await waitForAsyncQueue()

        expect(await config.highContrastText.get()).assertFalse()
        expect(await config.invertColor.get()).assertFalse()
        expect(await config.animationOff.get()).assertFalse()
        expect(await config.audioMono.get()).assertFalse()
        expect(await config.mouseKey.get()).assertFalse()
        expect(await config.shortkey.get()).assertFalse()
        expect(await config.captions.get()).assertFalse()
        expect(await config.daltonizationState.get()).assertFalse()
        expect(await config.ignoreRepeatClick.get()).assertFalse()
      } finally {
        config.highContrastText = originalHighContrastText
        config.invertColor = originalInvertColor
        config.animationOff = originalAnimationOff
        config.audioMono = originalAudioMono
        config.mouseKey = originalMouseKey
        config.shortkey = originalShortKey
        config.captions = originalCaptions
        config.daltonizationState = originalDaltonizationState
        config.ignoreRepeatClick = originalIgnoreRepeatClick
      }
    })

    it('keeps audio balance and short key target unchanged when setter rejects', 0, async () => {
      const originalAudioBalance = config.audioBalance
      const originalShortKeyTarget = config.shortkeyTarget

      config.audioBalance = new RejectedSetting<number>(0)
      config.shortkeyTarget = new RejectedSetting<string>('')

      try {
        AccessibilitySettingModel.accessibilityAudioBalanceSetting(35)
        AccessibilitySettingModel.accessibilityShortKeyStateSet('com.ohos.accessibility')
        await waitForAsyncQueue()

        expect(await config.audioBalance.get()).assertEqual(0)
        expect(await config.shortkeyTarget.get()).assertEqual('')
      } finally {
        config.audioBalance = originalAudioBalance
        config.shortkeyTarget = originalShortKeyTarget
      }
    })

    it('keeps enum and list settings unchanged when setter rejects', 0, async () => {
      const originalDaltonizationColorFilter = config.daltonizationColorFilter
      const originalClickResponseTime = config.clickResponseTime
      const originalRepeatClickInterval = config.repeatClickInterval
      const originalShortKeyMultiTargets = config.shortkeyMultiTargets

      config.daltonizationColorFilter = new RejectedSetting<DaltonizationColorFilter>('Normal')
      config.clickResponseTime = new RejectedSetting<ClickResponseTime>('Short')
      config.repeatClickInterval = new RejectedSetting<RepeatClickInterval>('Shortest')
      config.shortkeyMultiTargets = new RejectedSetting<Array<string>>([])

      try {
        AccessibilitySettingModel.accessibilityColorCorrectionSet('Protanomaly')
        AccessibilitySettingModel.accessibilityClickResponseTimeSet('Long')
        AccessibilitySettingModel.accessibilityIgnoreRepeatClickTimeSet('Medium')
        AccessibilitySettingModel.accessibilityShortKeyMultiTargetsSet(['screenReader', 'caption'])
        await waitForAsyncQueue()

        expect(await config.daltonizationColorFilter.get()).assertEqual('Normal')
        expect(await config.clickResponseTime.get()).assertEqual('Short')
        expect(await config.repeatClickInterval.get()).assertEqual('Shortest')
        expect(await config.shortkeyMultiTargets.get()).assertDeepEquals([])
      } finally {
        config.daltonizationColorFilter = originalDaltonizationColorFilter
        config.clickResponseTime = originalClickResponseTime
        config.repeatClickInterval = originalRepeatClickInterval
        config.shortkeyMultiTargets = originalShortKeyMultiTargets
      }
    })
  })
}
