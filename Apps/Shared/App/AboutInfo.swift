import Foundation

/// What Settings › About shows, the same on the watch and the phone.
enum AboutInfo {
    /// "1.0.0 (1)": the marketing version and the build.
    static var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "0"
        guard let build = info?["CFBundleVersion"] as? String else { return short }
        return "\(short) (\(build))"
    }

    struct Link: Identifiable {
        let title: String
        let url: URL
        /// The site's name beside the title. The legal pages are links only.
        var showsHost = true
        var id: URL { url }
    }

    /// Computed, not stored, so the titles follow a language change in Settings.
    static var links: [Link] {
        [
            Link(title: String(localized: "Privacy Policy"), url: URL(string: "https://xdqin.com/xGRC/privacy-policy")!,
                 showsHost: false),
            Link(title: String(localized: "User Agreement"), url: URL(string: "https://xdqin.com/xGRC/user-agreement")!,
                 showsHost: false),
            Link(title: String(localized: "Developer"), url: URL(string: "https://xdqin.com")!),
        ]
    }

    /// The source code. About lists it last, after the License row, with the
    /// open-source note below it.
    static var sourceLink: Link {
        Link(title: String(localized: "GitHub"), url: URL(string: "https://github.com/XD-QIN/xGRC")!)
    }

    // MARK: - License

    /// Beside the License row.
    static let licenseName = "Apache 2.0"

    /// Below the GitHub link: what the license allows.
    static var openSourceNote: String {
        String(localized: "xGRC is open source under the Apache License 2.0. You may use, change and distribute it, also commercially, as long as you keep the license and notices with it and mark the files you change. xGRC comes with no warranty.")
    }

    /// Where the license is published, in case the bundled copy is missing.
    static let licenseURL = URL(string: "https://www.apache.org/licenses/LICENSE-2.0")!

    /// The repository's LICENSE, which project.yml copies into both apps, as
    /// paragraphs with the hard line breaks taken out so the text wraps to the
    /// screen. In English: the only version of the license that binds.
    static let licenseParagraphs: [String] = paragraphs(ofResource: "LICENSE")

    /// The repository's NOTICE (copyright and third-party notices, such as
    /// furble's MIT license for the LUMIX port), shown below the license.
    static let noticeParagraphs: [String] = paragraphs(ofResource: "NOTICE")

    private static func paragraphs(ofResource name: String) -> [String] {
        guard let url = Bundle.main.url(forResource: name, withExtension: nil),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return text.components(separatedBy: "\n\n").compactMap { paragraph in
            let lines = paragraph.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
            let joined = lines.filter { !$0.isEmpty }.joined(separator: " ")
            return joined.isEmpty ? nil : joined
        }
    }
}
