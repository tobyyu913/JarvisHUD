import Foundation

enum LocalModels {
    static let ollama = "Ollama (local)"
    static let studio = "LM Studio (local)"
    static func endpoint(provider: String, base: String) -> URL? {
        guard [ollama,studio].contains(provider),
              var parts = URLComponents(string:base.trimmingCharacters(in:.whitespacesAndNewlines)),
              ["http","https"].contains(parts.scheme?.lowercased()), parts.host != nil else { return nil }
        var path = parts.path
        while path.hasSuffix("/") { path.removeLast() }
        if provider == ollama {
            if path.hasSuffix("/v1") { path.removeLast(3) }
            parts.path = path + "/api/tags"
        } else {
            parts.path = path + "/models"
        }
        parts.query = nil; parts.fragment = nil
        return parts.url
    }
    static func names(_ data: Data, provider: String) -> [String]? {
        let dict = try? JSONSerialization.jsonObject(with:data) as? [String:Any]
        guard let rows = dict?[provider == ollama ? "models" : "data"] as? [[String:Any]] else { return nil }
        var seen = Set<String>()
        return rows.compactMap { row -> String? in
            let value = provider == ollama ? (row["name"] ?? row["model"]) : row["id"]
            guard let id = value as? String, !id.isEmpty, seen.insert(id).inserted else { return nil }
            return id
        }.sorted()
    }
}

extension LocalModels {
    static func reasoningRequest(provider:String, base:String, model:String) -> URLRequest? {
        guard !model.isEmpty, var url = endpoint(provider:provider,base:base) else { return nil }
        url.deleteLastPathComponent()
        if provider == studio { url.deleteLastPathComponent() }
        url.appendPathComponent(provider == ollama ? "show" : "api/v1/models")
        var req = URLRequest(url:url,cachePolicy:.reloadIgnoringLocalCacheData,timeoutInterval:5)
        if provider == ollama {
            req.httpMethod = "POST"
            req.setValue("application/json",forHTTPHeaderField:"Content-Type")
            req.httpBody = try? JSONSerialization.data(withJSONObject:["model":model])
        }
        return req
    }
    static func levels(_ data:Data, provider:String, model:String) -> [String] {
        guard let obj = try? JSONSerialization.jsonObject(with:data) as? [String:Any] else { return [] }
        var values = [Any]()
        if provider == ollama {
            let thinking = obj["thinking"] as? [String:Any]
            values = thinking?["values"] as? [Any] ?? []
        } else {
            let rows = obj["models"] as? [[String:Any]]
            let row = rows?.first { item in
                (item["key"] as? String) == model || (item["loaded_instances"] as? [[String:Any]])?.contains { ($0["id"] as? String) == model } == true
            }
            let caps = row?["capabilities"] as? [String:Any]
            let reasoning = caps?["reasoning"] as? [String:Any]
            values = reasoning?["allowed_options"] as? [Any] ?? []
        }
        var seen = Set<String>()
        return values.compactMap { value in
            var level = String(describing:value).lowercased()
            if let b = value as? Bool { level = b ? "on" : "off" }
            if level == "none" { level = "off" }
            guard level != "auto", !level.isEmpty, seen.insert(level).inserted else { return nil }
            return level
        }
    }
    static func preference(_ provider:String,_ base:String,_ model:String) -> String {
        "reasoning." + Data([provider,base,model].joined(separator:"\n").utf8).base64EncodedString()
    }
}
