import Cocoa

// MARK: - Window Controller

final class ONTWindowController: NSWindowController {

    // MARK: - UI Components

    private let modeControl = NSSegmentedControl(
        labels: ConfigMode.allCases.map(\.displayName),
        trackingMode: .selectOne,
        target: nil,
        action: nil
    )
    private let macField = NSTextField(string: "")
    private let routePopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let ontField = NSTextField(string: "")
    private let outputScroll = NSScrollView()
    private let outputText = NSTextView()
    private let statusLabel = NSTextField(labelWithString: "")

    // MARK: - Data

    private let routes: [Route] = VlanDatabase.shared.sortedRoutes
    private let defaultRoute = "SL 12.1"

    // MARK: - Init

    init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 820, height: 620),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.center()
        window.title = "Konfigurator ONT"
        window.minSize = NSSize(width: 760, height: 560)
        window.isReleasedWhenClosed = false

        super.init(window: window)

        buildUI()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UI Construction

    private func buildUI() {
        guard let window = window else { return }

        let content = NSView(frame: window.contentView!.bounds)
        content.autoresizingMask = [.width, .height]
        content.wantsLayer = true
        content.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        window.contentView = content

        addHeader(to: content)
        addFormPanel(to: content)
        addOutputArea(to: content)
        addActionButtons(to: content)
    }

    private func addHeader(to content: NSView) {
        let title = NSTextField(labelWithString: "Konfigurator ONT")
        title.font = .boldSystemFont(ofSize: 28)
        title.frame = NSRect(x: 32, y: 552, width: 740, height: 36)
        title.autoresizingMask = [.minYMargin, .width]
        content.addSubview(title)

        let subtitle = NSTextField(labelWithString: "Wypełnij dane, wybierz tryb i wygeneruj gotową konfigurację.")
        subtitle.font = .systemFont(ofSize: 15)
        subtitle.textColor = .secondaryLabelColor
        subtitle.frame = NSRect(x: 32, y: 524, width: 740, height: 24)
        subtitle.autoresizingMask = [.minYMargin, .width]
        content.addSubview(subtitle)
    }

    private func addFormPanel(to content: NSView) {
        let panel = NSBox(frame: NSRect(x: 28, y: 394, width: 764, height: 112))
        panel.autoresizingMask = [.minYMargin, .width]
        panel.boxType = .custom
        panel.cornerRadius = 8
        panel.borderWidth = 1
        panel.borderColor = .separatorColor
        panel.fillColor = .controlBackgroundColor
        content.addSubview(panel)

        // Mode selector
        addFieldLabel("Tryb", x: 48, y: 466, to: content)
        modeControl.frame = NSRect(x: 48, y: 430, width: 180, height: 30)
        modeControl.selectedSegment = ConfigMode.tagged.rawValue
        modeControl.autoresizingMask = [.minYMargin]
        content.addSubview(modeControl)

        // MAC address
        addFieldLabel("Adres MAC", x: 258, y: 466, to: content)
        macField.placeholderString = "EC:CD:6D:82:4F:CC"
        macField.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        macField.frame = NSRect(x: 258, y: 430, width: 190, height: 30)
        macField.autoresizingMask = [.minYMargin]
        macField.toolTip = "Obsługiwane formaty: AA:BB:CC:DD:EE:FF, AA-BB-CC-DD-EE-FF, AABBCCDDEEFF"
        content.addSubview(macField)

        // Route selector
        addFieldLabel("Trasa", x: 478, y: 466, to: content)
        routePopup.addItems(withTitles: routes.map(\.key))
        routePopup.selectItem(withTitle: defaultRoute)
        routePopup.frame = NSRect(x: 478, y: 430, width: 130, height: 30)
        routePopup.autoresizingMask = [.minYMargin]
        content.addSubview(routePopup)

        // ONT ID
        addFieldLabel("ONT ID", x: 638, y: 466, to: content)
        ontField.placeholderString = "24"
        ontField.font = .systemFont(ofSize: 14)
        ontField.frame = NSRect(x: 638, y: 430, width: 110, height: 30)
        ontField.autoresizingMask = [.minYMargin]
        ontField.toolTip = "Numer identyfikujący urządzenie ONT (liczba całkowita)"
        content.addSubview(ontField)
    }

    private func addOutputArea(to content: NSView) {
        let label = NSTextField(labelWithString: "Wygenerowana konfiguracja")
        label.font = .boldSystemFont(ofSize: 14)
        label.frame = NSRect(x: 32, y: 362, width: 300, height: 24)
        label.autoresizingMask = [.minYMargin]
        content.addSubview(label)

        outputScroll.frame = NSRect(x: 28, y: 92, width: 764, height: 264)
        outputScroll.autoresizingMask = [.width, .height]
        outputScroll.hasVerticalScroller = true
        outputScroll.hasHorizontalScroller = true
        outputScroll.borderType = .bezelBorder

        outputText.minSize = NSSize(width: 0, height: 0)
        outputText.maxSize = NSSize(width: .greatestFiniteMagnitude, height: .greatestFiniteMagnitude)
        outputText.isVerticallyResizable = true
        outputText.isHorizontallyResizable = true
        outputText.autoresizingMask = [.width]
        outputText.textContainer?.containerSize = NSSize(width: .greatestFiniteMagnitude, height: .greatestFiniteMagnitude)
        outputText.textContainer?.widthTracksTextView = false
        outputText.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        outputText.isEditable = false
        outputText.string = ""

        outputScroll.documentView = outputText
        content.addSubview(outputScroll)
    }

    private func addActionButtons(to content: NSView) {
        let generateButton = NSButton(title: "Generuj konfigurację", target: self, action: #selector(generateConfig(_:)))
        generateButton.bezelStyle = .rounded
        generateButton.keyEquivalent = "\r"
        generateButton.frame = NSRect(x: 32, y: 42, width: 180, height: 36)
        generateButton.autoresizingMask = [.maxYMargin]
        content.addSubview(generateButton)

        let copyButton = NSButton(title: "Kopiuj", target: self, action: #selector(copyConfig(_:)))
        copyButton.bezelStyle = .rounded
        copyButton.frame = NSRect(x: 222, y: 42, width: 92, height: 36)
        copyButton.autoresizingMask = [.maxYMargin]
        content.addSubview(copyButton)

        let clearButton = NSButton(title: "Wyczyść", target: self, action: #selector(clearForm(_:)))
        clearButton.bezelStyle = .rounded
        clearButton.frame = NSRect(x: 324, y: 42, width: 100, height: 36)
        clearButton.autoresizingMask = [.maxYMargin]
        content.addSubview(clearButton)

        let closeButton = NSButton(title: "Zamknij", target: self, action: #selector(closeApp(_:)))
        closeButton.bezelStyle = .rounded
        closeButton.frame = NSRect(x: 688, y: 42, width: 100, height: 36)
        closeButton.autoresizingMask = [.minXMargin, .maxYMargin]
        content.addSubview(closeButton)

        statusLabel.font = .systemFont(ofSize: 13)
        statusLabel.textColor = .secondaryLabelColor
        statusLabel.frame = NSRect(x: 438, y: 49, width: 230, height: 20)
        statusLabel.autoresizingMask = [.minXMargin, .maxYMargin]
        content.addSubview(statusLabel)
    }

    // MARK: - Helpers

    private func addFieldLabel(_ text: String, x: CGFloat, y: CGFloat, to content: NSView) {
        let label = NSTextField(labelWithString: text)
        label.font = .boldSystemFont(ofSize: 14)
        label.frame = NSRect(x: x, y: y, width: 150, height: 22)
        label.autoresizingMask = [.minYMargin]
        content.addSubview(label)
    }

    private var selectedMode: ConfigMode {
        ConfigMode(rawValue: modeControl.selectedSegment) ?? .tagged
    }

    private var selectedRoute: Route? {
        guard let title = routePopup.titleOfSelectedItem else { return nil }
        return routes.first { $0.key == title }
    }

    // MARK: - Actions

    @objc private func generateConfig(_ sender: Any?) {
        guard let route = selectedRoute else {
            showError("Wybierz trasę z listy.")
            return
        }

        do {
            let input = try ConfigGenerator.validate(
                mac: macField.stringValue,
                ontId: ontField.stringValue,
                route: route,
                mode: selectedMode
            )
            let config = ConfigGenerator.generate(from: input)
            outputText.string = config
            statusLabel.stringValue = selectedMode.statusMessage
        } catch {
            showError(error.localizedDescription)
        }
    }

    @objc private func copyConfig(_ sender: Any?) {
        let text = outputText.string
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            statusLabel.stringValue = "Najpierw wygeneruj konfigurację."
            return
        }

        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        statusLabel.stringValue = "Skopiowano do schowka ✓"
    }

    @objc private func clearForm(_ sender: Any?) {
        macField.stringValue = ""
        ontField.stringValue = ""
        outputText.string = ""
        statusLabel.stringValue = ""
        modeControl.selectedSegment = ConfigMode.tagged.rawValue
        routePopup.selectItem(withTitle: defaultRoute)
    }

    @objc private func closeApp(_ sender: Any?) {
        NSApp.terminate(nil)
    }

    private func showError(_ message: String) {
        let alert = NSAlert()
        alert.messageText = "Błąd walidacji"
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}
