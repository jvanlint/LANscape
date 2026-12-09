# LANscape

A macOS menu bar app showing live status from a UniFi console (UDM, UDM Pro/SE, UDR, Cloud Gateway) via its local Network API: internet health and latency, Wi‑Fi channel plan and overlaps, clients, roaming and events, with notifications.

Requires macOS 27 and a UniFi Network API key (Settings → Control Plane → Integrations). The key is stored in your Keychain.

## Building

Open `LANscape.xcodeproj` in Xcode 27 and run the **LANscape** scheme. ⌘U runs the Swift Testing suite.

## Releasing

Releases are signed with a Developer ID certificate, notarised by Apple, stapled, and published as GitHub Releases (DMG + zip + SHA-256 checksums).

One-time setup on the release Mac:

```sh
scripts/setup-notary.sh      # stores notarisation credentials in the Keychain
gh auth login                # if not already signed in
```

Then, from a clean `main`:

```sh
scripts/release.sh 1.0.0             # test, archive, sign, notarise, tag v1.0.0, publish
scripts/release.sh 1.0.1 --draft     # publish as a draft release
scripts/release.sh 1.0.1 --dry-run   # everything except tagging and publishing
```

The version comes from the argument; the build number is the commit count on `main`. Output goes to `build/` (ignored by git).
