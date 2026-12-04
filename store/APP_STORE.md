# Tidykeep — App Store listing

Everything App Store Connect asks for, ready to paste. Character limits in brackets.

## Identity

| Field | Value |
|---|---|
| Name [30] | `Tidykeep: Photo Cleaner` (23). The name under the icon is `Tidykeep`. |
| Subtitle [30] | `Cleans only what you approve` (28). No price words here: guideline 2.3.7 rejects pricing in the name, subtitle and keywords. |
| Bundle ID | `me.adithyan.shalinth.Sift` (unchanged; invisible to users) |
| SKU | `sift-ios-1` (set when the record was created; can't change) |
| Primary category | Utilities |
| Secondary category | Photo & Video |
| Price | Free, no in-app purchases |
| Age rating | 4+ (no objectionable content; answer "No" to every question) |
| Copyright | `© 2026 Shalinth Adithyan` |

## Promotional text [170]

> Free, with no subscription and no ads. Find similar photos, pocket shots and large videos, then approve exactly what goes. Nothing leaves your iPhone.

(150 characters)

## Description [4000]

Paste `store/description.txt` as it is (1,669 characters). It is plain text, because the App Store shows Markdown marks as characters.

## Keywords [100]

> `storage,duplicate,similar,screenshot,video,compress,declutter,contacts,live,trim,space,blurry,swipe`

(99 characters; no other company's trademarks, such as chat app names; don't repeat words from the name or subtitle, and no price words such as "free")

## URLs

| Field | Value |
|---|---|
| Support URL | `https://shalinth-adith.github.io/Tidykeep/support` |
| Privacy policy URL | `https://shalinth-adith.github.io/Tidykeep/privacy` |
| Marketing URL (optional) | `https://github.com/shalinth-adith/Tidykeep` |

Both pages are `docs/privacy.md` and `docs/support.md`. GitHub Pages has served them at the paths above since 4 Dec 2026 (`main`, `/docs`); `docs/_config.yml` keeps the internal docs out of the site.

## App Privacy (nutrition label)

- Does the app collect data? **No.** (Tidykeep has no network access; the privacy manifest declares no collected data types and no tracking.)
- Tracking: **No.**

## Export compliance

`ITSAppUsesNonExemptEncryption` is already `false` in the Info.plist, so the question is answered automatically.

## App Review notes

Paste `store/app-review-reply.txt` into Notes, and into the reply to Apple's 2.1 request of December 2026. Fill in the iPhone model and iOS version first.

## Screenshots

`store/screenshots/6.3/` holds the 10 images for the 6.1"/6.3" slot (1206 × 2622), captured 3 Dec 2026 on the iPhone 17 simulator with drawn demo photos (no real photos or people). Upload them in file order. Regenerate with `swift scripts/make_store_screenshots.swift` from `store/screenshots/raw-6.3/`.

The 6.9" slot is optional; App Store Connect scales these images for it.

`store/artwork/` holds the Header (3840 × 1646) and Search Results (3840 × 2560) images.

## Version 1.0 "What's new"

> First release.
