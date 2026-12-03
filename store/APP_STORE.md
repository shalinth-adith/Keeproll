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

> Free. No subscription, no ads, no trial that turns into a weekly charge. Keeproll finds what's quietly filling your iPhone and lets you decide what goes: nothing is deleted until you approve it on a Review screen, and nothing ever leaves your phone.
>
> **Free, for real**
> • Every feature works without paying. There is nothing to unlock.
> • No subscription, no ads, no account.
> • No "your phone is full" warnings to rush you into buying.
>
> **What it finds**
> • Similar photos and exact duplicates, with the sharpest shot marked Best
> • Screenshots, old and new
> • Blurry, out-of-focus photos
> • Accidental shots: pocket photos, black frames and a finger over the lens
> • Large videos, with one-tap HEVC compression that keeps the date and place
> • Smart Trim: videos with long dark, silent stretches, saved as a shorter copy that keeps the rest exactly as it was
> • Photos saved from chat apps like WhatsApp and Telegram, told apart from the ones you shot
> • Expired screenshots: one-time codes, boarding passes, tickets, deliveries and coupons that are past their date
> • Live Photos you can turn into stills to drop the motion clip
> • Duplicate contacts, merged without losing a number or an email
> • Old and duplicate calendar events
>
> **Safe by design**
> • Nothing is pre-selected. Every suggestion is one explicit tap.
> • Review shows every item before anything is removed; tap any to keep it.
> • Photos and videos go to Recently Deleted for 30 days, so you can change your mind.
> • Contacts and calendar changes are backed up to a file you can share before they happen.
> • Favourites are never suggested.
>
> **Private by design**
> • No account. No network access. No analytics.
> • Everything is analysed on your iPhone, including the on-device text reading for expired screenshots. Text is read once and never stored.
> • The private vault keeps photos behind Face ID or your passcode, out of your photo library. Keeproll never uploads them.
>
> **Fast**
> • Scans a 7,000-photo library in under a minute the first time, and in a couple of seconds after that.
> • Results appear while the scan is still running.
>
> **Honest**
> • Keeproll never claims to clear caches or "junk": iOS doesn't allow apps to do that, and we won't pretend otherwise.
> • Space in iCloud-only photos is labelled as iCloud space.
> • A storage forecast on Home tells you where your free space is heading, once it has three days of readings.
>
> Also: swipe to sort suggestions one by one, a Home Screen widget with your free space, dark mode, Dynamic Type and VoiceOver throughout.
>
> Keep what matters.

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
