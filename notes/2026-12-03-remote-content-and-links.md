# 2026-12-03: remote content and link clicks in Quick Look

## Request (Jeremy)
1. "images and other content do not load properly from remote links (at least in markdown docs,
   possibly other formats)"
2. "clicking hyperlinks or interacting with content doesn't work, e.g., in previews of markdown
   docs (possibly also in other formats)"

## Root cause (one cause, three symptoms)
Quick Look runs preview extensions under `/System/Library/Sandbox/Profiles/quicklook-preview.sb`,
not the normal app sandbox (`application.sb`). That profile never reads
`com.apple.security.network.client` and has no `lsopen` rule. Evidence from `log show` while a
real Finder panel was open (v1.1.0):
- `Sandbox: MD Buddy Preview(…) deny(1) network-outbound /private/var/run/mDNSResponder`
  → the extension's URLSession (the `mdbuddy-remote:` image proxy) failed at DNS.
- `Sandbox: com.apple.WebKit.Networking(…) deny(1) network-outbound remote:*:443`
  → WebKit's own loads (srcset, video, audio) failed. WebKit's network process turns on the
  sandbox state flag `BlockNetworkAccess` when its host may not reach the mDNSResponder socket
  (`blockNetworkAccessIfNeeded` in WebKit's NetworkProcessCocoa.mm, read 2026-12-03).
- `Sandbox: MD Buddy Preview(…) deny(1) lsopen` and `NSWorkspace.shared.open` returning false
  → a clicked link did nothing. The click itself arrived (`decidePolicyFor` ran with
  `.linkActivated`), and in-page interaction (`<details>`, video controls) already worked.

This corrects the 2026-09-23 note "QL extensions get no network even with network.client
entitlement": true, but the profile does honor `com.apple.security.temporary-exception.sbpl`.

## Fix (branch `fix-remote-content-and-links`)
`PreviewExtension/MDBuddyPreview.entitlements` gained
`com.apple.security.temporary-exception.sbpl` with three rules:
`(network-client)`, `(allow network-outbound (literal "/private/var/run/mDNSResponder"))`,
`(allow lsopen)`. No Swift logic changed. Comments, the placeholder chip's tooltip, the README
limitation bullet and `examples/showcase.md` no longer say remote images cannot load.

## Verified in a real Finder Quick Look panel (clean build, macOS 26.7.3)
- Markdown `![](https://…)` image and a shields.io SVG badge load (extension's URLSession).
- `<picture><source srcset>` and a remote `<video>` load and play (WebKit's network process).
- Web link → opened in Chrome; local file link (`docs/icon.png`) → opened in Preview.
- `<details>` expands on click.
- `cd Core && swift test`: 119 tests, 0 failures.
- Remaining denial in the log: `mach-lookup com.apple.Safari.SafeBrowsing.Service` (harmless).
- Not tested: `mailto:` links (would have opened Mail), in-page anchor click, notebooks with
  remote content (same page shell and same sandbox, so expected to behave the same).

## Tools added
- `scripts/qlopen.sh FILE OUT.png [SECONDS]`: opens a Finder Quick Look panel and leaves it
  open (finds the panel through accessibility, so it also works when Finder reuses the window);
  `scripts/qlopen.sh --close` closes an open panel (activates Finder and presses Space).
- `scripts/click.swift`: posts a left click at a screen point (`swiftc -O scripts/click.swift
  -o build/click`).

## Lessons
- Finder keeps the closed Quick Look window around (same window id, 580×360), so "a new window
  id appeared" is not a reliable open test; `scripts/qlcapture.sh` still uses that test.
- `screencapture -l <id>` captures an occluded window as if visible; use `-R x,y,w,h` to see
  what is really on screen before posting clicks.
- These scripts type Space and click on the live desktop. Jeremy was typing in another window
  during this session; ask before running them.
- `NSLog` from the extension did not appear in `log show`; `os.Logger` with `privacy: .public` did.
- Reinstalling while a panel is open gives "Extension … failed during preview of this document"
  until the panel is reopened.

## Open / not done
- 2026-12-03, Jeremy: "let's merge to main and bump the version (minor update) with a new
  release". Version → 1.2.0 (project.yml and project.pbxproj), main fast-forwarded, tag
  `v1.2.0`, release with MD-Buddy-1.2.0.zip (arm64, ad hoc signed, sha256 9b3841f8…054548f;
  unpacked with unzip(1): signature verifies, the three sbpl rules are in the extension's
  entitlements). The 1.2.0 build was not re-clicked in a live panel: it differs from the
  verified build only by the version number.
- `temporary-exception` entitlements are fine for the ad hoc signed build; the Mac App Store
  would question them (not a current distribution path).
- Previews now make network requests for remote images/media when a file is previewed.
- `scripts/qlcapture.sh` could use the accessibility-based detection from `qlopen.sh`.
