import Testing
import Event
import HTTP

func setup(
    port: Port,
    serverCode: @escaping @Sendable (Server) async throws -> Void,
    clientCode: @escaping @Sendable (Client) async throws -> Void,
    sourceLocation: Testing.SourceLocation = #_sourceLocation
) async {
    Task {
        await #expect(throws: Never.self) {
            let server = try Server(host: "127.0.0.1", port: port)
            try await serverCode(server)
            try await server.start()
        }
        await loop.terminate()
    }

    Task {
        await #expect(throws: Never.self) {
            let client = Client(host: "127.0.0.1", port: port)
            try await Task.sleep(for: .milliseconds(1))
            try await client.connect()
            try await clientCode(client)
        }
        await loop.terminate()
    }

    await loop.run()
}
