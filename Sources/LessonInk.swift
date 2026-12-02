import AppKit
import ApplicationServices
import SwiftUI
import UniformTypeIdentifiers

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
                  let long = Handwriting.layout(String(repeating: "A complete line of worked examples.\n", count: 145), size: 23),
                  long.partCount > 1,
                  Handwriting.render(long, part: long.partCount - 1, color: .blue, size: 23) != nil,
                  LessonText.prepare(#"## Algebra"# + "\n" + #"**Solve** \(x^2 + \frac{1}{2}\)"#) == "Algebra\nSolve x² + (1)/(2)",
                  verifyPersonalHand() else {
                exit(1)
            }
            if let path = CommandLine.arguments.last, path != "--verify-renderer" {
                do { try note.png.write(to: URL(fileURLWithPath: path)) }
                catch { fputs("\(error)\n", stderr); exit(1) }
            }
            print("Verified transparent ink, TIFF dimensions, long lessons, math cleanup, and personal glyphs.")
            exit(0)
        }
    }

    private func verifyPersonalHand() -> Bool {
        let glyph = InkGlyph(width: 15, strokes: [[CGPoint(x: 0, y: 0), CGPoint(x: 15, y: 10)]])
        let original = PersonalHand(samples: ["x": [glyph]])
        guard let data = try? JSONEncoder().encode(original),
              let restored = try? JSONDecoder().decode(PersonalHand.self, from: data),
              let custom = Handwriting.layout("xxx", size: 22, hand: restored),
              let personal = Handwriting.render(custom, part: 0, color: .black, size: 22),
              let builtin = Handwriting.render("xxx", color: .black, size: 22) else { return false }
        return restored.count == 1 && personal.image.size.width > builtin.image.size.width
    }

    var body: some Scene {
        WindowGroup("Waleed Lesson Ink") {
            LessonEditor()
                .frame(minWidth: 790, minHeight: 520)
        }
        .defaultSize(width: 980, height: 630)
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
    @State private var lesson: Handwriting.Lesson?
    @State private var part = 0
    @State private var renderedDraft = ""
    @State private var importing = false
    @State private var choosingImage = false
    @State private var editingHand = false
    @AppStorage("personalHand.v1") private var handData = Data()
    @State private var hand = PersonalHand()
    @State private var status = "Click the insertion point on your OneNote page before sending."
    @State private var sending = false
    @FocusState private var editorFocused: Bool
    @Environment(\.colorScheme) private var colorScheme

    private let symbols = ["²", "³", "√", "θ", "π", "°", "−", "×", "÷", "≤", "≥", "±", "→"]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 12) {
                NotebookMark().frame(width: 64, height: 64)
                VStack(alignment: .leading, spacing: 3) {
                    BrandWordmark()
                        .foregroundStyle(colorScheme == .dark ? Brand.lilac : Brand.grape)
                    Text("Handwritten notes for OneNote")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button { editingHand = true } label: {
                    Label(hand.count == 0 ? "My Handwriting" : "My Handwriting (\(hand.count))", systemImage: "signature")
                }
                Button {} label: { Label("Speech", systemImage: "mic") }
                    .disabled(true)
                    .help("Speech input is reserved for a future update.")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background {
                RoundedRectangle(cornerRadius: 20)
                    .fill(LinearGradient(colors: [Brand.lilac.opacity(0.24), Brand.mint.opacity(0.19)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
            }
            HStack(alignment: .top, spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        panelTitle("Lesson text", icon: "text.alignleft", color: Brand.lilac)
                        Spacer()
                        Menu {
                            Button("Choose Image…") { choosingImage = true }
                            Button("Read Clipboard Image") { readClipboardImage() }
                        } label: {
                            Label(importing ? "Reading image…" : "Screenshot", systemImage: "text.viewfinder")
                        }
                        .fixedSize()
                        .disabled(importing)
                    }
                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $draft)
                            .font(.system(size: 16, design: .rounded))
                            .scrollContentBackground(.hidden)
                            .padding(9)
                            .focused($editorFocused)
                            .accessibilityLabel("Lesson text")
                        if draft.isEmpty {
                            Text("Paste a lesson or type your working…")
                                .foregroundStyle(.secondary).padding(.leading, 15).padding(.top, 16)
                                .allowsHitTesting(false)
                        }
                    }
                    .background(.background, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.quaternary))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(symbols, id: \.self) { symbol in
                                Button(symbol) { insertSymbol(symbol) }
                                    .buttonStyle(.plain)
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .frame(minWidth: 24, minHeight: 23)
                                    .background(Brand.lilac.opacity(0.21), in: RoundedRectangle(cornerRadius: 6))
                                    .help("Insert \(symbol)")
                            }
                        }
                        .padding(1)
                    }
                }
                .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        panelTitle("Ink preview", icon: "pencil.tip", color: Brand.mint)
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
                                let previewWidth = min(note.image.size.width, max(1, geometry.size.width - 26))
                                Image(nsImage: note.image)
                                    .resizable()
                                    .frame(width: previewWidth, height: note.image.size.height * previewWidth / note.image.size.width)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 13)
                                    .padding(.vertical, 12)
                                    .accessibilityLabel("Handwritten lesson preview")
                            } else {
                                VStack(spacing: 9) {
                                    Image(systemName: "pencil.and.outline")
                                        .font(.system(size: 24, weight: .medium))
                                        .foregroundStyle(Brand.violet)
                                        .frame(width: 54, height: 54)
                                        .background(Brand.lilac.opacity(0.28), in: Circle())
                                    Text(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                         ? "Your handwriting appears here." : "Preparing the handwriting…")
                                        .font(.system(.subheadline, design: .rounded))
                                        .foregroundStyle(Brand.grape)
                                }
                                .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                            }
                        }
                        .background { RuledPaper() }
                        .environment(\.colorScheme, .light)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.quaternary))
                    }
                    HStack {
                        Text("Transparent ink image").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        if let lesson, lesson.partCount > 1 {
                            Button { part -= 1 } label: { Image(systemName: "chevron.left") }
                                .accessibilityLabel("Previous lesson part").disabled(part == 0)
                            Text("Part \(part + 1) of \(lesson.partCount)").font(.caption).monospacedDigit()
                            Button { part += 1 } label: { Image(systemName: "chevron.right") }
                                .accessibilityLabel("Next lesson part").disabled(part + 1 == lesson.partCount)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(16)
            .background(.background, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Brand.lilac.opacity(0.32)))
            HStack(spacing: 12) {
                Text(status).font(.caption).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.updatesFrequently)
                Button("Save PNG", action: export)
                    .disabled(note == nil || sending || renderedDraft != draft)
                Button("Copy Ink") {
                    if copyInk() { status = "Ink copied. Click the OneNote page and press ⌘V." }
                }
                .disabled(note == nil || sending || renderedDraft != draft)
                Button(action: send) { Label("Send to OneNote", systemImage: "arrow.up.right") }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .keyboardShortcut(.return, modifiers: .command)
                    .disabled(note == nil || sending || renderedDraft != draft)
            }
            .controlSize(.large)
        }
        .padding(22)
        .background {
            LinearGradient(colors: [Brand.lilac.opacity(0.13), Brand.mint.opacity(0.09)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
        }
        .tint(colorScheme == .dark ? Color(red: 0.52, green: 0.34, blue: 0.78) : Brand.violet)
        .onAppear {
            hand = (try? JSONDecoder().decode(PersonalHand.self, from: handData)) ?? PersonalHand()
            editorFocused = true
        }
        .sheet(isPresented: $editingHand, onDismiss: {
            if let data = try? JSONEncoder().encode(hand) { handData = data }
            refresh()
        }) { PersonalHandEditor(hand: $hand) }
        .fileImporter(isPresented: $choosingImage, allowedContentTypes: [.image]) { result in
            do {
                let url = try result.get()
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                recognize(try Data(contentsOf: url))
            } catch {
                status = "Couldn’t read that screenshot."
            }
        }
        .task(id: draft) {
            do { try await Task.sleep(for: .milliseconds(180)) } catch { return }
            guard !Task.isCancelled else { return }
            refresh()
        }
        .onChange(of: pen) { renderPart() }
        .onChange(of: size) { refresh() }
        .onChange(of: part) { renderPart() }
    }

    private func panelTitle(_ title: String, icon: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Brand.grape)
                .frame(width: 27, height: 27)
                .background(color, in: RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)
            Text(title).font(.system(.headline, design: .rounded))
        }
    }

    private func refresh() {
        lesson = Handwriting.layout(LessonText.prepare(draft), size: size, hand: hand)
        part = 0
        renderPart()
        renderedDraft = draft
    }

    private func renderPart() {
        note = lesson.flatMap { Handwriting.render($0, part: part, color: pen.color, size: size) }
    }

    private func readClipboardImage() {
        let clipboard = NSPasteboard.general
        if let data = clipboard.data(forType: .png) ?? clipboard.data(forType: .tiff) {
            recognize(data)
        } else {
            status = "Copy a screenshot to the clipboard or choose an image file."
        }
    }

    private func recognize(_ data: Data) {
        guard !importing else { return }
        importing = true
        status = "Reading screenshot…"
        Task { @MainActor in
            defer { importing = false }
            do {
                let text = try await Task.detached(priority: .userInitiated) { try LessonText.recognize(data) }.value
                if draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    draft = text
                } else {
                    draft += "\n\n" + text
                }
                status = "Screenshot text added. Check the wording and math before sending."
                editorFocused = true
            } catch {
                status = error.localizedDescription
            }
        }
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
        panel.nameFieldStringValue = (lesson?.partCount ?? 0) > 1 ? "Lesson Ink - Part \(part + 1).png" : "Lesson Ink.png"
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
            status = (lesson?.partCount ?? 0) > 1
                ? "Paste sent. Check OneNote, then choose the next part and place its insertion point."
                : "Paste sent to OneNote. Check the insertion point on your page."
        }
    }
}
