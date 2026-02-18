import SwiftUI

@main
struct PublicLinkApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Empty Settings scene — the real UI lives in the NSPopover managed by AppDelegate
        Settings { EmptyView() }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private let store = AppStore()

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "link.circle.fill", accessibilityDescription: "PublicLink")
            button.action = #selector(togglePopover)
            button.target = self
        }

        let hostingController = NSHostingController(
            rootView: MainMenuView()
                .environment(store)
        )
        // Let the hosting controller size itself to fit the SwiftUI content
        hostingController.sizingOptions = [.preferredContentSize]

        popover = NSPopover()
        popover.contentSize = NSSize(width: 320, height: 10)
        popover.behavior = .applicationDefined
        popover.contentViewController = hostingController
    }

    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            // Ensure the popover's window can receive drag & drop and keyboard events
            popover.contentViewController?.view.window?.makeKey()
        }
    }
}
