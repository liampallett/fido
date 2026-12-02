//
//  ChatRequestBody.swift
//  Fido
//
//  Created by Liam Pallett on 2026-11-23.
//

import Foundation

struct PromptRequest: Encodable {
    let model: String
    let prompt: String
}
