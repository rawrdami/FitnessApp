# Fitness (SwiftUI)

SwiftUI recreation of the fitness screen: profile header with health status, Strength / Cardio / Focus cards with level rings, a "Workout window" recovery bar, and Body & Nutrition tracking. Requires Xcode 15+, iOS 16+.

## Features
- Tap a card to select it (white outline + Workout window). When the window is full, tap **Start** to run a timed session (1–20 min). Finishing adds progress and can level up (max level 4).
- Recovery windows: Strength 6h, Cardio 4h, Focus 2h. Sessions started before recovery count half.
- Weight, Water (+250/+500 ml) and Calories (add / swipe to delete meals) sheets; the header status (Healthy / Hungry / Dehydrated / Overfed) follows your day. Water and meals reset daily.
- Profile sheet: rename, reset progress. Everything persists locally.

## Open in Xcode
1. `brew install xcodegen`
2. `cd FitnessApp && xcodegen generate`
3. Open `FitnessApp.xcodeproj`, choose your Team under Signing & Capabilities, change the bundle ID (`com.example.fitnessapp`), run on your iPhone.

## Get an .ipa
**Option A – Xcode:** Product → Archive → Distribute App → Ad Hoc / Development (needs an Apple Developer account).

**Option B – GitHub Actions (no Mac needed):** push this folder to a GitHub repo, open the *Actions* tab → *Build IPA* → *Run workflow*. Download `FitnessApp-ipa`. That IPA is **unsigned**; install it with AltStore, Sideloadly or similar, which re-sign it with your Apple ID.

## App icon
`Sources/Assets.xcassets/AppIcon.appiconset/AppIcon.png` is your second image, cropped slightly to remove the transparent/black corner area and scaled to 1024×1024 (iOS applies the rounded mask itself).
