# Working on Snowbells

Start with [the project overview](README.md). Use [the iOS guide](iOS/README.md) for builds and [the release guide](iOS/AppStore.md) for store copy, screenshots and submission status.

## Before changing anything

- Check the current branch, local changes and latest merged commit on `master`. Preserve local signing changes. Keep credentials, personal data, provisioning profiles and `xcuserdata` out of commits.
- Use a focused branch and pull request. Will normally reviews and merges. Check review comments against the latest commit and report what was actually verified.
- For features shared by the site and app, edit the root `index.html`. The app loads its bundled file locally. Keep new resources available offline in both builds. Check Xcode's Copy Bundle Resources and the web cache in `sw.js` when adding assets.
- Keep the default experience usable as a guest. Use fictional profiles and wishes in fixtures and captures. Do not hard-code family names or add parent-authored messages.

## Behaviors to preserve

- Keep the scene edge to edge and controls inside safe areas on rotation. Test both orientations on phone and tablet. Keep touch drawing responsive and respect reduced motion. Countdown strokes fade after a pause. Snow play retains a drawing until cleared or exited.
- Preserve existing local profiles, tree colors and wishes. Maintain legacy reads and per-player field updates when changing storage. The browser and app have separate saves.
- Use the device's local Christmas date. Previewing the celebration must leave the real Christmas morning event available.
- Safari uses Web Audio. The iOS bridge handles bells, music and haptics. Keep WebKit and UIKit work on the main thread, audio activation and rendering on the serial audio queue, and cancellation checks across interruptions. Preserve Silent Mode behavior.
- Revisit the in-app policy, public policy and store disclosures together when changing data use, network access, SDKs or permissions.

## Verify and report

1. Run `node --test tests/*.cjs` at the repo root. Add coverage for changed behavior. These tests do not verify native signing, actual sound or screen layout.
2. Check affected interactions in the web preview and use the iOS guide for device checks. Keep the shared Snowbells scheme committed with Archive set to Release.
3. Report the commit or PR, tests run, checks still pending and whether a website deploy or an iOS rebuild is needed. Distinguish preview, production, TestFlight and public App Store release.
4. Update the relevant guide when a repeatable fix, deployment step or release decision changes. Keep screenshot automation and generated images out of the shipping target.
