# Store tasks

Work that needs a store account, a Mac, or the owner's signing key. Never
commit a keystore, key.properties or a password.

| ID | Story | What to do | Exact steps | Why deferred | Status |
| --- | --- | --- | --- | --- | --- |
| STORE-1 | S-017 | Apple App Privacy label | App Store Connect > the app > App Privacy: choose "Data Not Collected". Kids Category: tick Kids, age band 5 and under. Answers are in docs/store/privacy.md. | Needs an Apple Developer account | open |
| STORE-2 | S-017 | Play Data safety, target audience, Designed for Families | Play Console > Policy > App content: Data safety "No data collected, no data shared"; Target audience ages 3 to 5 only; join Designed for Families; ads: none. Answers are in docs/store/privacy.md. | Needs a Play Console account | open |
| STORE-3 | S-017 | Host the privacy policy | Put the policy text from docs/store/privacy.md on a public page (a GitHub Pages page works) and paste its URL into both stores. | Needs the owner's hosting choice | open |
| STORE-4 | S-017 | Content rating questionnaires | Play: IARC questionnaire (expect Everyone). Apple: age rating questions (expect 4+). | Needs store accounts | open |
| STORE-5 | S-017 | Screenshots for both stores | Take phone screenshots of home, move card, all done with a sticker, sticker book (light mode) on a Pixel emulator and an iPhone simulator; Play needs 2 to 8 phone screenshots, App Store needs the 6.9 inch size. | Emulator offline (D: low on disk) and no Mac | open |
| STORE-6 | S-017 | Support email for the policy and listings | Choose a support address and put it in the policy text and both listings. | Needs the owner's address | open |
| STORE-7 | S-018 | Create the Android upload keystore (never commit it) | 1. In a terminal outside the repo: `keytool -genkey -v -keystore %USERPROFILE%\hopalong-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`. 2. Keep the file and its passwords in your password manager and back it up. 3. Create `android/key.properties` (it is in .gitignore) with: `storePassword=...`, `keyPassword=...`, `keyAlias=upload`, `storeFile=C:\Users\<you>\hopalong-upload.jks`. 4. `flutter build appbundle --release` now signs with it. | Secrets must be made by the owner | open |
| STORE-8 | S-018 | Play internal testing upload | Play Console > Testing > Internal testing: create a release, enrol in Play App Signing, upload `build/app/outputs/bundle/release/app-release.aab`, add testers, send the opt-in link. | Needs a Play Console account and the user's yes | open |
| STORE-9 | S-018 | TestFlight upload | On a Mac with Xcode: set the Team in Runner > Signing, `flutter build ipa --release`, upload with Transporter or `xcrun altool`, add testers in App Store Connect > TestFlight. Check that Xcode lists PrivacyInfo.xcprivacy under Runner > Copy Bundle Resources. | Needs a Mac and an Apple Developer account | open |
