import { afterAll, afterEach, beforeEach, describe, expect, it } from '@ohos/hypium'

import config, { RepeatClickInterval } from '../main/ets/compat/accessibilityConfigCompat'
import { createAccessibilityScreenTouchPage } from './accessibilityScreenTouchRouteCapture'
import '../main/ets/pages/accessibilityScreenTouch'

interface ResourceReference {
  id: number
}

interface AccessibilityScreenTouchLike {
  ignoreRepeatClickTimeText: ResourceReference | string
  setNumberBecomeValue(value: number): void
  aboutToBeDeleted?(): void
}

interface RepeatClickMapping {
  value: number
  interval: RepeatClickInterval
  resourceId: number
}

const SHORTEST_RESOURCE_ID = 0x0200013d
const SHORT_RESOURCE_ID = 0x0200013c
const CENTRE_RESOURCE_ID = 0x02000095
const LONG_RESOURCE_ID = 0x020000d5
const LONGEST_RESOURCE_ID = 0x020000d6

const REPEAT_CLICK_MAPPINGS: Array<RepeatClickMapping> = [
  { value: 0, interval: 'Shortest', resourceId: SHORTEST_RESOURCE_ID },
  { value: 25, interval: 'Short', resourceId: SHORT_RESOURCE_ID },
  { value: 50, interval: 'Medium', resourceId: CENTRE_RESOURCE_ID },
  { value: 75, interval: 'Long', resourceId: LONG_RESOURCE_ID },
  { value: 100, interval: 'Longest', resourceId: LONGEST_RESOURCE_ID }
]

let page: AccessibilityScreenTouchLike

async function waitForAsyncQueue(): Promise<void> {
  await Promise.resolve()
  await Promise.resolve()
}

async function resetConfigState(): Promise<void> {
  await config.repeatClickInterval.set('Shortest')
}

function createPage(): AccessibilityScreenTouchLike {
  return createAccessibilityScreenTouchPage() as AccessibilityScreenTouchLike
}

function getResourceId(resource: ResourceReference | string): number {
  return (resource as ResourceReference).id
}

export default function accessibilityScreenTouchTest() {
  describe('accessibilityScreenTouchTest', () => {
    beforeEach(async () => {
      await resetConfigState()
      page = createPage()
    })

    afterEach(async () => {
      page.aboutToBeDeleted?.()
      await resetConfigState()
    })

    afterAll(async () => {
      await resetConfigState()
    })

    it('maps repeat click values to enum and label resources', 0, async () => {
      for (let index = 0; index < REPEAT_CLICK_MAPPINGS.length; index++) {
        const mapping = REPEAT_CLICK_MAPPINGS[index]

        page.setNumberBecomeValue(mapping.value)
        await waitForAsyncQueue()

        expect(await config.repeatClickInterval.get()).assertEqual(mapping.interval)
        expect(getResourceId(page.ignoreRepeatClickTimeText)).assertEqual(mapping.resourceId)
      }
    })

    it('falls back to shortest when repeat click value is unsupported', 0, async () => {
      await config.repeatClickInterval.set('Longest')

      page.setNumberBecomeValue(42)
      await waitForAsyncQueue()

      expect(await config.repeatClickInterval.get()).assertEqual('Shortest')
      expect(getResourceId(page.ignoreRepeatClickTimeText)).assertEqual(SHORTEST_RESOURCE_ID)
    })
  })
}
