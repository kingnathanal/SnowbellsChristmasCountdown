# Snowbells 1.0 · App Store Connect

## Release checkpoint · December 16, 2026

Version 1.0 build 1 was uploaded through Xcode Organizer and tested through TestFlight. The iPad screenshots uploaded successfully. The replacement medium iPhone files started uploading. Confirm all five previews and save before continuing. Public submission, approval and automated Xcode Cloud distribution remain unconfirmed. Check App Store Connect before repeating an upload.

## App record

| Field | Value |
| --- | --- |
| Platform | iOS (iPhone and iPad) |
| Primary language | English (U.S.) |
| Name | Snowbells: Christmas Countdown |
| Subtitle | Decorate, Play & Call Santa |
| Bundle ID | dev.williambritton.snowbells |
| Proposed SKU (verify in App Store Connect) | SNOWBELLS-IOS-001 |
| Category | Entertainment |
| Marketing URL | https://snowbells.williambritton.dev/ |
| Support URL | https://williambrittonjr.com/support/ |
| TestFlight feedback email | help@williambrittonjr.com |
| Privacy policy URL | https://snowbells.williambritton.dev/privacy.html |

## Promotional text

How many sleeps until Christmas? Tap the lights to play a tune, roll a snowman and decorate a tree while you wait for Santa’s sleigh.

## Description

Watch the seconds tick down to Christmas morning in a snowy world that responds to your touch. Brush a trail through the falling snow, tap the glowing bulbs to play a tune or ring the bells to hear a holiday chime.

Make a tree your own  
Pick ornaments, change their colors and hang them on the branches. Switch players to see how everyone decorated their tree.

Play in the snow  
Draw a picture in the snow or roll a snowball until it becomes a snowman. Start over whenever you like.

Check in with the North Pole  
Tap Call Santa for a pretend call with a playful message on screen. Keep a wish list on your device and watch for Santa’s sleigh on Christmas morning.

Share one iPhone or iPad  
Each player can keep their own tree and wishes. Use a nickname or play as a guest. Snowbells works offline with no account, ads or in-app purchases.

## Keywords

snowman,holiday,winter,ornaments,tree,wishes,carols,music,reindeer,sleigh,lights,december

## TestFlight beta description

Count down to Christmas, decorate a tree and play in the snow on iPhone or iPad. Try the Christmas morning celebration any day from the player menu. No account needed.

## What to Test

1. Tap Skip for now or choose a nickname. Rotate your device and check that the scene reaches the bottom and sides and the buttons stay accessible.
2. Decorate a tree, add a wish, switch players and switch back. Reopen the app in airplane mode and check that your first tree and wish remain.
3. Play music, open Control Center and toggle Silent Mode. With Silent Mode off, return to the app and tap Bells. Check for delayed notes or missing audio.
4. Draw in the snow, roll a snowman and try Call Santa. Tap the greeting above the countdown and choose Preview Christmas morning.
5. Include your device, OS version and steps in feedback. Avoid sharing names or wish lists.

## App Review notes

No sign-in required. Tap Skip for now to use a guest profile. Tap the greeting at the top, then Preview Christmas morning to see the December 25 experience without changing the device clock. Call Santa displays a simulated text response with a chime. It does not place a phone call or use a microphone. The app bundles its content and works offline. Tap the greeting to find the privacy policy.

## Screenshots

Choose the display slot in App Store Connect first. Use the dimensions shown under its upload area and check [Apple’s current specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/). These portrait sizes were used for 1.0.

| Slot | PNG dimensions |
| --- | --- |
| iPhone with Dynamic Island, medium | 1206 × 2622 (also accepts 1179 × 2556) |
| iPhone with Dynamic Island, large | 1320 × 2868 |
| iPad 13-inch | 2064 × 2752 |

The first phone set failed because the large PNGs went into the medium slot. The replacement set used 1206 × 2622. Keep separate folders for each device and size. Prefer native simulator captures for the selected slot. Verify pixels on a Mac with `sips -g pixelWidth -g pixelHeight -g hasAlpha *.png`. Use opaque RGB PNGs, inspect the output and upload the individual images in order.

1. Countdown with lights and a decorated tree.
2. Tree editor showing the ornaments and color palette.
3. Christmas morning preview with the sleigh centered.
4. Snow play with completed snowmen and a drawing.
5. Wishes with fictional entries and the keyboard dismissed.

Use a fictional player such as Holly. Tap the greeting → Preview Christmas morning to capture Santa without changing the clock. Wait for each capture to finish before advancing. Inspect the status bar, bottom controls and animation timing for every device.

The [1.0 simulator harness](https://github.com/kingnathanal/SnowbellsChristmasCountdown/tree/c860eeb3c8868c37b1d78032104c2394910ea2cc) contains the workflow, capture.sh and scenes.js. It runs on Mac runners and modifies the checked-out Swift and HTML files during the run. For future releases, copy the harness onto a disposable branch from the intended release commit, update its branch filter and device selection, and review selectors against the current app. Download the artifacts after both jobs succeed. Archive the shipping app from a clean release checkout. Never distribute the instrumented capture build.

## Release checklist for updates and new apps

1. For a new app, register an explicit bundle ID for the correct developer team and create the matching App Store Connect record. Choose a unique SKU, app name and support contact. For updates, reuse the existing record and check the most recent build number.
2. Review [device checks](README.md). Verify the release commit, target, icon, display name, signing team, marketing version and unused build number. Check which HTML and assets are bundled.
3. Archive in Xcode. In Organizer choose Distribute App → App Store Connect and complete upload. Wait for processing. Review any export compliance prompts against the actual implementation and dependencies of that build.
4. In TestFlight, add the processed build to an internal group and invite the tester's App Store Connect account. Open the invitation on the device. Test the uploaded build, including cold launch offline, audio interruptions, local saves, rotation and the seasonal preview.
5. For optional Xcode Cloud distribution, verify the branch trigger, shared scheme, iOS Archive action with TestFlight and App Store preparation, and internal testing post-action. Confirm a new build actually reaches the group. A successful Build action alone is insufficient.
6. Review the listing, screenshots, age rating, content rights, pricing, availability, privacy answers, support and policy URLs, review contact and notes. Select the tested build. Confirm the release method and obtain the owner's go-ahead before submitting.
7. Record version, build, commit, verification results, App Review outcome and any fixes for the next release. Keep personal information and credentials outside the repository.
