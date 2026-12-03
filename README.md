# Word grid game for Hasbro

An independently developed SwiftUI word game by Jacob Anderson for iPhone and iPad. A player traces or types words against the clock on a 4 × 4 or 5 × 5 board. At the end of a round, tapping a missed word shows its numbered path. The game, dictionary, and round review run entirely on the device. Settings and the best score persist locally.

Hasbro may adapt, rebrand, host, distribute, sublicense, and sell this revision under the [commercial handoff license](LICENSE.md). The offline dictionary contains 78,949 U.S. English entries. Its source, reproducible generation settings, and third-party notices are included. [Word list provenance](release/WordList.md) · [Full notices](Boggle/WordListLicense.txt)

## Evaluate the app

Open `Boggle.xcodeproj`, select the shared **Boggle** scheme, choose an iPhone or iPad simulator, and run. The preview appears as **Word Grid**. The app supports iOS and iPadOS 17 or later and has no package dependencies or server to provision. Run the scheme’s tests using **Product → Test**.

## Publish under your account

[Publisher.xcconfig](Publisher/Publisher.xcconfig) configures both Debug and Release.

| Setting | Publisher choice |
| --- | --- |
| `PUBLISHER_DISPLAY_NAME` | Product title on the Home Screen and in the game. Set it to `Boggle` for a Boggle-branded build. |
| `PUBLISHER_BUNDLE_ID` and `DEVELOPMENT_TEAM` | A bundle ID registered to the publishing organization and that organization’s Apple team ID. |
| `PUBLISHER_SUPPORT_URL` and `PUBLISHER_PRIVACY_URL` | The publisher’s full HTTPS support and privacy URLs. The configuration file shows the URL syntax. Empty fields open the bundled pages offline. |

The [PlayerGuide folder](Publisher/PlayerGuide) contains standalone support and privacy pages and their stylesheet. To host them, add your organization’s support contact and privacy details, then serve the folder from any static HTTPS host. The same files supply the app’s offline guide. The [editable icon artwork](release/artwork/grid-path.svg) and the [asset catalog](Boggle/Assets.xcassets) are included for rebranding.

To distribute, archive the **Boggle** scheme for a generic iOS device in a released Xcode. Validate the signed archive in Organizer and deliver it to the matching App Store Connect record under your own team. Supply the publisher’s storefront details, screenshots, privacy disclosures, and pricing. The manual GitHub Actions workflow builds an unsigned archive for inspection. [Apple’s distribution guide](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases)
