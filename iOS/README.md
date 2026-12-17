# Snowbells for iPhone and iPad

Open Snowbells.xcodeproj in Xcode on a Mac. Keep the parent directory intact. The target copies the same index.html used by the website into the app at build time. No package installation or web server is needed.

1. Select the Snowbells scheme and an iPhone simulator. Run with Command-R.
2. For a device, select the Snowbells target, open Signing & Capabilities and select your own team. Keep dev.williambritton.snowbells for the existing App Store record.
3. Select the connected device and run. A signed App Store or TestFlight release is separate from running locally.

## Shared scheme and signing

If Xcode Cloud warns that the scheme exists only locally, check Product → Scheme → Manage Schemes. Snowbells must be shared, with [its scheme](Snowbells.xcodeproj/xcshareddata/xcschemes/Snowbells.xcscheme) present on the remote branch. Check the selected team and registered explicit bundle ID if App Store Connect cannot find the app. Avoid creating a second identifier for an existing release.

For a Release archive, select Any iOS Device (arm64) and choose Product → Archive. See [the release guide](AppStore.md) for distribution and screenshot checks.

## Checks

- Launch in airplane mode. Confirm the greeting, clock, reindeer and lights appear.
- Tap a bulb and finish a snowman on a supported iPhone to check the haptics. Test music, pause and backgrounding.
- Use Draw, Clear and Back. Check the keyboard with Wishes. Close and reopen to check local storage. Safari and the app have separate wish lists.
- After edits to index.html rebuild the app. For the web version, launch online once and let the service worker finish installing before testing offline.

For an unsigned simulator build from this directory run

    xcodebuild -project Snowbells.xcodeproj -scheme Snowbells -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build

## Audio checks on a physical device

- Start Music with Silent Mode on. Turn Silent Mode off in Control Center, return to Snowbells and tap Bells. Confirm sound returns without restarting. If Music paused, tap Music.
- With Silent Mode on, check that tapping a light stays quiet. With it off, try a light immediately after unlocking and returning from another app.
- Connect headphones and start a tune. Disconnect them and confirm playback pauses. Tap Music to resume on the current output.
- Test the Christmas preview as well as the main screen. The native app uses an ambient audio session. Safari uses Web Audio.
