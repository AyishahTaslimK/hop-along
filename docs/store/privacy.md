# Hop Along: privacy and store answers

Hop Along collects nothing. It has no accounts, no network access, no
analytics, no ads, no camera, no microphone and no location. A child's
stickers and finished sessions are kept in one file on the phone and go
nowhere. This is enforced in the repo by `test/release/manifest_test.dart`
(no INTERNET permission in the release manifest, no usage descriptions on
iOS, privacy manifest present) and `test/release/dependencies_test.dart`
(only allowed packages).

## Privacy policy text (paste into the store pages and the policy URL)

> Hop Along does not collect, store off the phone, share or sell any
> information. The app does not connect to the internet. The stickers a
> child earns and the sessions they finish are saved only on this phone,
> and are removed when the app is deleted or when a grown-up uses
> Grown-ups > Delete all progress. The app has no accounts, no ads, no
> analytics and no tracking, and asks for no permissions. The phone's
> speech voice reads each move aloud; this happens on the phone.
>
> Questions: <support email, see docs/deferred/STORE.md STORE-6>

## Apple App Store

| Question | Answer |
| --- | --- |
| App Privacy ("nutrition label") | Data Not Collected |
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
| Data safety: collect or share data | No data collected, no data shared |
| Data safety: encrypted in transit / deletion request | Not applicable (no data leaves the phone) |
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
Each day a few animal friends show a move: hop like a frog, stomp like a
bear, stretch like a giraffe. A big picture, a spoken prompt and a ring that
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
