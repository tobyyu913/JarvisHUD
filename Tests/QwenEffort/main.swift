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
let muse = ["low","medium","high","xhigh"]
for value in muse {
    precondition(QwenEffort.resolve("Hello",model:"muse",local:true,preference:value,levels:muse)?.wireValue == value)
}
precondition(QwenEffort.resolve("Hi",model:"muse",local:true,preference:"auto",levels:muse)?.rawValue == "low")
precondition(QwenEffort.resolve("Debug this crash",model:"muse",local:true,preference:"auto",levels:muse)?.rawValue == "medium")
precondition(QwenEffort.resolve("Debug this crash",model:"qwen4",local:true,preference:"off",levels:["off","low","high"])?.wireValue == "none")
