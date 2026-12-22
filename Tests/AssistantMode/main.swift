import Foundation
for q in ["Open Safari", "What is 2+2?", "Write a short email", "Debug my Swift app", "Scan my disk and analyze performance", "优化我的数据库", "Compare these prices"] {
    precondition(AssistantMode.auto.cloudQuestion(q) == nil, q)
    precondition(AssistantMode.codex.cloudQuestion(q) == q)
}
for q in ["Design a distributed system", "Debug a race condition", "Implement a thread-safe cache in Swift", "设计一个分布式系统", "Prove that there are infinitely many primes"] {
    precondition(AssistantMode.auto.cloudQuestion(q) == q, q)
    precondition(AssistantMode.provider.cloudQuestion(q) == nil)
}
precondition(AssistantMode.auto.cloudQuestion("/codex hi") == "hi")
precondition(AssistantMode.provider.cloudQuestion("/codex hi") == nil)
print("26 mode checks passed")
