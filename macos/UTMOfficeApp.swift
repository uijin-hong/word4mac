import Cocoa

class AppDelegate: NSObject, NSApplicationDelegate {
    private var handledFiles = false
    private var activeTasks = 0

    func application(_ application: NSApplication, open urls: [URL]) {
        handledFiles = true
        let paths = urls.filter { $0.isFileURL }.map { $0.path }
        guard !paths.isEmpty else {
            if activeTasks == 0 {
                NSApp.terminate(nil)
            }
            return
        }

        let helper = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".local/bin/utm-office-open").path
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
        task.arguments = [helper] + paths
        activeTasks += 1
        task.terminationHandler = { _ in
            DispatchQueue.main.async {
                self.activeTasks -= 1
                if self.activeTasks <= 0 {
                    NSApp.terminate(nil)
                }
            }
        }
        do {
            try task.run()
        } catch {
            activeTasks -= 1
            if activeTasks <= 0 {
                NSApp.terminate(nil)
            }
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
