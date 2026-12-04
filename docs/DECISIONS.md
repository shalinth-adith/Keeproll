# Keeproll — Decisions Log

> Locked project-wide decisions. Agents read this **before** writing code. Don't silently contradict an entry; if one needs to change, add a dated `### Amendment` under it. The original text is never edited.

---

**D1 — iOS 17.0 minimum, iPhone only, portrait.**
Why: the brief says iOS 17+; `@Observable` needs 17. APIs newer than 17 (limited Contacts access, `ContactAccessButton`) go behind `if #available`.

**D2 — XcodeGen manages the project.**
Why: a widget target (B5) and the Info.plist keys have to be added by agents, and hand-editing `project.pbxproj` is fragile. `project.yml` is the source of truth; `*.xcodeproj` is gitignored. Bundle ID `me.adithyan.shalinth.Sift`, team `649T62WKAQ` (same as the other projects).

**D3 — The folder and project names have no spaces.**
Why: the template was created as `cleaner_storage /` and `cleaner_storage .xcodeproj` (trailing space), which breaks shell scripts and `xcodebuild` arguments. Rename the folder to `Keeproll` (or at least drop the trailing space) and generate `Keeproll.xcodeproj`.

**D4 — Swift 6 language mode, default MainActor isolation, no third-party dependencies.**
Why: compile-time data-race safety for a heavily concurrent scanner; zero dependencies keeps review and privacy claims simple.

**D5 — MVVM with protocol-backed services and pure engines.** See ARCHITECTURE §2.
Why: the evaluators will ask “explain what you built”. Clear layers make that easy, and pure engines can be tested without a photo library.

**D6 — Similarity = dHash multi-index (whole library) + feature prints in a 60 s time window + union-find with an anchor check.**
Why: comparing all pairs is O(n²) and fails the “fast on large library” criterion. Near-identical *shots* happen close together in time; exact *duplicates* can be anywhere but hash to near-equal dHashes. Thresholds must be calibrated on the device (Day 2); record the values here as an amendment.

**D7 — Thumbnails never download from iCloud (`isNetworkAccessAllowed = false`).**
Why: speed, the privacy promise, and cellular data. iCloud-only assets without a local thumbnail are skipped in similarity and badged elsewhere. Video *preview* may allow network access: it's an explicit user tap, and the data comes from the user's own iCloud.

**D8 — Screenshots are excluded from Similar Photos.**
Why: they have their own category, and near-identical screenshots (same app UI) would create noisy groups.

**D9 — Nothing is pre-selected. Smart select is one explicit tap.**
Why: the brief evaluates safety. Pre-selection makes the user responsible for *un*-selecting. One tap keeps the speed.

**D10 — A single CleanupCart + a sheet-presented Review is the only path to deletion.** `CleanupPlan` can only be constructed in the Review feature. See ARCHITECTURE §7.
Why: “Nothing is deleted without approval” is evaluation criterion #2; a structural guarantee beats discipline.

**D11 — Contacts get a vCard backup before any merge or delete. `CNContactNoteKey` is never requested.**
Why: contact deletion is permanent (there's no Recently Deleted). The note key needs a special entitlement.

**D12 — Honest space copy.** Review and Summary explain Recently Deleted (30 days). Numbers for iCloud-only assets are labelled. We never mention caches, junk or boosting.
Why: the brief explicitly forbids promising what iOS doesn't allow; trust is the product.

**D13 — Scan cache in SwiftData (`@ModelActor`), keyed by `localIdentifier` + `modificationDate`. Feature prints aren't cached in v1.**
Why: sizes, hashes and sharpness are small and expensive to recompute. Prints are only computed for time-neighbours; revisit if warm rescans exceed 50 % of the cold time.

**D14 — Bonus order: Swipe → Blurry → TestFlight → Compress video → Widget. Vault and Calendar are skipped** unless everything else is done.
Why: demo value relative to cost, and reuse of existing code (see PRD §6). Every bonus feature routes deletions through the cart.

**D15 — No auth, no network, no analytics.** The global “dev-login bypass” convention is **N/A** for this project (there's no auth layer). The auth-bypass verification row in reports reads “N/A — no auth”.

**D16 — The demo is recorded in Limited Photos Access mode with a curated set of photos.**
Why: it keeps private photos out of the recording (a rule in the brief) and demonstrates limited-access handling at the same time.

### Amendment — 2026-09-24 (D14)
A paid Apple Developer account is confirmed. **TestFlight (B3) is committed, not optional.** Upload the first build at the end of Day 4, so any Beta App Review for external testers can finish before submission. Use the internal testing group as a fallback if external review is slow.

### Amendment — 2026-09-24 (D3)
The **outer local folder is kept** as `cleaner_storage ` for now, because renaming it mid-session would break the active Claude Code session. Everything inside has no spaces (`Keeproll/`, `Keeproll.xcodeproj`), and the GitHub repo is named `Keeproll`, so every clone is clean. Rename the local folder by hand between sessions if you want to.

### Amendment — 2026-09-24 (D13)
The scan cache is a **flat binary file** (`ScanCache`, an actor) instead of SwiftData. The cache is a pure key-value lookup keyed by `localIdentifier` + modification date; it needs no queries or relationships. A flat file loads ~10k records (feature prints included) in milliseconds and avoids SwiftData's `@Model`/`@ModelActor` friction under Swift 6 with default MainActor isolation. Feature prints **are** cached (not deferred as first planned), so a warm rescan does no Vision work at all. The file is written atomically with file protection; a corrupt or old-format file is ignored and rebuilt.

### Amendment — 2026-09-24 (D6)
- **Vision runs on one dedicated serial queue with a 4 s watchdog** (`FeaturePrintService`). Running `VNImageRequestHandler.perform` concurrently from the task group deadlocked the scan on the simulator: every cooperative-pool thread was parked in Vision's `dispatchGroupWait`. If Vision ever times out, it's disabled for the rest of the process and similar shots fall back to dHash (distance ≤ 10 inside the time window).
- **Exact duplicates keep the highest-fidelity file** (most pixels, then the largest file, then the earliest), not the "sharpest": JPEG re-compression artefacts inflate the Laplacian score, so the worse copy looked sharper.
- Screenshots are excluded in code, not with a `(mediaSubtypes & …) == 0` fetch predicate, which PhotoKit returned only 1 of 22 photos for.
- Starting thresholds: feature distance 0.45, anchor slack 1.35, duplicate dHash ≤ 3, fallback dHash ≤ 10, blur (Laplacian variance) < 60. **Still to calibrate on the real iPhone library.**

### Amendment — 2026-09-24 (D7, first real-device run: iPhone 15, 7,724 photos, iCloud "Optimize Storage")
- **Thumbnails use opportunistic delivery.** `.highQualityFormat` with network off returned *nothing* for photos whose original lives in iCloud, so grids and the calibration screen showed black squares. Opportunistic delivery shows the local small copy first and upgrades when it can.
- **Single-photo views the user opens (Compare, Calibrate) may load from the owner's iCloud**, like video preview. Grids and the scan never touch the network.
- **The scan asks for `.fastFormat` first** (PhotoKit's cached thumbnail, no decode), falling back to a local `.highQualityFormat` decode when the fast copy doesn't exist (error 3303 on freshly imported media).
- **Sharpness is measured at a fixed 160 px long edge** so scores are comparable whatever size PhotoKit returns. Cache format bumped to v2.
- First device numbers (before these fixes): cold scan 81 s for 7,724 photos (too slow vs. PRD target); at feature threshold 0.45, 39 % of photos were grouped (too loose; distance histogram peaks at 0.45–0.55). Thresholds to be set from on-device labels.

### Amendment — 2026-09-24 (D6, thresholds calibrated on device)
Calibrated with the DEBUG Calibrate screen on the owner's iPhone 15 (7,724 photos). Labels stayed on the device; only aggregate numbers were read from the console.
- **Feature threshold 0.45 → 0.75.** 22 labelled time-window pairs (21 "same moment", 1 "different"). At 0.45: precision 100 %, recall 52 %. At 0.75: precision 100 %, recall 95 % (20 pairs). The single "different" pair sits between 0.75 and 0.80, so 0.75 is the loosest value with no false matches. The tool's own pick (0.85, 95 % precision) was rejected: it rests on one negative example.
- **Anchor slack 1.35 → 1.15** (anchor distance ≤ 0.86), so a looser pair threshold doesn't let chains drift.
- **Blur threshold 60 → 45** on the fixed 160 px scale. 12 labelled photos: blurry at 33, sharp at 57 and above; 45 separates them and flags about the softest 1 % of the library (sharpness p1 = 57, p50 = 601).
- **Caveat:** 22 pairs and 12 photos from one library. Enough to fix gross mis-settings (the old 0.45 missed half of true duplicates), not a benchmark. Nothing is pre-selected (D9), so the cost of a borderline suggestion is one tap.
- **Warm rescan on device: 7,724 photos in 2.04 s** (all features from the cache).

### Amendment — 2026-09-24 (D6, scan speed on device)
Cold scans of the same 7,724-photo library on iPhone 15 (Debug build), each with the cache cleared via the DEBUG `-KeeprollResetCache` launch argument:

| Change | Cold scan |
|---|---|
| First run (high-quality thumbnails, 1 Vision queue, batches of 48) | 81 s |
| Fast-format thumbnails, calibrated thresholds | 59.5 s |
| 3 Vision lanes | 62 s (no gain: the Neural Engine serialises) |
| Sizes read in parallel in the workers; PHAsset passed, not re-fetched | 50 s |
| Continuous pipeline + reorder buffer instead of batches; emit once a second | **43.5 s** (≈ 56 s per 10k: inside the PRD target) |
| Grouper reports only changed groups to emit | pending measurement |

Vision is now the floor: 4,753 prints, ~98 s of Vision execution across the lanes. Warm rescan: 2.04 s. Group results were identical across all speed changes (1,213 groups, 4,249 photos), and the simulator fixture still yields exactly 4 groups.

### Amendment — 2026-09-24 (blur detection, test report F4)
**Focus score = √(Laplacian variance) ÷ pixel standard deviation** (contrast-normalised), replacing raw Laplacian variance. Raw variance scales with contrast, so a blurred dark photo scored 47.6 and slipped past the 45 threshold, while sharp low-contrast photos (fog, dim rooms) would be flagged. Measured on the fixture library: blurred 0.10–0.14, sharp 0.25–0.33, so a 2× gap. **Threshold 0.18** (between the two). Cache format v4 (scores changed meaning). The Calibrate screen's blur queue now samples mostly the softest 3 % of the library, since even sampling produced only 1 blurry photo in 12 labels. **Still to confirm with owner labels on the device.**

### Amendment — 2026-09-24 (D14, the last three bonus features)
All three follow D10: nothing leaves the library or the calendar except through Review.
- **Compress large videos.** HEVC 1080p export (720p fallback) with `AVAssetExportSession`. The new copy is saved to Photos first, with the original's date, location and favourite flag; only then is the original **added to the cart**, never deleted. It's offered only when the estimated saving is at least 20 MB and 25 % of the file, and the copy is thrown away if it isn't at least 10 % smaller. The export may download an iCloud original: the user started it on a single video.
- **Private vault ("PIN / Face ID").** Unlocked with `.deviceOwnerAuthentication` (Face ID, falling back to the device passcode), so Keeproll never stores a PIN of its own. Without a passcode the vault is unavailable, not unprotected. Files sit in Application Support/Vault with `.complete` file protection, and the vault re-locks when the app goes to the background and is covered in the app switcher. Adding photos **copies** them in; the originals go to the cart for Review. Removing a vault item is permanent and confirmed in its own dialog, since it's Keeproll's only copy.
- **Calendar cleanup.** Suggests exact duplicates (same title, start, end and all-day flag; the first is kept) and events that ended over a year ago. It covers only non-recurring events in editable calendars (no birthdays, subscriptions or repeating series), since deleting "this occurrence" of a series is rarely what people mean. It needs full calendar access (iOS 17). An `.ics` backup is written before anything is removed, shared from the Summary like the contacts `.vcf`, and all removals are committed together.

### Amendment — 2026-09-25 (app name: Sift → Keeproll)
The App Store name "Sift" is reserved by another developer's record, and the live store already has more than a dozen "Sift…" photo cleaners. The app is renamed **Keeproll** everywhere users and developers see it: display name, copy, targets, folders, schemes, module name, docs and the GitHub repository. **The bundle identifiers and App Group keep their original values** (`me.adithyan.shalinth.Sift`, `me.adithyan.shalinth.Sift.Widget`, `group.me.adithyan.shalinth.Sift`, and the log subsystem): they are invisible to users, they are what the App Store Connect record, provisioning profiles and App Group entitlement are bound to, and changing them would only add risk before TestFlight.


### Amendment — 2026-09-25 (D3, folder renamed)
The outer local folder is now `Keeproll/` (no trailing space), matching the repository. The stale `cleaner_storage .xcodeproj` template project was removed; `Keeproll.xcodeproj` is generated from `project.yml`.

### Amendment — 2026-09-30 (D6/D7/D13: smart categories, post-submission)
Two new detectors, chosen after a market survey found no mainstream iOS cleaner offering either (PRD §5.9).
- **Saved from chats.** Camera metadata is read from the **first 96 KB** of the original through a streamed `PHAssetResourceManager.requestData` that is cancelled once enough has arrived (one 512 KB retry for HEIC), parsed with an incremental `CGImageSource`. Never the full file, never from iCloud (D7): an unreadable header is "unknown", and unknown flags only on an explicit chat-app filename. The rules live in a pure `ProvenanceEngine`; conservative by construction (camera data always clears; camera-sized exports are capped at "possible"; favourites excluded).
- **Expired screenshots.** `VNRecognizeTextRequest` (fast, no language correction) on a 1024 px local thumbnail, on the shared `VisionRunner` lanes with a watchdog (same deadlock lesson as feature prints). Rules in a pure `ScreenshotExpiryEngine`; dates via `NSDataDetector`. **Recognised text is never stored or logged.** A future date never flags.
- **iOS 18 aesthetics** (`VNCalculateImageAestheticsScoresRequest.isUtility`) is a supporting signal for chats only, behind `#available`; iOS 17 simply lacks it.
- **Cache v5** adds provenance and expiry records (tri-state flags, kind, dates, confidence). Bumping the version invalidates v4 caches, so the first scan after this update is cold once.

### Amendment — 2026-10-17 (App Store readiness: privacy manifest, string catalog)
- **Privacy manifests** (`Keeproll/PrivacyInfo.xcprivacy`, `KeeprollWidget/PrivacyInfo.xcprivacy`): no tracking, no collected data types. Required-reason APIs declared: disk space `85F4.1` (shown to the user on Home, Results and the widget) and UserDefaults `CA92.1` (settings, last scan summary) + `1C8F.1` (the widget snapshot in the App Group). File-timestamp APIs are **not** declared: the only "modificationDate" reads are `PHAsset.modificationDate`, which is PhotoKit, not a file attribute, and the two `fileSizeKey` reads are not on Apple's list. Re-check this table whenever a new system API is added.
- **String catalogs** (`Keeproll/Resources/Localizable.xcstrings`, `KeeprollWidget/Localizable.xcstrings`) populated from Xcode's own extraction (370 + 9 strings). English is the source; a new language is one column in the catalog. Punctuation glue entries are marked do-not-translate. Xcode's IDE keeps the catalog in sync on build; from the command line, run `xcodebuild -exportLocalizations` / `-importLocalizations` after adding strings.

### Amendment — 2026-10-17 (D10: Live Photos to still)
Follows the compress-video shape exactly: the still is **added** first via `PHAssetCreationRequest` with only a `.photo` resource (the edited full-size still if present), carrying the original's date, location and favourite; only then is the original put in the cart. The paired clip's size (`.pairedVideo` resource) is what the category reports as freeable, so the dashboard never overstates. Converted originals and their stills are remembered in UserDefaults so neither is offered again. The DEBUG `-KeeprollSeedLivePhotos` flag builds three genuine Live Photos (shared content identifier, still-image-time track) because `simctl addmedia` can't pair loose files.

### Amendment — 2026-10-17 (D12: storage forecast)
A least-squares trend over at most 30 daily samples, never fewer than three distinct days. "Full" is defined as 2 GB free (the point where iOS updates and the camera start failing), not zero, and the card says so. Drift under 20 MB a day (or 0.01 % of capacity, about 50 MB on a 512 GB phone) is reported as steady rather than extrapolated, because deleting and emptying Recently Deleted make small week-to-week noise. History is one tiny JSON array in UserDefaults, local only.

### Amendment — 2026-10-18 (launch readiness: growth and diagnostics)
- **Rating prompt**: Apple's `requestReview`, asked **once per install**, only after a Summary that freed ≥ 500 MB with no failures, and never in the first session (`ReviewPrompter`). Fires 1.6 s after the count-up so it doesn't cover the result.
- **Share card**: an `ImageRenderer`-drawn 1440 px square ("I freed 3.1 GB · nothing left my iPhone"), offered via `ShareLink` on Summary only when photos were removed. User-initiated; no referral code, no tracking.
- **What's New**: keyed by **build number** (so TestFlight testers see it), shown once when the build changed and an entry exists; fresh installs mark the current build seen at the end of onboarding.
- **Diagnostics**: `MXMetricManager` subscriber writes payloads to Application Support/Diagnostics (last 30 kept); Settings → About → Diagnostics shares the newest. Payloads arrive only if the user shares analytics with developers. No SDK, no network.
- **Localisation**: Hindi and Tamil for every app and widget string and the permission prompts, from maintained tables in `scripts/l10n/`. English `^[…](inflect:)` plurals map to a single form in both languages. `knownRegions: [en, hi, ta]`.
- **App Clip**: deferred until launch data says day-one retention is the problem (`docs/RELEASE.md`).


### Amendment — 2026-10-18 (Accidental Shots and Smart Trim)
- **Accidental Shots** reuse the similarity scan's thumbnail: one 32 × 32 RGBA render per photo gives four luma statistics and a finger score (`AccidentalShotEngine`, pure). Libraries scanned before this read one cheap thumbnail per photo once, with no rehashing or Vision. The first simulator pass flagged six warm-background fixtures as fingers; the finger rule now needs one side or a corner (never opposite sides, never three or more), a skin-red ratio (red ≥ 1.3 × green), and a side other than the top. Tests cover each look-alike.
- **Smart Trim** samples frames with `AVAssetImageGenerator` (64 px, ±0.5 s keyframe tolerance) and judges them with the same statistics (`SmartTrimEngine`, pure). The saving is **measured**, not estimated: compressed sample sizes are summed with `AVAssetReader` (no decode), counting only samples whose presentation time falls inside a dead stretch, because the reader starts at the previous keyframe. Export is **passthrough**, so the copy is lossless and is the original minus the dead stretches; a re-encode made a copy larger than the original in the first simulator test.
- **Cache:** two trailing sections (exposure, trim), each with its own version byte, so older caches still load and a rule change drops only that section. No v5 → v6 bump.

### Amendment — 2026-10-18 (build 5 QA: detector look-alikes, Smart Trim safety)
- **Accidental Shots statistics v3.** Brightness is measured at the thumbnail's own size (≤ 256 px) with a lit-pixel share, because shrinking first averaged stars away. Colour, saturation and the finger check use a 96 px render. The finger rule adds **edge focus**: the median Laplacian along the blob's edge must be ≤ 12, since a finger against the lens is fully defocused while clothing edges are crisp. Blank requires grey. Stats use an upright copy of the thumbnail (hash and sharpness stay on the raw image, so cached similarity results remain consistent).
- **Smart Trim.** Dead = dark (or flat dim grey) **and** silent: audio is decoded to 8 kHz mono and any second above −35 dBFS keeps the stretch (± 1 s). Cinematic, slow-motion, spatial and multi-video-track videos are excluded; audio and timed-metadata tracks are all copied and the asset metadata is passed to the export. The 1 MB minimum is enforced at trim time; passthrough failure falls back to a highest-quality re-encode. Originals are queued at the **net** saving (compression too).
- **Pending pairs** (`trimPairs`, JSON in UserDefaults) replace the `trimmedVideos` set. Pairs are pruned when either side disappears.
- **Cache:** trailing sections are now length-prefixed (count, version, byte length), so a version change skips just that section. Older layouts stop parsing and are recomputed once.

### Amendment — 2026-10-20 (UI/UX review: one selection meaning, honest graphics)
- **A tick always means "will be removed."** The item that stays in a duplicate group gets a `KeepBadge` (and, in contacts, a star that picks it), never a tick. Calendar and Contacts used to show a filled tick for "keep", next to rows where the same mark meant "remove". FR-CON-3's delete action stays, as the standard `RemoveCheck`.
- **Bulk actions are words.** "Keep best in all" and "Merge all" are text buttons; one tap selects many items.
- **The Review button names the consequence:** "Delete 16 items · 2.5 MB", "Merge 2 contact groups", or both.
- **Storage graphics are to scale.** The ring and the Results bar draw one de-duplicated freeable total with no minimum size; the ring says "% used" in words.
- **One name per category** (`CleanupCategory.title`) on Home, Results and the screen title; the short card names are gone. Home shows the top three categories by size once results exist ("Biggest wins", "See all 11"), every category before the first scan or while photos are locked, and a Tools section.
- **Red stays on the final Review button only.** Smart Trim's cut part is neutral grey; the backup trash in Settings is secondary ink (its confirmation dialog stays destructive).
- **The vault doesn't prompt on first open**; it waits for Unlock until it has been unlocked once.
- Dark mode uses its own deep-teal hero (`heroTop`/`heroBottom`) instead of the bright mint accent.

### Amendment — 2026-12-03 (pre-submission test)
- **Pre-permission screens have one button, "Continue".** Apple's guidelines (HIG › Privacy, all permission types) forbid "Allow" wording and any skip or close action before a system prompt. "Allow all", the per-row "Allow" and "Not now" are gone; declining a system prompt still enters the app. Supersedes the "Not now" part of FR-PERM-3.
- **Onboarding buttons are pinned outside the scroll view.** They were cut off on iPhone 17, iPhone SE and iPad.
- **Plain photos (luma deviation < 12) are never blurry and never library-wide copies.** A clear sky, a wall and a pocket shot have no edges and all dHash to about zero, so they were suggested as "out of focus" and as copies of each other, and both feed "Select recommended". A dHash match now also needs similar brightness, contrast and colourfulness (cached `ExposureStats`). Cost: an exact copy of a plain photo is no longer found. Thresholds come from fixtures; check on the real library.
- **The Review bar is attached to each page, not around the navigation stack**, so a page's own bottom button stacks above it (Live Photos' Convert was hidden behind it).
- **Settings › About links to the privacy policy and support pages** (App Review 5.1.1(i)). They open in Safari; the app still makes no requests.
- **Warm ground is not a finger.** Orange sand dunes were flagged as "Finger over the lens". The finger rule now rejects a warm area that fills the whole bottom edge and runs off both sides (dunes: bottom 100 %, sides 31 % and 42 %; the finger fixture: right side 0 %). Cost: a finger across the entire bottom is missed. Cached scores are recomputed once (exposure section v4).

### Amendment — 2026-12-04 (rename to Tidykeep)
**The app is now Tidykeep** (App Store name "Tidykeep: Photo Cleaner"), chosen by the owner because "Keeproll: Photo Cleaner" is already on the App Store. The code, targets, public pages and repo follow the new name. The Bundle ID, app group and log subsystem keep `me.adithyan.shalinth.Sift`, so saved data and the App Store Connect record carry over. Build 6. Entries above keep the old name as history.

### Amendment — 2026-12-04 (launch animation, build 9)
- **Every cold launch after onboarding opens with a short animation** (`LaunchView`, about 1.4 s): the card pile fans out into the mark, the check draws, then it fades to Home. It isn't shown on the first run (onboarding has its own opening) or when returning from the background. It lies over Home, which loads underneath; a tap skips it; Reduce Motion gets a plain fade; VoiceOver skips it. What's New waits until it ends.
- **The build number jumps from 6 to 9** because App Store Connect renumbered the uploads of builds 5 and 6 to 7 and 8.
