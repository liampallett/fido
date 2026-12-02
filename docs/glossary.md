# Glossary

One name per concept, used the same way in the backend, the app and the docs.
If a name here and a name in the code disagree, the code is wrong.

## Concepts

| Term | Meaning |
|---|---|
| **thread** | One conversation. Has an id, a title and timestamps, and holds messages. |
| **message** | One saved entry in a thread, in Ollama's format: a `user`, `assistant` or `tool` message. The raw record the backend stores and sends. |
| **prompt** | What the user sends. Saved as a `user` message. |
| **draft** | The prompt while it's still being typed in the composer, before it's sent. |
| **reply** | What the assistant says back to the user: the text of its final answer. |
| **turn** | One prompt plus everything that happens until the reply: thinking, tool calls and tool results. A turn is usually several messages. |
| **step** | One item inside a turn's activity: a block of thinking, or one tool call with its result. |
| **activity** | All of a turn's steps, in order. Shown in the app as the collapsible Activity block. |
| **model call** | One request to Ollama. A turn makes one model call, plus one more after each round of tool calls. |
| **tool call** | The model asking for a tool to be run, with arguments. |
| **tool result** | What a tool returned. Saved as a `tool` message. |
| **event** | One line of the NDJSON stream the backend sends while a turn runs (`thinking`, `content`, `tool_call`, `tool_result`, `title`, `error`, `done`). |
| **model** | An Ollama model, by its full name (e.g. `inkling-2-mini:26b-a5b-nvfp4`). |

## Rules

1. **"Chat" is not a noun here.** Say thread, prompt, reply or turn instead.
   The one exception is Ollama's own `/api/chat` endpoint, and code named
   after it (`stream_chat`).
2. **Anything that crosses the wire has the same name in Python and Swift.**
   If the backend has `PromptRequest`, so does the app.
3. **Prompt and reply are never swapped.** Prompt is always the user's side,
   reply always the assistant's.

## Code names

| Concept | Backend (Python) | App (Swift) |
|---|---|---|
| Thread (as listed) | `threads` table, `list_threads()` | `ThreadSummary` (not `Thread`, which is Foundation's OS thread class) |
| Message | `messages` table, `get_messages()` | `Message` |
| Sending a prompt | `POST /threads/{thread_id}/messages`, body `PromptRequest` | `PromptRequest` |
| New thread response | `POST /threads` → `{"id": ...}` | `NewThreadResponse` |
| Stream event | `{"type": ..., "data": ...}` | `StreamEvent` |
| Turn | `_stream_turn()` | `Turn`, `groupIntoTurns()` |
| Step | — | `Step` |
| Model call limit | `MAX_MODEL_CALLS` | — |
| Composer text | — | `draft` |

## App layout

```
app/Fido/Fido/
├── FidoApp.swift
├── API/        talking to the backend: wire shapes and the calls
├── Models/     the app's own concepts and state (FidoStore, ThreadSummary, Turn)
└── Views/      what you see (ContentView, SidebarView, ThreadView, ComposerView)
```

`API/` is what the backend says, `Models/` is how the app thinks about it,
`Views/` is what's drawn. Raw `Message`s come in through `API/`;
`groupIntoTurns` in `Models/` turns them into `Turn`s for the views.

A small type that belongs to one main type lives in that type's file rather
than getting its own (e.g. `ConnectionState` lives in `FidoStore.swift`).

`FidoStore` (in `Models/`) owns all the app's state and the functions that
change it. `BackendClient` (in `API/`) does every HTTP call and holds no
state. Views only draw and call the store.
