import SwiftUI
import UIKit

/// プリセット Blur カードを JPG として書き出すための開発用ビュー。
/// シミュレーター/実機で表示 → カードをタップ → 共有シートで AirDrop/Files に保存。
struct BlurPresetExporterView: View {
    @State private var exported: ExportedFile?

    private let renderPointSize = CGSize(width: 240, height: 340)
    private let renderScale: CGFloat = 3.0
    private let jpegQuality: CGFloat = 0.85

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 160), spacing: 16)],
                    spacing: 20
                ) {
                    ForEach(BlurGradientStyle.allCases) { style in
                        cell(for: style)
                    }
                    abstractCell
                }
                .padding()
            }
            .navigationTitle("Blur Export")
            .sheet(item: $exported) { file in
                ShareSheet(url: file.url)
            }
        }
    }

    // MARK: - Cells

    @ViewBuilder
    private func cell(for style: BlurGradientStyle) -> some View {
        Button {
            if let url = exportJPG(
                content: style.cardView(title: "", domain: "", size: .large),
                filename: "Blur\(style.exportFilename)"
            ) {
                exported = ExportedFile(url: url)
            }
        } label: {
            VStack(spacing: 8) {
                style.cardView(title: "", domain: "", size: .large)
                    .frame(width: 140, height: 198)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                Text(style.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("Tap to export")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var abstractCell: some View {
        Button {
            if let url = exportJPG(
                content: AbstractBlurCard(title: "", domain: "", size: .large),
                filename: "BlurAbstract"
            ) {
                exported = ExportedFile(url: url)
            }
        } label: {
            VStack(spacing: 8) {
                AbstractBlurCard(title: "", domain: "", size: .large)
                    .frame(width: 140, height: 198)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                Text("Abstract Blur")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("Tap to export")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Export

    @MainActor
    private func exportJPG<Content: View>(content: Content, filename: String) -> URL? {
        let sized = content.frame(width: renderPointSize.width, height: renderPointSize.height)
        let renderer = ImageRenderer(content: sized)
        renderer.scale = renderScale
        renderer.proposedSize = ProposedViewSize(renderPointSize)

        guard let uiImage = renderer.uiImage,
              let data = uiImage.jpegData(compressionQuality: jpegQuality) else {
            return nil
        }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(filename).jpg")
        try? data.write(to: url)
        return url
    }
}

// MARK: - Helpers

private struct ExportedFile: Identifiable {
    let id = UUID()
    let url: URL
}

private struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

private extension BlurGradientStyle {
    var exportFilename: String {
        switch self {
        case .sunsetEmber: "SunsetEmber"
        case .roseQuartz: "RoseQuartz"
        case .lavenderMist: "LavenderMist"
        case .oceanVivid: "OceanVivid"
        case .arcticIce: "ArcticIce"
        case .electricStorm: "ElectricStorm"
        }
    }
}

#Preview {
    BlurPresetExporterView()
}
