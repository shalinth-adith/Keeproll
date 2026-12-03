# Keeproll — App Store listing

Everything App Store Connect asks for, ready to paste. Character limits in brackets.

## Identity

| Field | Value |
|---|---|
| Name [30] | `Keeproll` |
| Subtitle [30] | `Cleans only what you approve` (28). No price words here: guideline 2.3.7 rejects pricing in the name, subtitle and keywords. |
| Bundle ID | `me.adithyan.shalinth.Sift` (unchanged; invisible to users) |
| SKU | `keeproll-ios-1` |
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

> `storage,duplicate,photos,similar,screenshot,video,compress,cleaner,contacts,live photo,trim,space`

(97 characters; no other company's trademarks, such as chat app names; don't repeat words from the name or subtitle, and no price words such as "free")

## URLs

| Field | Value |
|---|---|
| Support URL | `https://shalinth-adith.github.io/Keeproll/support` |
| Privacy policy URL | `https://shalinth-adith.github.io/Keeproll/privacy` |
| Marketing URL (optional) | `https://github.com/shalinth-adith/Keeproll` |

Both pages are `docs/privacy.md` and `docs/support.md`. Turn on GitHub Pages (Settings → Pages → Deploy from a branch → `main`, folder `/docs`) and they're served at the paths above; `docs/_config.yml` keeps the internal docs out of the site.

## App Privacy (nutrition label)

- Does the app collect data? **No.** (Keeproll has no network access; the privacy manifest declares no collected data types and no tracking.)
- Tracking: **No.**

## Export compliance

`ITSAppUsesNonExemptEncryption` is already `false` in the Info.plist, so the question is answered automatically.

## App Review notes

> Keeproll is fully on-device: no login, no server. To test, grant Photos, Contacts and Calendar access on the "Set up access" page. The Review screen is the only place deletion happens. For photos and videos iOS then shows its own confirmation, and they go to Recently Deleted. The privacy policy is linked in Settings › About. Contacts and calendar changes write a backup file first (shared from the Summary screen).

## Screenshots

`store/screenshots/6.3/` holds the 10 images for the 6.1"/6.3" slot (1206 × 2622), captured 3 Dec 2026 on the iPhone 17 simulator with drawn demo photos (no real photos or people). Upload them in file order. Regenerate with `swift scripts/make_store_screenshots.swift` from `store/screenshots/raw-6.3/`.

Don't use the older `store/screenshots/6.9/` set: image 1 mentions price and image 3 shows a grouping bug that is now fixed. The 6.9" slot is optional.

`store/artwork/` holds the Header (3840 × 1646) and Search Results (3840 × 2560) images.

## Version 1.0 "What's new"

> First release.
