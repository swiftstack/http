import Testing

@testable import HTTP

@Test("MethodsVoid")
private func methodsVoid() async throws {
    let router = Router()

    let methodsCollection: [Router.MethodSet] = [
        [.get],
        [.head],
        [.post],
        [.put],
        [.delete],
        [.options]
    ]

    for methods in methodsCollection {
        router.route("/", for: methods) {
            return Response(status: .ok)
        }
    }

    let requestMethods: [Request.Method] = [
        .get, .head, .post, .put, .delete, .options
    ]

    for method in requestMethods {
        let request = Request(url: "/", method: method)
        let response = await router.handle(request)
        #expect(response?.status == .ok)
    }
}

@Test("AllVoid")
private func allVoid() async throws {
    let router = Router()

    router.route("/", for: .all) {
        return Response(status: .ok)
    }

    let methods: [Request.Method] = [
        .get, .head, .post, .put, .delete, .options
    ]

    for method in methods {
        let handler = try #require(router.findHandler(
            path: "/",
            methods: Router.MethodSet(method)
        ))
        let response = try? await handler(Request(url: "/", method: method))
        #expect(response?.status == .ok)
    }
}

@Test("GetRequest")
private func getRequest() async throws {
    let router = Router()

    router.route("/", for: [.get]) { (request: Request) in
        #expect(request.url == "/")
        #expect(request.method == .get)
        return Response(status: .ok)
    }

    let request = Request(url: "/", method: .get)
    let response = await router.handle(request)
    #expect(response?.status == .ok)
}

@Test("PostRequest")
private func postRequest() async throws {
    let router = Router()

    router.route("/", for: [.post]) { (request: Request) in
        #expect(request.url == "/")
        #expect(request.method == .post)
        return Response(status: .ok)
    }

    let request = Request(url: "/", method: .post)
    let response = await router.handle(request)
    #expect(response?.status == .ok)
}

@Test("UnicodeRoute")
private func unicodeRoute() async throws {
    let router = Router()

    router.route("/новости", for: [.get]) { (request: Request) in
        #expect(request.url == "/новости")
        #expect(request.method == .get)
        return Response(status: .ok)
    }

    let request = Request(url: "/новости", method: .get)
    let response = await router.handle(request)
    #expect(response?.status == .ok)
}
