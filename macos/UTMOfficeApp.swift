import Cocoa

class AppDelegate: NSObject, NSApplicationDelegate {
    private var handledFiles = false

    func application(_ application: NSApplication, open urls: [URL]) {
        handledFiles = true
        let paths = urls.filter { $0.isFileURL }.map { $0.path }
        if !paths.isEmpty {
            let helper = FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent(".local/bin/utm-office-open").path
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
            task.arguments = [helper] + paths
            try? task.run()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            NSApp.terminate(nil)
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if !self.handledFiles {
                let task = Process()
                task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
                task.arguments = ["-a", "UTM"]
                try? task.run()
                NSApp.terminate(nil)
            }
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
