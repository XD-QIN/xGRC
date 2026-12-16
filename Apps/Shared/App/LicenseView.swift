import DesignKit
import SwiftUI

/// Settings › About › License: the full Apache License 2.0, then the NOTICE
/// file, in English. A lazy stack of paragraphs, so the watch only lays out
/// what is on screen.
struct LicenseView: View {
    /// The license, then the notices, as one list of paragraphs.
    private var paragraphs: [String] { AboutInfo.licenseParagraphs + AboutInfo.noticeParagraphs }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, paragraph in
                    Text(verbatim: paragraph)
                        .tallyText(.footnote)
                        .foregroundStyle(Tally.Palette.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if AboutInfo.licenseParagraphs.isEmpty {
                    Link(destination: AboutInfo.licenseURL) {
                        Text(verbatim: "apache.org/licenses/LICENSE-2.0")
                    }
                }
            }
            .padding()
        }
        #if os(iOS)
        .background(Tally.Palette.background)
        #endif
        .navigationTitle(Text(verbatim: AboutInfo.licenseName))
    }
}
