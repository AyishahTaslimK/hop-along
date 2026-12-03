# Hop Along: privacy and store answers

Hop Along collects nothing. It has no accounts, no network access, no
analytics, no ads, no camera, no microphone and no location. A child's
stickers and finished sessions are kept in one file on the phone. The app
itself never sends it anywhere. If a grown-up has the phone's own backup
turned on (Google on Android, iCloud on iPhone), the phone may include that
file in its backup, so progress can come back on a new phone. This is
enforced in the repo by `test/release/manifest_test.dart`
(no INTERNET permission in the release manifest, no usage descriptions on
iOS, privacy manifest present) and `test/release/dependencies_test.dart`
(only allowed packages).

## Privacy policy text (paste into the store pages and the policy URL)

> Hop Along does not collect, store off the phone, share or sell any
> information. The app does not connect to the internet. The stickers a
> child earns and the sessions they finish are kept on this phone, and the
> app itself never sends them anywhere. If a grown-up has the phone's own
> system backup turned on (Google on Android, iCloud on iPhone), the phone
> may include them in that backup, which is handled by the phone maker and
> not by Hop Along; this lets progress move to a new phone. Deleting the
> app removes them from the phone, and a grown-up can also use
> Grown-ups > Delete all progress. The app has no accounts, no ads, no
> analytics and no tracking, and asks for no permissions. The phone's
> speech voice reads each move aloud; this happens on the phone.
>
> Questions: <support email, see docs/deferred/STORE.md STORE-6>

## Apple App Store

| Question | Answer |
| --- | --- |
| App Privacy ("nutrition label") | Data Not Collected (the developer receives nothing; the phone's own iCloud backup is not collection by the app) |
| Tracking | No (`NSPrivacyTracking` false, no tracking domains) |
| Privacy manifest | `ios/Runner/PrivacyInfo.xcprivacy`: no collected data types; required-reason APIs come from plugin manifests |
| Age rating | 4+ |
| Kids Category | Yes, age band 5 and under |
| Parental gate | Grown-ups button: 3 second hold, then a sum |
| Links out, purchases, ads | None |
| Export compliance | `ITSAppUsesNonExemptEncryption` is not needed: no network and no custom encryption. Answer "No" to the encryption question |

## Google Play

| Question | Answer |
| --- | --- |
| Data safety: collect or share data | No data collected, no data shared (Android system backup stays on and is the phone's own; the app sends nothing) |
| Data safety: encrypted in transit / deletion request | Not applicable (the app sends no data off the phone; the phone's own backup is not the app's transfer) |
| Target audience | Ages 3 to 5 only (Designed for Families) |
| Ads | None |
| Permissions | None (release manifest declares none) |
| Content rating | Everyone (IARC questionnaire: no violence, no chat, no purchases, no location) |
| App access | All functionality available without login |

## Listing text

**Title:** Hop Along: animal moves

**Short description (80 characters):** Five animal moves a day that get little ones hopping.

**Full description:**

Hop Along turns five minutes of moving into a game for children aged 3 to 5.
Each day a few animal friends show a move: hop like a frog, walk on your
hands and feet like a bear, stretch like a giraffe. A big picture, a spoken prompt and a ring that
empties show how long to go. Finish the moves and earn a sticker for the
sticker book.

- Big, simple buttons for small hands
- Every move is spoken aloud and shown as a picture
- No scores, no timers that rush, no losing
- Choose a small room or a big room for the moves
- Pick one, two or three sessions a day; the animals rest after that
- Grown-ups area (hold, then answer a sum) for settings and to delete progress
- No ads, no accounts, no internet, nothing collected

**Screenshots needed:** home, move card, all done with a sticker, sticker
book (phone, light). See docs/deferred/STORE.md STORE-5.

## Checklist

- [x] No INTERNET permission in the release manifest (test)
- [x] No usage descriptions in Info.plist (test)
- [x] Apple privacy manifest in the Runner target (test)
- [x] Only allowed packages (test)
- [ ] Policy URL, support email, screenshots, store forms: docs/deferred/STORE.md
