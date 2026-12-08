//
//  ThreadView.swift
//  Fido
//
//  Created by Liam Pallett on 2026-11-23.
//

import AppKit
import Foundation
import SwiftUI
import Textual

/// The selected thread's turns: prompt, activity block, reply.
struct ThreadView: View {
    let messages: [Message]
    @State private var copiedTurnID: UUID?
    
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                ForEach(groupIntoTurns(messages)) { turn in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("User")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        StructuredText(markdown: turn.prompt)
                            .textual.textSelection(.enabled)
                        
                        // hide the label until the model has produced something
                        if !turn.steps.isEmpty || !turn.reply.isEmpty {
                            Text("Assistant")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        if !turn.steps.isEmpty {
                            DisclosureGroup("Activity") {
                                VStack(alignment: .leading, spacing: 8) {
                                    ForEach(turn.steps.indices, id: \.self) { index in
                                        switch turn.steps[index] {
                                        case .thinking(let text):
                                            Text(text)
                                                .textSelection(.enabled)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        case .tool(let name, let result):
                                            DisclosureGroup {
                                                Text(result ?? "Running…")
                                                    .font(.callout.monospaced())
                                                    .textSelection(.enabled)
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                            } label: {
                                                Label("Used \(name)", systemImage: "wrench.and.screwdriver")
                                            }
                                        }
                                    }
                                }
                            }
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .padding(.bottom, 8)
                        }
                        
                        StructuredText(markdown: turn.reply)
                            .textual.textSelection(.enabled)
                        
                        if !turn.reply.isEmpty {
                            HStack {
                                Button {
                                    NSPasteboard.general.clearContents()
                                    NSPasteboard.general.setString(turn.reply, forType: .string)
                                    copiedTurnID = turn.id
                                } label: {
                                    Image(systemName: copiedTurnID == turn.id ? "checkmark" : "doc.on.doc")
                                }
                                .buttonStyle(.borderless)   // no button chrome: just the icon
                                .help("Copy reply")
                                .onHover { hovering in
                                    if !hovering && copiedTurnID == turn.id { copiedTurnID = nil }
                                }
                                
                                let turnStats = stats(for: turn)
                                if !turnStats.isEmpty {
                                    HStack(spacing: 12) {
                                        ForEach(turnStats, id: \.value) { stat in
                                            Text(stat.value).help(stat.explanation)
                                        }
                                    }
                                }
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding()
        }
        .defaultScrollAnchor(.bottom)
    }
}

private struct Stat {
    let value: String
    let explanation: String
}

private func stats(for turn: Turn) -> [Stat] {
    var stats: [Stat] = []
    if let model = turn.model {
        stats.append(Stat(
            value: model,
            explanation: "The model that wrote this reply."
        ))
    }
    if turn.totalDuration > 0 {
        let duration = Double(turn.totalDuration) / 1_000_000_000
        stats.append(Stat(
            value: String(format: "%.1fs", duration),
            explanation: "Total duration for this reply, including initial model loading."
        ))
    }
    if turn.outputTokens > 0 {
        let tokens = turn.outputTokens
        stats.append(Stat(
            value: "\(tokens) tok",
            explanation: "Total generated tokens for this turn."
        ))
        
    }
    if let tokensPerSecond = turn.tokensPerSecond {
        stats.append(Stat(
            value: "\(Int(tokensPerSecond)) tok/s",
            explanation: "Tokens generated per second."
        ))
    }
    return stats
}
