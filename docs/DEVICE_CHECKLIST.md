# Tidykeep — iPhone test checklist (build 6)

About 30–40 minutes. Tick each box; write anything odd in the Notes column, with a screenshot if you can.

**Before you start**
- [ ] Your photos are backed up (iCloud Photos on, or a recent backup). Deletion in this test is real; Recently Deleted keeps photos for 30 days.
- [ ] Phone plugged in to the Mac. In Xcode, pick your iPhone as the destination and press Run (Release-like: Product › Scheme › Edit Scheme › Run › Build Configuration › Release).
- [ ] Delete any older Tidykeep from the phone first, so onboarding runs fresh.

**Make some test material (5 minutes).** Use these for every deletion test, never your real photos.
- [ ] 3 bursts of the same scene (hold the shutter, or take 4 quick shots each)
- [ ] 2 photos with your fingertip half over the lens
- [ ] 2 photos in your pocket, or with the lens face down on a table
- [ ] 1 photo of a plain white ceiling
- [ ] 1 night photo of the sky or city lights (should **not** be flagged)
- [ ] 1 portrait of someone in a red or orange top (should **not** be flagged)
- [ ] 1 video, about 30 s: 10 s normal, then 20 s in your pocket, silent
- [ ] 1 video, about 20 s, in the dark while you talk (should **not** be offered by Smart Trim)
- [ ] 1 slow-motion and 1 Cinematic video, if your iPhone can (should **not** be offered)
- [ ] In Contacts: create "Test Person" twice with the same phone number
- [ ] In Calendar: create the same event twice at the same time ("Test event")

---

## 1. First run and scan

| # | Check | Pass? | Notes |
|---|---|---|---|
| 1.1 | Onboarding: Welcome → Set up access → allow Photos (Full Access), Contacts, Calendar. No blank screens. | | |
| 1.2 | **Write down how long the first scan takes**, and your library size (Settings › General › About › Photos). | | ___ photos, ___ s |
| 1.3 | Second scan (pull down on Home): should finish in a few seconds. | | ___ s |
| 1.4 | Phone doesn't get hot during the first scan. | | |
| 1.5 | **Write down the size of every category on Results.** This decides the marketing headline. | | Videos ___ · Similar ___ · Chats ___ · Screenshots ___ · Trim ___ · Live ___ · Accidental ___ |

## 2. What it finds

| # | Check | Pass? | Notes |
|---|---|---|---|
| 2.1 | Similar Photos shows your 3 test bursts, with a sensible **Best** in each. | | |
| 2.2 | Accidental Shots: both finger photos, both pocket photos, the ceiling. | | |
| 2.3 | Accidental Shots does **not** show the night photo or the red-top portrait. | | |
| 2.4 | Smart Trim offers the 30 s pocket video with about 20 s cut. | | |
| 2.5 | Smart Trim does **not** offer the dark video with talking, the slow-mo or the Cinematic one. | | |
| 2.6 | Saved from Chats: open a few. Are they really from WhatsApp/Telegram, not your camera? | | ___ right of ___ |
| 2.7 | Expired Screenshots: are the codes/passes really expired? | | |
| 2.8 | Duplicate Contacts shows "Test Person" (and no real people merged wrongly). | | |
| 2.9 | Old Calendar Events shows "Test event" as a duplicate. | | |
| 2.10 | Any photo stored only in iCloud shows the cloud badge. | | |

## 3. Delete, trim, compress (test material only)

| # | Check | Pass? | Notes |
|---|---|---|---|
| 3.1 | Select your test bursts' extras + accidental shots → Review → **Delete**. The iOS prompt names the right number. | | |
| 3.2 | Open Photos › Recently Deleted: exactly those photos are there, nothing else. | | |
| 3.3 | Summary shows the right total. | | |
| 3.4 | Smart Trim the pocket video: a new ~10 s copy appears in Photos with the **same date and place**, and plays with sound. The original is under "Waiting for Review". | | |
| 3.5 | Compress a large video (Large Videos › "Save ~"): the copy looks fine and keeps date/place. | | |
| 3.6 | Merge "Test Person": one card left with every number; a backup appears in Settings › Backups. | | |
| 3.7 | Remove the duplicate "Test event": one left in Calendar; backup in Settings. | | |
| 3.8 | Close the app in the middle of a Smart Trim. Reopen: no half-saved copy, original untouched. | | |

## 4. Vault, widget, everything else

| # | Check | Pass? | Notes |
|---|---|---|---|
| 4.1 | Private Vault: first open waits for **Unlock**; Face ID works; add 2 test photos. | | |
| 4.2 | Leave the app and come back: the vault is locked again; app switcher hides its contents. | | |
| 4.3 | Add the Tidykeep widget to the Home Screen: shows free space. | | |
| 4.4 | Dark mode (Control Centre): Home, Results and Review look right. | | |
| 4.5 | Settings › Accessibility › Larger Text, max size: Home and Review still usable. | | |
| 4.6 | Phone language Hindi or Tamil (optional): no English left on Home and Review. | | |
| 4.7 | Turn on Airplane Mode and scan: everything still works (proves no network). | | |
| 4.8 | No crash anywhere in the whole test. | | |

---

## When you're done

Send back: the ticked list, the numbers from 1.2, 1.3 and 1.5, and screenshots of anything that failed. Then: archive build 6 → TestFlight → submit.
