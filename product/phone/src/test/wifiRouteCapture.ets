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

interface GlobalObjectLike {
  registerNamedRoute?: RegisterNamedRoute
  __wifiCapturedRoutes__?: Array<CapturedRouteRegistration>
  __wifiOriginalRegisterNamedRoute__?: RegisterNamedRoute
}

const WIFI_PAGE_PATH = 'pages/wifi'
const WIFI_PAGE_FULL_PATH = 'product/phone/src/main/ets/pages/wifi'

const globalObject = new Function('return this')() as GlobalObjectLike

function getCapturedRoutes(): Array<CapturedRouteRegistration> {
  const capturedRoutes = globalObject.__wifiCapturedRoutes__
  if (capturedRoutes) {
    return capturedRoutes
  }

  const newCapturedRoutes: Array<CapturedRouteRegistration> = []
  globalObject.__wifiCapturedRoutes__ = newCapturedRoutes
  return newCapturedRoutes
}

function installRegisterNamedRouteCapture(): void {
  const originalRegisterNamedRoute = globalObject.registerNamedRoute
  const installedRegisterNamedRoute = globalObject.__wifiOriginalRegisterNamedRoute__
  if (!originalRegisterNamedRoute || installedRegisterNamedRoute) {
    return
  }

  globalObject.__wifiOriginalRegisterNamedRoute__ = originalRegisterNamedRoute
  globalObject.registerNamedRoute = ((builder: RouteBuilder, name: string, options: RouteOptions) => {
    if (options.pagePath === WIFI_PAGE_PATH || options.pageFullPath === WIFI_PAGE_FULL_PATH) {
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

export function createWifiPage(): Object {
  const capturedRoutes = getCapturedRoutes()
  if (capturedRoutes.length === 0) {
    throw new Error('failed to capture wifi route builder')
  }

  return capturedRoutes[capturedRoutes.length - 1].builder()
}
