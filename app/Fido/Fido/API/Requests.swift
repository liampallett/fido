//
//  Requests.swift
//  Fido
//
//  Created by Liam Pallett on 2026-11-23.
//

import Foundation

/// Body of `POST /threads/{thread_id}/messages`.
struct PromptRequest: Encodable {
    let model: String
    let prompt: String
}

/// Response from `POST /threads`.
struct NewThreadResponse: Decodable {
    let id: String
}

/// Body of `PATCH /threads/{thread_id}`
struct ThreadPatch: Encodable {
    let title: String
}
