// import Logger
import Testing

@testable import HTTP

@Test("InternalServerError")
private func internalServerError() async throws {
    // TODO: Check if needed for logger
    // Log.isEnabled = false

    let router = Router(middleware: [ErrorHandlerMiddleware.self])

    struct Error: Swift.Error {}

    router.route("/", for: [.get]) {
        throw Error()
    }

    let request = Request(url: "/", method: .get)
    let response = await router.handle(request)
    #expect(response?.status == .internalServerError)
}

@Test("NotFound")
private func notFound() async throws {
    // TODO: Check if needed for logger
    // Log.isEnabled = false

    let router = Router(middleware: [ErrorHandlerMiddleware.self])

    router.route("/", for: [.get]) {
        throw Server.Error.notFound
    }

    let request = Request(url: "/", method: .get)
    let response = await router.handle(request)
    #expect(response?.status == .notFound)
}
