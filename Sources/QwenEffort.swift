import Foundation

enum QwenEffort: String {
    case high, xhigh
    var tokenBudget: Int { self == .high ? 4096 : 16384 }

    // Classify the original request without including memory or tool output.
    static func choose(_ prompt: String, model: String, local: Bool) -> Self? {
        let name = model.lowercased().split(separator: "/").last ?? ""
        guard local, name == "qwen4" || name.hasPrefix("qwen4:") || name.hasPrefix("qwen4-") else { return nil }
        let text = prompt.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let signals = [
            #"\b(debug|diagnose|troubleshoot|refactor|implement|optimi[sz]e|audit|prove|derive|analy[sz]e|investigate|design|benchmark|compare|evaluate|solve)\b"#,
            #"\b(root cause|step.by.step|trade.offs?|in depth|in detail|pros and cons|think harder|stack trace|race condition|crash(es|ing)?|keeps failing)\b"#,
            #"\b(write|build|create|review|fix|plan|develop|explain|make)\b.*\b(code|app|script|function|program|algorithm|bug|error|project|website|strategy|architecture|migration|it)\b"#,
            #"\b(why|how)\b.*\b(fail\w*|slow|broken|isn't|won't|doesn't|not working)\b"#,
            #"分析|调试|排查|诊断|推导|证明|优化|设计|实现|比较|对比|详细|修复|解方程|逐步|深入|编写|为什么.*(失败|不行|出错)"#
        ]
        if text.count >= 450 || text.split(separator: "\n").count >= 5 ||
            signals.contains(where: { text.range(of: $0, options: .regularExpression) != nil }) {
            return .xhigh
        }
        let steps = text.replacingOccurrences(of: #"\b(?:then|and|after that)\b|然后|再|接着"#, with: "\n", options: .regularExpression)
        return steps.split(separator: "\n").count >= 3 ? .xhigh : .high
    }
}
