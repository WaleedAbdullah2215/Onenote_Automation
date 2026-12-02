import AppKit
import SwiftUI

@main
struct RenderBrand {
    @MainActor
    static func main() throws {
        let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let iconURL = URL(fileURLWithPath: CommandLine.arguments[2])
        let representations = [("ic11", 32), ("ic12", 64), ("ic07", 128),
                               ("ic08", 256), ("ic09", 512), ("ic10", 1024)]
        var elements = Data()
        for (type, size) in representations {
            let pixels = CGFloat(size)
            let image = try png(NotebookMark().frame(width: pixels, height: pixels))
            elements.append(contentsOf: type.utf8)
            appendLength(image.count + 8, to: &elements)
            elements.append(image)
        }
        var icon = Data("icns".utf8)
        appendLength(elements.count + 8, to: &icon)
        icon.append(elements)
        try icon.write(to: iconURL)

        let lockup = HStack(spacing: 16) {
            NotebookMark().frame(width: 112, height: 112)
            BrandWordmark(size: 56).foregroundStyle(Brand.grape)
        }
        .padding(.vertical, 30)
        .padding(.horizontal, 38)
        .background(Brand.cream, in: RoundedRectangle(cornerRadius: 34))
        try png(lockup, scale: 2).write(to: output.appendingPathComponent("Waleed Lesson Ink Logo.png"))
    }

    private static func appendLength(_ length: Int, to data: inout Data) {
        var value = UInt32(length).bigEndian
        withUnsafeBytes(of: &value) { data.append(contentsOf: $0) }
    }

    @MainActor
    private static func png<V: View>(_ view: V, scale: CGFloat = 1) throws -> Data {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        guard let image = renderer.cgImage,
              let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        return data
    }
}
