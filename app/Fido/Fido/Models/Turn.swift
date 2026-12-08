//
//  Turn.swift
//  Fido
//
//  Created by Liam Pallett on 2026-11-24.
//

import Foundation

/// One item in a turn's activity: a block of thinking, or one tool call.
enum Step {
    case thinking(String)
    /// `result` is `nil` until the tool's result arrives.
    case tool(name: String, result: String?)
}

/// One prompt and everything that happened until the reply: what the views
/// draw for each exchange. Built from a thread's messages by `groupIntoTurns`.
struct Turn: Identifiable {
    /// Borrowed from the prompt's message, so it stays the same on every redraw.
    let id: UUID
    var prompt: String = ""
    /// Thinking and tool calls, in the order they happened.
    var steps: [Step] = []
    var reply: String = ""
    /// One entry per model call that reported metrics. Empty for turns saved
    /// before Fido recorded them.
    var metrics: [Metrics] = []

    // MARK: Totals across this turn's model calls

    /// Wall-clock time for the whole turn, in nanoseconds (loading the model,
    /// reading the prompt and generating, for every model call).
    var totalDuration: Int {
        metrics.compactMap(\.totalDuration).reduce(0, +)
    }
    
    /// Tokens the model generated, across every model call.
    var outputTokens: Int {
        metrics.compactMap(\.evalCount).reduce(0, +)
    }
    
    /// Generation speed: output tokens per second spent generating them. Leaves
    /// out loading and prompt reading. `nil` if there's no timing to divide by.
    var tokensPerSecond: Double? {
        let evalDuration = metrics.compactMap(\.evalDuration).reduce(0, +)
        guard evalDuration > 0 else { return nil }
        return Double(outputTokens) / (Double(evalDuration) / 1_000_000_000)
    }
    
    /// The model that wrote the final reply.
    var model: String? {
        metrics.last?.model
    }
}

/// Groups a thread's messages into turns: each user message starts one, and
/// the assistant and tool messages after it fill in its steps, reply and
/// metrics. Messages before the first prompt are skipped.
func groupIntoTurns(_ messages: [Message]) -> [Turn] {
    var turns: [Turn] = []
    
    for message in messages {
        if turns.isEmpty && message.role != "user" { continue }
        switch message.role {
        case "user":
            let turn = Turn(id: message.id, prompt: message.content)
            turns.append(turn)
        case "assistant":
            if !message.thinking.isEmpty {
                turns[turns.count - 1].steps.append(.thinking(message.thinking))
            }
            for call in message.toolCalls {
                turns[turns.count - 1].steps.append(.tool(name: call.name, result: nil))
            }
            if !message.content.isEmpty {
                turns[turns.count - 1].reply += message.content
            }
            if let metrics = message.metrics {
                turns[turns.count - 1].metrics.append(metrics)
            }
        case "tool":
            // Give this result to the first tool step of the same name that's
            // still waiting for one. Results arrive in the order the calls were
            // made, so two calls to the same tool still get the right results.
            let last = turns.count - 1
            let waiting = turns[last].steps.firstIndex { step in
                if case .tool(let name, .none) = step { return name == message.toolName }
                return false
            }
            if let index = waiting {
                turns[last].steps[index] = .tool(name: message.toolName ?? "", result: message.content)
            }
        default:
            break
        }
    }
    
    return turns
}
