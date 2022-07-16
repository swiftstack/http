import Log
import Test

@testable import HTTP

await Test("InternalServerError") {
    Log.isEnabled = false

    let router = Router(middleware: [ErrorHandlerMiddleware.self])

    struct Error: Swift.Error {}

    router.route(get: "/") {
        throw Error()
    }

    let request = Request(url: "/", method: .get)
    let response = await router.handleRequest(request)
    expect(response?.status == .internalServerError)
}

await Test("NotFound") {
    Log.isEnabled = false

    let router = Router(middleware: [ErrorHandlerMiddleware.self])

    router.route(get: "/") {
        throw Server.Error.notFound
    }

    let request = Request(url: "/", method: .get)
    let response = await router.handleRequest(request)
    expect(response?.status == .notFound)
}
