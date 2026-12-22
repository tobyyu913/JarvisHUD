// swiftc Sources/QwenEffort.swift Tests/QwenEffort/main.swift -o build/test-routing
let examples: [(String, QwenEffort)] = [
    ("Open Safari", .high), ("What's my CPU temperature?", .high), ("打开微信", .high),
    ("Debug this crash", .xhigh), ("Compare these implementations", .xhigh),
    ("Write a Swift function", .xhigh), ("帮我分析这个问题", .xhigh),
    ("Read the logs then find the problem and suggest a solution", .xhigh),
    (String(repeating: "x", count: 500), .xhigh)
]
for (prompt, expected) in examples {
    precondition(QwenEffort.choose(prompt, model: "qwen4:latest", local: true) == expected, prompt)
}
precondition(QwenEffort.choose("Debug", model: "qwen4", local: false) == nil)
precondition(QwenEffort.choose("Debug", model: "qwen3.6", local: true) == nil)
print("11 checks passed")
