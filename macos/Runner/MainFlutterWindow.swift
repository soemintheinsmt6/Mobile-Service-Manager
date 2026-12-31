import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  /// Same as kSidebarWidth. Above the sidebar, the title bar works as usual.
  private let sidebarWidth: CGFloat = 204

  /// A click on the app's toolbar whose button is still down.
  private var toolbarClick: NSEvent?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // The app draws up to the top edge, with the window buttons on its
    // sidebar. AppSidebar leaves room for them.
    self.styleMask.insert(.fullSizeContentView)
    self.titlebarAppearsTransparent = true
    self.titleVisibility = .hidden

    // Wide enough for the service list with the details beside it.
    self.setContentSize(NSSize(width: 1240, height: 780))
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }

  /// The invisible title bar covers the top of the app's toolbar and would
  /// swallow its clicks. Clicks there go to the app, and drags move the window.
  override func sendEvent(_ event: NSEvent) {
    switch event.type {
    case .leftMouseDown where isOnToolbar(event):
      toolbarClick = event
      makeKeyAndOrderFront(nil)
      contentViewController?.mouseDown(with: event)

    case .leftMouseDragged:
      guard let click = toolbarClick else { return super.sendEvent(event) }
      contentViewController?.mouseDragged(with: event)

      let start = click.locationInWindow
      let end = event.locationInWindow
      if hypot(end.x - start.x, end.y - start.y) > 4 {
        toolbarClick = nil
        contentViewController?.mouseUp(with: event)
        performDrag(with: click)
      }

    case .leftMouseUp where toolbarClick != nil:
      toolbarClick = nil
      contentViewController?.mouseUp(with: event)

    default:
      super.sendEvent(event)
    }
  }

  private func isOnToolbar(_ event: NSEvent) -> Bool {
    let location = event.locationInWindow
    return location.x > sidebarWidth && location.y > contentLayoutRect.maxY
      && location.y < frame.height - 3  // The top edge resizes the window.
  }
}
