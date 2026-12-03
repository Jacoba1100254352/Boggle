import SwiftUI
import WebKit

enum PublisherGuide: String {
    case privacy
    case support

    var title: String {
        switch self {
        case .privacy: return "Privacy policy"
        case .support: return "Help and support"
        }
    }

    var publishedURL: URL? {
        let key = self == .privacy ? "PublisherPrivacyURL" : "PublisherSupportURL"
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String,
              let url = URL(string: value),
              url.scheme?.lowercased() == "https", url.host?.isEmpty == false else { return nil }
        return url
    }

    var bundledPage: URL? {
        let name = self == .privacy ? "privacy" : "index"
        return Bundle.main.url(forResource: name, withExtension: "html", subdirectory: "PlayerGuide")
    }
}

struct PublisherGuideLink: View {
    let page: PublisherGuide

    var body: some View {
        if let url = page.publishedURL {
            Link(page.title, destination: url)
        } else {
            NavigationLink(page.title) {
                if let file = page.bundledPage {
                    LocalGuidePage(file: file)
                        .navigationBarTitleDisplayMode(.inline)
                } else {
                    Text("This page could not be opened.")
                }
            }
        }
    }
}

private struct LocalGuidePage: UIViewRepresentable {
    let file: URL

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView()
        view.loadFileURL(file, allowingReadAccessTo: file.deletingLastPathComponent())
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}
}
