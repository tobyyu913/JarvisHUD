import Foundation
precondition(CodexBridge.question("open Codex") == nil)
precondition(CodexBridge.question("/codexify") == nil)
precondition(CodexBridge.question("Ask Codex, hi") == "hi")
precondition(CodexBridge.question("/codex hi") == "hi")
precondition(CodexBridge.question("问Codex：你好") == "你好")
CodexBridge.run("Reply with exactly HUD_OK") { result in
    print(result)
    exit(result == "HUD_OK" ? 0 : 1)
}
dispatchMain()
