# Submitting to the App Store

## What you need

- An Apple Developer Program membership, 99 USD per year: https://developer.apple.com/programs/
- A Mac with Xcode 26 or later. Apple requires uploads to be built with the iOS 26 SDK.

## Upload

1. Clone the repository on the Mac and open `ios/MolarMassBench.xcodeproj`.
2. In Xcode, Settings, Accounts: sign in with the Apple ID of your developer membership.
3. Select the MolarMassBench target, Signing & Capabilities: choose your team. If Xcode says the bundle identifier is taken, change `com.asfaex13.molarmassbench` to one of your own. It cannot change after the first upload.
4. Run it on your own iPhone and check a few results against values you trust.
5. At https://appstoreconnect.apple.com choose Apps, +, New App: platform iOS, the bundle ID above, any SKU, such as `molarmass1`.
6. In Xcode set the destination to Any iOS Device, then Product, Archive. In the Organizer choose Distribute App, App Store Connect.
7. When the build appears in App Store Connect, attach it to version 1.0, fill in the listing below and submit for review.

For each later upload raise `CURRENT_PROJECT_VERSION` (Build), and `MARKETING_VERSION` (Version) for a new release.

## Listing

**Name** (30 characters at most, must be unique on the store): Molar Mass Bench

**Subtitle** (30 at most): Weigh-outs and electrolytes

**Category:** Utilities. Secondary: Education.

**Keywords** (100 at most): `molecular weight,chemistry,stoichiometry,formula,lab,battery,PEO,LiTFSI,reagent,molarity,polymer`

**Description**

> Type a formula or a common abbreviation and get its molar mass and elemental composition, then go straight to what you need to weigh.
>
> - Molar mass for nested brackets, fractional stoichiometry, hydrates and ions
> - Mass, moles and purity, with solution make-up
> - Theoretical capacity in mAh/g for electrode materials
> - PEO and lithium-salt electrolyte batches from the EO:Li ratio, with fillers by wt%
> - Reagent tables by equivalents, purity and density, with theoretical and percent yield
> - Your own named compounds
>
> Works offline. No account, no ads, no data collected.

**Privacy policy URL:** https://github.com/asfaex13/molar-mass-bench/blob/main/ios/PRIVACY.md

**Support URL:** https://github.com/asfaex13/molar-mass-bench/issues

**App privacy:** Data Not Collected.

**Encryption:** already answered in the project (none beyond exempt).

**Age rating:** answer No or None to every content question.

**Screenshots:** the "iOS build" run on the repository's Actions tab has a `screenshots` download, taken on a 6.9-inch iPhone. The app is iPhone only, so no iPad set is needed.

**Note for the reviewer:** No sign-in. All features work offline with the example values already loaded.
