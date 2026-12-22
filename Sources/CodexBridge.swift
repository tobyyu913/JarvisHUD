import Foundation

enum CodexBridge {
    static let cli = "/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex"
    static let environment = ["HOME": NSHomeDirectory(), "PATH": "/usr/bin:/bin:/usr/sbin:/sbin", "LANG": "en_US.UTF-8"]
    static var loginProcess: Process?
    static func signIn(_ done: @escaping (Bool) -> Void) {
        guard loginProcess == nil else { return }
        let p = Process()
        p.executableURL = URL(fileURLWithPath: cli)
        p.arguments = ["login", "-c", "forced_login_method=chatgpt"]
        p.environment = environment
        p.standardInput = FileHandle.nullDevice
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        p.terminationHandler = { proc in
            DispatchQueue.main.async {
                loginProcess = nil
                done(proc.terminationStatus == 0)
            }
        }
        do { try p.run(); loginProcess = p } catch { done(false) }
    }

    static func question(_ text: String) -> String? {
        guard let prefix = text.range(of: #"(?i)^(?:/codex|ask codex|问一下codex|问codex)(?=$|[\s,:，：])[:，,：\s]*"#, options: .regularExpression) else { return nil }
        return String(text[prefix.upperBound...])
    }

    static let hud = CodexSession()
    static var active: Process? { hud.active }
    static func cancel() { hud.cancel() }
    static func run(_ question: String, done: @escaping (String) -> Void) { hud.run(question, done: done) }
}

final class CodexSession {
    // All state transitions run on the main queue. No shell interpolation or API-key environment.
    var active: Process?
    func cancel() {
        let p = active
        active = nil
        if p?.isRunning == true { p?.terminate() }
    }

    func run(_ question: String, done: @escaping (String) -> Void) {
        let fm = FileManager.default

        let dir = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let input = dir.appendingPathComponent("input")
        let output = dir.appendingPathComponent("reply")
        func clean() { try? fm.removeItem(at: dir) }
        func process(_ args: [String]) -> Process {
            let p = Process()
            p.executableURL = URL(fileURLWithPath: CodexBridge.cli)
            p.arguments = args
            p.currentDirectoryURL = dir
            p.environment = CodexBridge.environment
            p.standardOutput = FileHandle.nullDevice
            p.standardError = FileHandle.nullDevice
            p.standardInput = FileHandle.nullDevice
            return p
        }
        func launch(_ p: Process, completion: @escaping (Bool) -> Void) throws {
            p.terminationHandler = { [self] proc in
                DispatchQueue.main.async { [self] in
                    guard active === proc else { clean(); return }
                    active = nil
                    completion(proc.terminationStatus == 0)
                }
            }
            try p.run()
            active = p
        }
        do {
            try fm.createDirectory(at: dir, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
            let login = process(["login", "status"])
            let pipe = Pipe()
            login.standardError = pipe
            login.standardOutput = pipe
            try launch(login) { ok in
                let status = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
                guard ok, status.trimmingCharacters(in: .whitespacesAndNewlines) == "Logged in using ChatGPT" else {
                    clean(); done("Sign in to Codex with ChatGPT. API key access is disabled here."); return
                }
                do {
                    try Data(question.utf8).write(to: input)
                    var args = ["exec", "--ignore-user-config", "--ephemeral", "--skip-git-repo-check",
                                "--sandbox", "read-only", "--no-subagents",
                                "-c", "forced_login_method=chatgpt", "-c", "web_search=disabled",
                                "-c", "approval_policy=never"]
                    var disabled = ["apps","memories","plugins"]
                    args += ["-c", "project_doc_max_bytes=0", "-c", "developer_instructions=\"Answer the supplied question directly. Do not use tools or access files.\""]
                    disabled += ["shell_tool","unified_exec"]
                    let p = process(args + disabled.flatMap { ["--disable", $0] } + ["-o", output.path, "-"])
                    p.standardInput = try FileHandle(forReadingFrom: input)
                    try launch(p) { success in
                        defer { clean() }
                        guard success, let reply = try? String(contentsOf: output, encoding: .utf8), !reply.isEmpty else {
                            done("Codex couldn't answer. Check your connection and ChatGPT usage limits. No API retry was made."); return
                        }
                        done(reply.trimmingCharacters(in: .whitespacesAndNewlines))
                    }
                } catch { clean(); done("Could not start Codex.") }
            }
        } catch { clean(); done("Could not check Codex. Verify the ChatGPT app is installed.") }
    }
}

enum AssistantMode: String, CaseIterable {
    case auto = "Auto"
    case codex = "Codex Only"
    case provider = "Provider Only"

    static var current: Self {
        get { Self(rawValue: UserDefaults.standard.string(forKey: "assistantMode") ?? "") ?? .auto }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: "assistantMode") }
    }

    func cloudQuestion(_ text: String) -> String? {
        let explicit = CodexBridge.question(text)
        if self == .provider { return nil }
        if let explicit { return explicit }
        if self == .codex { return text }
        let s = text.lowercased()
        func matches(_ pattern: String) -> Bool { s.range(of: pattern, options: .regularExpression) != nil }
        // Keep device actions and requests that need local context on the agent.
        if matches(#"\b(my|this mac|jarvis|clipboard|password|secret|api key|token|transcript|remember|recall|forget|telemetry|fans?|battery|cpu|ram|disk|downloads|screenshot)\b|/users/|~/|我的|本机|电脑|剪贴板|密码|记住|风扇|内存"#) ||
            matches(#"\b(open|launch|install|uninstall|delete|rename|move|restart|scan|run|send|search|browse|download|close|quit)\b|打开|关闭|安装|删除|搜索|运行|扫描"#) { return nil }
        if matches(#"\b(formally prove|prove that|derive the|distributed system[s]?|system design|concurrency bug|race condition|deadlock|production.ready|np.hard|rigorous proof|full.stack|complex algorithm)\b|严格证明|分布式系统|复杂算法|死锁|并发问题|完整架构"#) { return text }
        let signals = [
            #"\b(debug|refactor|optimize|implement|design|architect|derive|prove|troubleshoot|audit)\b|调试|重构|设计|优化|推导|证明|实现"#,
            #"\b(algorithm|architecture|compiler|concurrency|database|protocol|scalability|migration|performance|thread.safe|complexity)\b|算法|架构|编译器|并发|数据库|性能|复杂度"#,
            #"\b(compare|trade.offs?|constraints?|edge cases|test cases|step.by.step|in depth|analyze|evaluate)\b|权衡|详细分析|边界情况|对比|测试用例"#,
            #"\b(code|function|swift|python|kotlin|rust|javascript|typescript|sql)\b|代码|函数"#
        ]
        let score = signals.filter(matches).count + (s.count >= 600 ? 1 : 0)
        return score >= 2 ? text : nil
    }
}

extension AssistantMode {
    var hint: String {
        switch self {
        case .auto: return "Auto · Hard questions may go to Codex"
        case .codex: return "Codex Only · Ask ChatGPT…"
        case .provider: return "Provider Only · Codex off"
        }
    }
}
