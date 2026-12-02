import AppKit
import ApplicationServices
import SwiftUI

@main
struct LessonInk: App {
    init() {
        if CommandLine.arguments.contains("--verify-renderer") {
            let sample = "Solve for θ\nsin θ = ½, 0° ≤ θ ≤ 360°\nx² − 5x + 6 = 0\n(x − 2)(x − 3) = 0\n∴ x = 2 or x = 3"
            guard let note = Handwriting.render(sample, color: .blue, size: 23),
                  let bitmap = NSBitmapImageRep(data: note.png), bitmap.hasAlpha,
                  bitmap.colorAt(x: 0, y: 0)?.alphaComponent == 0,
                  stride(from: 0, to: bitmap.pixelsHigh, by: 2).contains(where: { y in
                      stride(from: 0, to: bitmap.pixelsWide, by: 2).contains { x in
                          (bitmap.colorAt(x: x, y: y)?.alphaComponent ?? 0) > 0.7
                      }
                  }),
                  let tiff = NSBitmapImageRep(data: note.tiff),
                  tiff.pixelsWide == bitmap.pixelsWide, tiff.pixelsHigh == bitmap.pixelsHigh,
                  Handwriting.render("  \n", color: .black, size: 23) == nil,
                  Handwriting.render(String(repeating: "x", count: 4001), color: .black, size: 23) == nil else {
                exit(1)
            }
            if let path = CommandLine.arguments.last, path != "--verify-renderer" {
                do { try note.png.write(to: URL(fileURLWithPath: path)) }
                catch { fputs("\(error)\n", stderr); exit(1) }
            }
            print("Verified visible ink on a transparent PNG, TIFF dimensions, and note size limits.")
            exit(0)
        }
    }

    var body: some Scene {
        WindowGroup("Lesson Ink") {
            LessonEditor()
                .frame(minWidth: 760, minHeight: 480)
        }
        .defaultSize(width: 940, height: 600)
    }
}

private enum Pen: String, CaseIterable, Identifiable {
    case black = "Black", blue = "Blue", red = "Red", green = "Green"

    var id: Self { self }
    var color: NSColor {
        switch self {
        case .black: NSColor(srgbRed: 0.10, green: 0.12, blue: 0.16, alpha: 1)
        case .blue: NSColor(srgbRed: 0.11, green: 0.27, blue: 0.68, alpha: 1)
        case .red: NSColor(srgbRed: 0.72, green: 0.15, blue: 0.23, alpha: 1)
        case .green: NSColor(srgbRed: 0.06, green: 0.40, blue: 0.25, alpha: 1)
        }
    }
}

private struct LessonEditor: View {
    @State private var draft = ""
    @State private var pen: Pen = .blue
    @State private var size = 22.0
    @State private var note: Handwriting.Note?
    @State private var status = "Click the insertion point on your OneNote page before sending."
    @State private var sending = false
    @FocusState private var editorFocused: Bool

    private let symbols = ["²", "³", "√", "θ", "π", "°", "−", "×", "÷", "≤", "≥", "±", "→"]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Image(systemName: "pencil.tip.crop.circle.fill")
                    .font(.system(size: 30)).foregroundStyle(.indigo)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Lesson Ink").font(.title2.bold())
                    Text("Handwritten notes for OneNote").font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                Button {} label: { Label("Speech", systemImage: "mic") }
                    .disabled(true)
                    .help("Speech input is reserved for a future update.")
            }
            HStack(alignment: .top, spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Lesson text").font(.headline)
                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $draft)
                            .font(.system(size: 16, design: .monospaced))
                            .scrollContentBackground(.hidden)
                            .padding(9)
                            .focused($editorFocused)
                            .accessibilityLabel("Lesson text")
                        if draft.isEmpty {
                            Text("Type your explanation or working…")
                                .foregroundStyle(.secondary).padding(.leading, 15).padding(.top, 16)
                                .allowsHitTesting(false)
                        }
                    }
                    .background(.background, in: RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(.quaternary))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(symbols, id: \.self) { symbol in
                                Button(symbol) { insertSymbol(symbol) }
                                    .font(.system(size: 14))
                                    .help("Insert \(symbol)")
                            }
                        }
                        .padding(1)
                    }
                }
                .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        Text("Ink preview").font(.headline)
                        Spacer(minLength: 2)
                        Picker("Ink color", selection: $pen) {
                            ForEach(Pen.allCases) { ink in Text(ink.rawValue).tag(ink) }
                        }
                        .labelsHidden()
                        .fixedSize()
                        Slider(value: $size, in: 16...34, step: 1)
                            .frame(width: 66)
                            .accessibilityLabel("Handwriting size")
                            .help("Handwriting size")
                    }
                    GeometryReader { geometry in
                        ScrollView {
                            if let note {
                                Image(nsImage: note.image)
                                    .resizable().scaledToFit()
                                    .frame(width: min(note.image.size.width, max(1, geometry.size.width - 26)))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                                    .accessibilityLabel("Handwritten lesson preview")
                            } else {
                                Text(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                     ? "Your handwriting appears here." : "This block is too large. Send it in smaller sections.")
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                            }
                        }
                        .background(Color(nsColor: NSColor(srgbRed: 0.99, green: 0.98, blue: 0.95, alpha: 1)))
                        .environment(\.colorScheme, .light)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(.quaternary))
                    }
                    Text("Pastes as a transparent image.").font(.caption).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
            Divider()
            HStack(spacing: 12) {
                Text(status).font(.caption).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.updatesFrequently)
                Button("Save PNG", action: export)
                    .disabled(note == nil || sending)
                Button("Copy Ink") {
                    if copyInk() { status = "Ink copied. Click the OneNote page and press ⌘V." }
                }
                .disabled(note == nil || sending)
                Button("Send to OneNote", action: send)
                    .buttonStyle(.borderedProminent)
                    .tint(.indigo)
                    .keyboardShortcut(.return, modifiers: .command)
                    .disabled(note == nil || sending)
            }
            .controlSize(.large)
        }
        .padding(24)
        .onAppear { editorFocused = true }
        .onChange(of: draft) { refresh() }
        .onChange(of: pen) { refresh() }
        .onChange(of: size) { refresh() }
    }

    private func refresh() {
        note = Handwriting.render(draft, color: pen.color, size: size)
    }

    private func insertSymbol(_ symbol: String) {
        if let textView = NSApp.keyWindow?.firstResponder as? NSTextView, textView.isEditable {
            textView.insertText(symbol, replacementRange: textView.selectedRange())
        } else {
            draft += symbol
            editorFocused = true
        }
    }

    @discardableResult
    private func copyInk() -> Bool {
        guard let note else { return false }
        let item = NSPasteboardItem()
        item.setData(note.png, forType: .png)
        item.setData(note.tiff, forType: .tiff)
        let clipboard = NSPasteboard.general
        clipboard.clearContents()
        guard clipboard.writeObjects([item]) else {
            status = "Couldn’t copy the image. Try Save PNG."
            return false
        }
        return true
    }

    private func export() {
        guard let note else { return }
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Lesson Ink.png"
        panel.allowedContentTypes = [.png]
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do {
                try note.png.write(to: url, options: .atomic)
                status = "Saved \(url.lastPathComponent)."
            } catch {
                status = "Couldn’t save the image. Choose a different location."
            }
        }
    }

    private func send() {
        guard copyInk() else { return }
        let identifier = "com.microsoft.onenote.mac"
        guard let oneNote = NSRunningApplication.runningApplications(withBundleIdentifier: identifier).first else {
            status = "Ink copied. Open OneNote, click your page, and press ⌘V."
            return
        }
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        guard AXIsProcessTrustedWithOptions(options) else {
            status = "Ink copied. Press ⌘V in OneNote, or allow Lesson Ink in Accessibility for one-click sending."
            return
        }

        let changeCount = NSPasteboard.general.changeCount
        let processID = oneNote.processIdentifier
        sending = true
        status = "Switching to OneNote…"
        NSApp.yieldActivation(to: oneNote)
        oneNote.activate(from: .current, options: [])
        Task { @MainActor in
            defer { sending = false }
            for _ in 0..<20 {
                if NSWorkspace.shared.frontmostApplication?.processIdentifier == processID { break }
                try? await Task.sleep(for: .milliseconds(75))
            }
            guard NSWorkspace.shared.frontmostApplication?.processIdentifier == processID,
                  NSPasteboard.general.changeCount == changeCount,
                  let down = CGEvent(keyboardEventSource: nil, virtualKey: 9, keyDown: true),
                  let up = CGEvent(keyboardEventSource: nil, virtualKey: 9, keyDown: false) else {
                status = "One-click paste stopped. Use Copy Ink and press ⌘V on the page."
                return
            }
            down.flags = .maskCommand
            up.flags = .maskCommand
            down.postToPid(processID)
            up.postToPid(processID)
            status = "Paste sent to OneNote. Check the insertion point on your page."
        }
    }
}
