//
//  BackendClient.swift
//  Fido
//
//  Created by Liam Pallett on 2026-12-02.
//

import Foundation

/// Every HTTP call to the Fido backend, and nothing else.
///
/// Knows the endpoints and how to encode and decode their JSON, but holds no
/// state and knows nothing about the UI. `FidoStore` decides what to do with
/// what comes back.
struct BackendClient {
    var baseURL = URL(string: "http://127.0.0.1:8000")!

    /// Throws unless `GET /health` answers 200.
    func health() async throws {
        let (_, response) = try await URLSession.shared.data(from: url("health"))
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
    }

    /// Names of the models Ollama has installed.
    func models() async throws -> [String] {
        try await get("models")
    }

    /// All threads, most recently active first.
    func threads() async throws -> [ThreadSummary] {
        try await get("threads")
    }

    /// A thread's saved messages, oldest first.
    func messages(threadID: String) async throws -> [Message] {
        try await get("threads/\(threadID)/messages")
    }

    /// Creates an empty thread and returns its ID.
    func createThread() async throws -> String {
        var request = URLRequest(url: url("threads"))
        request.httpMethod = "POST"
        let (data, _) = try await URLSession.shared.data(for: request)
        return try makeDecoder().decode(NewThreadResponse.self, from: data).id
    }
    
    /// Renames a thread from a given ID.
    func renameThread(threadID: String, title: String) async throws {
        var request = URLRequest(url: url("threads/\(threadID)"))
        
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(ThreadPatch(title: title))
        
        let (_, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
    }
    
    /// Delete a thread from a given ID.
    func deleteThread(threadID: String) async throws {
        var request = URLRequest(url: url("threads/\(threadID)"))
        
        request.httpMethod = "DELETE"
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
    }

    /// Sends a prompt to a thread and returns the reply as a stream of events.
    ///
    /// Loop over it with `for try await event in ...`. The stream finishes when
    /// the backend closes the connection, and throws if the request or a line
    /// of the response fails.
    func sendPrompt(_ prompt: PromptRequest, to threadID: String) -> AsyncThrowingStream<StreamEvent, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    var request = URLRequest(url: url("threads/\(threadID)/messages"))
                    request.httpMethod = "POST"
                    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                    request.httpBody = try JSONEncoder().encode(prompt)

                    let decoder = makeDecoder()
                    let (bytes, _) = try await URLSession.shared.bytes(for: request)
                    for try await line in bytes.lines {
                        continuation.yield(try decoder.decode(StreamEvent.self, from: Data(line.utf8)))
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            // if whoever is looping stops early, stop the request too
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    // MARK: - Helpers

    private func url(_ path: String) -> URL {
        baseURL.appending(path: path)
    }

    /// The backend sends snake_case keys (`tool_name`, `created_at`); Swift uses camelCase.
    private func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }

    /// GET a path and decode its JSON body as `T`.
    private func get<T: Decodable>(_ path: String) async throws -> T {
        let (data, _) = try await URLSession.shared.data(from: url(path))
        return try makeDecoder().decode(T.self, from: data)
    }
}
