import Testing
import Event
@testable import HTTP

@Test("JSON")
private func json() async throws {
    await setup(
        port: 6008,
        serverCode: { server in
            struct Model: Codable {
                var message: String
            }
            server.route("/", for: [.post]) { request in
                let model = try await request.decode(Model.self)
                #expect(model.message == "Hello, Server!")
                return try Response(
                    status: .ok,
                    body: Model(message: "Hello, Client!")
                )
            }
        },
        clientCode: { client in
            let message = ["message": "Hello, Server!"]
            let response = try await client.post(path: "/", object: message)
            #expect(response.status == .ok)
            let body = try await response.readBody()
            #expect(body == ASCII("{\"message\":\"Hello, Client!\"}"))
        }
    )
}

@Test("FormEncoded")
private func formEncoded() async throws {
    await setup(
        port: 6009,
        serverCode: { server in
            struct Model: Decodable {
                var message: String
            }
            server.route("/", for: [.post]) { request in
                let model = try await request.decode(Model.self)
                #expect(model.message == "Hello, Server!")
                return try Response(
                    body: ["message": "Hello, Client!"],
                    contentType: .formURLEncoded)
            }
        },
        clientCode: { client in
            struct Query: Encodable {
                let message = "Hello, Server!"
            }
            let response = try await client.post(
                path: "/",
                object: Query(),
                contentType: .formURLEncoded)
            #expect(response.status == .ok)
            let body = try await response.readBody()
            #expect(body == ASCII("message=Hello,%20Client!"))
        }
    )
}

@Test("String")
private func string() async throws {
    await setup(
        port: 6010,
        serverCode: { server in
            struct Model: Codable {
                var message: String
            }
            server.route("/", for: [.post]) { request in
                let message = try await request.decode(String.self)
                #expect(message == "Hello, Server!")
                return Response(status: .ok, body: "Hello, Client!")
            }
        },
        clientCode: { client in
            let message = "Hello, Server!"
            let request = try Request(url: "/", method: .post, body: message)
            let response = try await client.makeRequest(request)
            #expect(response.status == .ok)
            let body = try await response.readBody()
            #expect(body == ASCII("Hello, Client!"))
        }
    )
}
