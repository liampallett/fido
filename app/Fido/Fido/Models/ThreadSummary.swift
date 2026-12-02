//
//  ThreadSummary.swift
//  Fido
//
//  Created by Liam Pallett on 2026-11-23.
//

import Foundation

/// A thread as listed by `GET /threads`: no messages, just what the sidebar needs.
/// (Not `Thread`, which would clash with Foundation's OS thread class.)
struct ThreadSummary: Decodable, Identifiable {
    let id: String
    var title: String
    let createdAt: String
    let updatedAt: String
    
    var displayTitle: String { title.isEmpty ? "New thread" : title }
}
