//
//  ContentView.swift
//  Fido
//
//  Created by Liam Pallett on 2026-11-23.
//

import SwiftUI

/// The window: a connection screen until the backend answers, then the
/// sidebar, the selected thread and the composer.
struct ContentView: View {
    @State private var store = FidoStore()

    var body: some View {
        Group {
            switch store.connectionState {
            case .checking:
                ProgressView("Connecting")

            case .unreachable:
                ContentUnavailableView {
                    Label("Connection to backend failed", systemImage: "wifi.exclamationmark")
                } description: {
                    Text("Backend is offline. Check LaunchAgent service")
                } actions: {
                    Button("Retry") { Task { await store.connect() } }
                }

            case .connected:
                NavigationSplitView {
                    SidebarView(store: store)
                } detail: {
                    VStack(spacing: 0) {
                        if store.messages.isEmpty {
                            Spacer()
                            Text("Message Fido to start a thread.")
                            Spacer()
                        } else {
                            ThreadView(messages: store.messages)
                        }
                        ComposerView(store: store)
                    }
                }
            }
        }
        .task {
            await store.connect()
        }
        .task(id: store.selectedThreadID) {
            await store.loadMessages()
        }
    }
}

#Preview {
    ContentView()
}
