import Testing

@testable import HTTP

@Test("Application")
private func application() async throws {
    let application = Application()

    application.route("/test", for: [.get]) {
        return Response(string: "test ok")
    }

    let request = Request(url: "/test", method: .get)
    let response = try await application.process(request)
    #expect(try await response.readBody() == ASCII("test ok"))
}

@Test("ApplicationBasePath")
private func applicationBasePath() async throws {
    let application = Application(basePath: "/v1")

    application.route("/test", for: [.get]) {
        return Response(string: "test ok")
    }
    let request = Request(url: "/v1/test", method: .get)
    let response = try await application.process(request)
    #expect(try await response.readBody() == ASCII("test ok"))
}

@Test("ApplicationMiddleware")
private func applicationMiddleware() async throws {
    struct FirstMiddleware: Middleware {
        public static func chain(
            with handler: @escaping RequestHandler
        ) -> RequestHandler {
            return { request in
                let response = try await handler(request)
                response.headers["Middleware"] = "first"
                response.headers["FirstMiddleware"] = "true"
                return response
            }
        }
    }

    struct SecondMiddleware: Middleware {
        public static func chain(
            with handler: @escaping RequestHandler
        ) -> RequestHandler {
            return { request in
                let response = try await handler(request)
                response.headers["Middleware"] = "second"
                response.headers["SecondMiddleware"] = "true"
                return response
            }
        }
    }

    let application = Application(middleware: [FirstMiddleware.self])

    application.route("/first", for: [.get]) {
        return Response(string: "first ok")
    }

    application.route(
        "/first-second",
        for: [.get],
        through: [SecondMiddleware.self]
    ) {
        return Response(string: "first-second ok")
    }
    let firstRequest = Request(url: "/first", method: .get)
    let firstResponse = try await application.process(firstRequest)
    #expect(try await firstResponse.readBody() == ASCII("first ok"))
    #expect(firstResponse.headers["Middleware"] == "first")
    #expect(firstResponse.headers["FirstMiddleware"] == "true")

    let secondRequest = Request(url: "/first-second", method: .get)
    let secondResponse = try await application.process(secondRequest)
    #expect(try await secondResponse.readBody() == ASCII("first-second ok"))
    #expect(secondResponse.headers["Middleware"] == "first")
    #expect(secondResponse.headers["FirstMiddleware"] == "true")
    #expect(secondResponse.headers["SecondMiddleware"] == "true")
}
