//
//  SidebarView.swift
//  Fido
//
//  Created by Liam Pallett on 2026-12-02.
//

import SwiftUI

/// The thread list, plus the new-thread button in its toolbar.
struct SidebarView: View {
    // @Bindable lets this view use $store.something for controls that change
    // the store (here, the list's selection).
    @Bindable var store: FidoStore

    var body: some View {
        List(store.threads, selection: $store.selectedThreadID) { thread in
            Text(thread.title.isEmpty ? "New thread" : thread.title)
        }
        .toolbar {
            Button {
                Task { await store.newThread() }
            } label: {
                Label("New thread", systemImage: "square.and.pencil")
            }
            .keyboardShortcut("n", modifiers: .command)
        }
    }
}
