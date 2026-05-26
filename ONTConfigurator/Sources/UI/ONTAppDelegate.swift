import Cocoa

// MARK: - Application Delegate

final class ONTAppDelegate: NSObject, NSApplicationDelegate {
    private var windowController: ONTWindowController!

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        MenuBuilder.buildMainMenu()

        windowController = ONTWindowController()
        windowController.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
