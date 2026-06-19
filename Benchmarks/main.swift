import HTTP
import Event

Task {
    let server = try! Server(host: "0.0.0.0", port: 8080)

    server.route("/plaintext", for: [.get]) {
        .init(string: "Hello, World!")
    }

    try! await server.start()
}

await loop.run()
