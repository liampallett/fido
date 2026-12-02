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
    
    @State private var threadToRename: ThreadSummary?
    @State private var renaming = false
    @State private var newTitle = ""

    @State private var threadToDelete: ThreadSummary?
    @State private var confirmingDelete = false

    var body: some View {
        List(store.threads, selection: $store.selectedThreadID) { thread in
            Text(thread.displayTitle)
                .contextMenu {
                    Button("Rename", systemImage: "pencil") {
                        threadToRename = thread
                        renaming = true
                        newTitle = thread.title
                    }
                    Button("Delete", systemImage: "trash", role: .destructive) {
                        threadToDelete = thread
                        confirmingDelete = true
                    }
                }
        }
        .alert("Rename thread", isPresented: $renaming, presenting: threadToRename) { thread in
            TextField("Title", text: $newTitle)
            Button("Rename") { Task { await store.renameThread(thread.id, title: newTitle) } }
            Button("Cancel", role: .cancel) { }
        }
        .confirmationDialog(
            "Delete \(threadToDelete?.displayTitle ?? "this thread")?",
            isPresented: $confirmingDelete,
            presenting: threadToDelete
        ) { thread in
            Button("Delete", role: .destructive) {
                Task { await store.deleteThread(thread.id) }
            }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("This can't be undone.")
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
