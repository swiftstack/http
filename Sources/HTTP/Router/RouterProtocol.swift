// We want the same '.route' APIs for Server and Application
// but while Server registers it directly in the Router
// Application needs to store them until it get passed to the Server

public protocol RouterProtocol: AnyObject {
    var middleware: [Middleware.Type] { get set }

    func registerRoute(
        path: String,
        methods: Router.MethodSet,
        middleware: [Middleware.Type],
        handler: @escaping RequestHandler
    )
}

extension RouterProtocol {
    @inlinable
    public func route(
        _ path: String,
        for methods: Router.MethodSet,
        through middleware: [Middleware.Type] = [],
        to handler: @escaping () async throws -> Response
    ) {
        let handler: RequestHandler = { _ in
            return try await handler()
        }
        registerRoute(
            path: path,
            methods: methods,
            middleware: middleware,
            handler: handler
        )
    }

    @inlinable
    public func route(
        _ path: String,
        for methods: Router.MethodSet,
        through middleware: [Middleware.Type] = [],
        to handler: @escaping (Request) async throws -> Response
    ) {
        registerRoute(
            path: path,
            methods: methods,
            middleware: middleware,
            handler: handler
        )
    }
}
