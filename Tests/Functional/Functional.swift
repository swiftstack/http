import Testing
import Event
@testable import HTTP

private func setup(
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

@Test("Request")
private func request() async throws {
    await setup(
        port: 6000,
        serverCode: { server in
            server.route("/", for: [.get]) {
                return Response(status: .ok)
            }
        },
        clientCode: { client in
            let request = Request(url: "/", method: .get)
            let response = try await client.makeRequest(request)
            #expect(response.status == .ok)
            #expect(try await response.readBody() == [])
        }
    )
}

@Test("Get")
private func get() async throws {
    await setup(
        port: 6001,
        serverCode: { server in
            server.route("/", for: [.get]) {
                return Response(status: .ok)
            }
        },
        clientCode: { client in
            let response = try await client.get(path: "/")
            #expect(response.status == .ok)
            #expect(try await response.readBody() == [])
        }
    )
}

@Test("Head")
private func head() async throws {
    await setup(
        port: 6002,
        serverCode: { server in
            server.route("/", for: [.head]) {
                return Response(status: .ok)
            }
        },
        clientCode: { client in
            let response = try await client.head(path: "/")
            #expect(response.status == .ok)
            #expect(try await response.readBody() == [])
        }
    )
}

@Test("Post")
private func post() async throws {
    await setup(
        port: 6003,
        serverCode: { server in
            server.route("/", for: [.post]) {
                return Response(status: .ok)
            }
        },
        clientCode: { client in
            let response = try await client.post(path: "/")
            #expect(response.status == .ok)
            #expect(try await response.readBody() == [])
        }
    )
}

@Test("Put")
private func put() async throws {
    await setup(
        port: 6004,
        serverCode: { server in
            server.route("/", for: [.put]) {
                return Response(status: .ok)
            }
        },
        clientCode: { client in
            let response = try await client.put(path: "/")
            #expect(response.status == .ok)
            #expect(try await response.readBody() == [])
        }
    )
}

@Test("Delete")
private func delete() async throws {
    await setup(
        port: 6005,
        serverCode: { server in
            server.route("/", for: [.delete]) {
                return Response(status: .ok)
            }
        },
        clientCode: { client in
            let response = try await client.delete(path: "/")
            #expect(response.status == .ok)
            #expect(try await response.readBody() == [])
        }
    )
}

@Test("Options")
private func options() async throws {
    await setup(
        port: 6006,
        serverCode: { server in
            server.route("/", for: [.options]) {
                return Response(status: .ok)
            }
        },
        clientCode: { client in
            let response = try await client.options(path: "/")
            #expect(response.status == .ok)
            #expect(try await response.readBody() == [])
        }
    )
}

@Test("All")
private func all() async throws {
    await setup(
        port: 6007,
        serverCode: { server in
            server.route("/", for: .all) {
                return Response(status: .ok)
            }
        },
        clientCode: { client in
            let getResponse = try await client.get(path: "/")
            #expect(getResponse.status == .ok)

            let headResponse = try await client.head(path: "/")
            #expect(headResponse.status == .ok)

            let postResponse = try await client.post(path: "/")
            #expect(postResponse.status == .ok)

            let putResponse = try await client.put(path: "/")
            #expect(putResponse.status == .ok)

            let deleteResponse = try await client.delete(path: "/")
            #expect(deleteResponse.status == .ok)

            let optionsResponse = try await client.post(path: "/")
            #expect(optionsResponse.status == .ok)
        }
    )
}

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
