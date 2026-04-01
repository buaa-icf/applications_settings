type RouteBuilder = () => Object

interface CapturedRouteRegistration {
  builder: RouteBuilder
  pagePath: string
  pageFullPath: string
}

interface RouteOptions {
  pagePath?: string
  pageFullPath?: string
}

type RegisterNamedRoute = (builder: RouteBuilder, name: string, options: RouteOptions) => void

interface GlobalObject {
  registerNamedRoute?: RegisterNamedRoute
  __accessibilityScreenTouchCapturedRoutes__?: Array<CapturedRouteRegistration>
  __accessibilityScreenTouchOriginalRegisterNamedRoute__?: RegisterNamedRoute
}

const ACCESSIBILITY_SCREEN_TOUCH_PAGE_PATH = 'pages/accessibilityScreenTouch'
const ACCESSIBILITY_SCREEN_TOUCH_PAGE_FULL_PATH = 'product/phone/src/main/ets/pages/accessibilityScreenTouch'

const globalObject = new Function('return this')() as GlobalObject

function getCapturedRoutes(): Array<CapturedRouteRegistration> {
  const capturedRoutes = globalObject.__accessibilityScreenTouchCapturedRoutes__
  if (capturedRoutes) {
    return capturedRoutes
  }

  const newCapturedRoutes: Array<CapturedRouteRegistration> = []
  globalObject.__accessibilityScreenTouchCapturedRoutes__ = newCapturedRoutes
  return newCapturedRoutes
}

function installRegisterNamedRouteCapture(): void {
  const originalRegisterNamedRoute = globalObject.registerNamedRoute
  const installedRegisterNamedRoute = globalObject.__accessibilityScreenTouchOriginalRegisterNamedRoute__
  if (!originalRegisterNamedRoute || installedRegisterNamedRoute) {
    return
  }

  globalObject.__accessibilityScreenTouchOriginalRegisterNamedRoute__ = originalRegisterNamedRoute
  globalObject.registerNamedRoute = ((builder: RouteBuilder, name: string, options: RouteOptions) => {
    if (options.pagePath === ACCESSIBILITY_SCREEN_TOUCH_PAGE_PATH ||
      options.pageFullPath === ACCESSIBILITY_SCREEN_TOUCH_PAGE_FULL_PATH) {
      getCapturedRoutes().push({
        builder,
        pagePath: options.pagePath ?? '',
        pageFullPath: options.pageFullPath ?? ''
      })
    }

    originalRegisterNamedRoute(builder, name, options)
  }) as RegisterNamedRoute
}

installRegisterNamedRouteCapture()

export function createAccessibilityScreenTouchPage(): Object {
  const capturedRoutes = getCapturedRoutes()
  if (capturedRoutes.length === 0) {
    throw new Error('failed to capture accessibilityScreenTouch route builder')
  }

  return capturedRoutes[capturedRoutes.length - 1].builder()
}
