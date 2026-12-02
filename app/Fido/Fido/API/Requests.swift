//
//  Requests.swift
//  Fido
//
//  Created by Liam Pallett on 2026-11-23.
//

import Foundation

/// Body of `POST /threads/{id}/messages`.
struct PromptRequest: Encodable {
    let model: String
    let prompt: String
}

/// Response from `POST /threads`.
struct NewThreadResponse: Decodable {
    let id: String
}
