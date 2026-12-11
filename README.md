# LANscape

A macOS menu bar app showing live status from a UniFi console (UDM, UDM Pro/SE, UDR, Cloud Gateway) via its local Network API: internet health and latency, Wi‑Fi channel plan and overlaps, clients, roaming and events, with notifications.

Requires macOS 27 and a UniFi Network API key (Settings → Control Plane → Integrations). The key is stored in your Keychain.

## Building

Copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig` and set your Apple Developer Team ID (the file is gitignored). Then open `LANscape.xcodeproj` in Xcode 27 and run the **LANscape** scheme. ⌘U runs the Swift Testing suite.

## Releasing

Releases are signed with a Developer ID certificate, notarised by Apple, stapled, and published as GitHub Releases (DMG + zip + SHA-256 checksums).

Installed copies update themselves with [Sparkle 2](https://sparkle-project.org). The release script signs the zip with an EdDSA key and adds it to `docs/appcast.xml`, which GitHub Pages serves at `https://jvanlint.github.io/LANscape/appcast.xml`. The appcast is only updated after the GitHub Release exists, so the download link is never broken.

The website at `https://jvanlint.github.io/LANscape/` is `docs/index.html` (plain HTML and CSS, no build step). Each release also uploads unversioned `LANscape.dmg` and `LANscape.zip`, so the site's buttons link to `releases/latest/download/…`; the script updates the version shown on the page in the same commit as the appcast.

One-time setup on the release Mac:

```sh
scripts/setup-notary.sh        # stores notarisation credentials in the Keychain
scripts/setup-sparkle-keys.sh  # creates the Sparkle signing key; writes the public key to Config/Info.plist
gh auth login                  # if not already signed in
```

Back up the Sparkle private key (the setup script prints how). If it's lost, installed copies can't accept further updates.

Then, from a clean `main`:

```sh
scripts/release.sh 1.0.0             # test, archive, sign, notarise, tag v1.0.0, publish
scripts/release.sh 1.0.1 --draft     # publish as a draft release (appcast not updated)
scripts/release.sh 1.0.1 --dry-run   # everything except tagging and publishing
```

The version comes from the argument; the build number is the commit count on `main`. Output goes to `build/` (ignored by git).
