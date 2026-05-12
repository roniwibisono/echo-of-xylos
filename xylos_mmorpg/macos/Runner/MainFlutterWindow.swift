import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {

    override func awakeFromNib() {
        let flutterViewController = FlutterViewController()
        let windowFrame = self.frame
        self.contentViewController = flutterViewController
        self.setFrame(windowFrame, display: true)

        // Set minimum window size for the game
        self.minSize = NSSize(width: 960, height: 540)

        // Default window size: 1280×720 (16:9 MMORPG desktop)
        let defaultSize = NSSize(width: 1280, height: 720)
        self.setContentSize(defaultSize)
        self.center()

        // Dark appearance matching the game theme
        self.appearance = NSAppearance(named: .darkAqua)
        self.backgroundColor = NSColor(calibratedRed: 0.055, green: 0.067, blue: 0.086, alpha: 1)

        // Title bar style: unified for immersive look
        self.titlebarAppearsTransparent = true
        self.titleVisibility = .hidden
        self.styleMask.insert(.fullSizeContentView)

        RegisterGeneratedPlugins(registry: flutterViewController)

        super.awakeFromNib()
    }
}
