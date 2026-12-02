//
//  FidoStore.swift
//  Fido
//
//  Created by Liam Pallett on 2026-12-02.
//

import Foundation
import Observation

/// All of the app's state, and everything that changes it.
///
/// Views read from it and call its functions; they don't hold state of their
/// own or talk to the backend. Because it's `@Observable`, any view that reads
/// a property redraws when that property changes. It's a class so every view
/// shares the same one. (Everything in this app runs on the main thread by
/// default, which is what UI state needs, so no `@MainActor` is written here.)
@Observable
final class FidoStore {
    // Connection
    var connectionState: ConnectionState = .checking

    // Threads
    var threads: [ThreadSummary] = []
    var selectedThreadID: String?
    var messages: [Message] = []  // the selected thread's

    // Composer
    var draft = ""
    var models: [String] = []
    var selectedModel = UserDefaults.standard.string(forKey: "selectedModel") ?? "gemma4:12b-mlx" {
        // remembered between launches (@AppStorage only works inside views)
        didSet { UserDefaults.standard.set(selectedModel, forKey: "selectedModel") }
    }

    private let client = BackendClient()

    /// Checks the backend is up, then loads the threads and models.
    func connect() async {
        connectionState = .checking
        do {
            try await client.health()
            threads = try await client.threads()
            models = try await client.models()
            connectionState = .connected
        } catch {
            print("[Fido] connect failed:", error)
            connectionState = .unreachable
        }
    }

    /// Loads the selected thread's messages, or clears them if none is selected.
    func loadMessages() async {
        guard let selectedThreadID else {
            messages = []
            return
        }
        do {
            messages = try await client.messages(threadID: selectedThreadID)
        } catch {
            print("[Fido] loading messages failed:", error)
        }
    }

    /// Creates a thread, refreshes the list and selects the new one.
    func newThread() async {
        do {
            let id = try await client.createThread()
            threads = try await client.threads()
            selectedThreadID = id
        } catch {
            print("[Fido] new thread failed:", error)
        }
    }
    
    /// Renames a thread with a given threadID and new title
    func renameThread(_ threadID: String, title: String) async {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        
        do {
            try await client.renameThread(threadID: threadID, title: title)
            setLocalTitle(threadID, to: title)
        } catch {
            print("[Fido] renaming thread failed:", error)
        }
    }
    
    /// Deletes a thread with given threadID
    func deleteThread(_ threadID: String) async {
        do {
            try await client.deleteThread(threadID: threadID)
            
            threads.removeAll { $0.id == threadID }
            if threadID == selectedThreadID {
                selectedThreadID = nil
            }
        } catch {
            print("[Fido] deleting thread failed:", error)
        }
    }

    /// Sends the draft to the selected thread and streams the reply into `messages`.
    ///
    /// Builds the same shape of messages the backend saves: the prompt, then an
    /// assistant message for each model call, with a tool message after each
    /// tool result. So a live reply and a reloaded one look identical.
    func send() async {
        guard let threadID = selectedThreadID,
              !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        let prompt = PromptRequest(model: selectedModel, prompt: draft)
        draft = ""

        messages.append(Message(role: "user", content: prompt.prompt, toolName: nil))
        messages.append(Message(role: "assistant", content: "", toolName: nil))

        // If the user switches threads mid-reply, stop drawing this reply into
        // whatever thread is now showing. The backend still saves it, so it
        // appears when they come back.
        var stillShowing = true

        do {
            for try await event in client.sendPrompt(prompt, to: threadID) {
                if case .title(let title) = event {
                    setLocalTitle(threadID, to: title)
                    continue
                }
                if selectedThreadID != threadID { stillShowing = false }
                if stillShowing { apply(event) }
            }
        } catch {
            print("[Fido] send failed:", error)
        }
    }

    // MARK: - Helpers

    /// Adds one stream event to the reply being built at the end of `messages`.
    private func apply(_ event: StreamEvent) {
        let last = messages.count - 1
        switch event {
        case .content(let text):
            messages[last].content += text
        case .thinking(let text):
            messages[last].thinking += text
        case .toolCall(let call):
            messages[last].toolCalls.append(call)
        case .toolResult(let result):
            // the backend's next model call becomes a new assistant message
            messages.append(Message(role: "tool", content: result.result, toolName: result.name))
            messages.append(Message(role: "assistant", content: "", toolName: nil))
        default:
            break
        }
    }

    private func setLocalTitle(_ threadID: String, to title: String) {
        if let index = threads.firstIndex(where: { $0.id == threadID }) {
            threads[index].title = title
        }
    }
}

/// Whether the backend has answered `/health` yet.
enum ConnectionState {
    case checking
    case connected
    case unreachable
}
