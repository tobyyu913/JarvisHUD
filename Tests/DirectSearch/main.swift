import AppKit
let front = NSWorkspace.shared.frontmostApplication?.processIdentifier
var disturbed = false
func lookup(_ q: String) -> String {
    let signal = DispatchSemaphore(value:0)
    var result = ""
    DirectSearch.run(q) { result = $0; signal.signal() }
    let end = Date().addingTimeInterval(25)
    while signal.wait(timeout:.now() + 0.05) != .success && Date() < end {
        let windows = CGWindowListCopyWindowInfo(.optionOnScreenOnly,kCGNullWindowID) as? [[String:Any]] ?? []
        if windows.contains(where:{ ($0["kCGWindowOwnerName"] as? String ?? "").lowercased().contains("headless") }) ||
            NSWorkspace.shared.frontmostApplication?.processIdentifier != front { disturbed = true }
    }
    return result
}
let search = lookup("swift programming")
let page = lookup("https://www.swift.org/")
let blocked = lookup("https://127.0.0.1/")
print(search.prefix(180),page.prefix(175),"Focus change or visible shell:",disturbed)
exit(search.contains("Swift") && page.contains("Swift") && blocked.contains("Could not read") && !disturbed ? 0 : 1)
