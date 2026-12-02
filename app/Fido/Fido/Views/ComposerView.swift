//
//  ComposerView.swift
//  Fido
//
//  Created by Liam Pallett on 2026-12-02.
//

import SwiftUI

/// The draft box, Send button and model picker under the thread.
struct ComposerView: View {
    @Bindable var store: FidoStore
    @FocusState private var draftFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TextField("Message Fido", text: $store.draft)
                    .focused($draftFocused)
                    .onSubmit { Task { await store.send() } }
                Button("Send") { Task { await store.send() } }
                    .disabled(store.draft.isEmpty)
            }
            HStack {
                Spacer()
                Menu {
                    Picker("Model", selection: $store.selectedModel) {
                        ForEach(store.models, id: \.self) { model in
                            Text(model).tag(model)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()  // otherwise "Model" appears as a heading inside the menu
                } label: {
                    Text(store.selectedModel)
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
            }
        }
        .onAppear { draftFocused = true }
        .onChange(of: store.selectedThreadID) {
            Task { draftFocused = true }
        }
    }
}
