# Snowbells

[Christmas Countdown](https://snowbells.williambritton.dev/) runs as an installable website and an offline iPhone and iPad app. Players can decorate a tree, draw in snow, roll snowmen, play music, save wishes and preview Santa's Christmas morning flyby. Call Santa shows a pretend message with a chime.

## Start here

| Task | Where to look |
| --- | --- |
| Change the shared experience | [index.html](index.html) contains the layout, artwork, interaction logic and local saves |
| Work on installation or offline web behavior | [manifest.webmanifest](manifest.webmanifest) and [sw.js](sw.js) |
| Build or debug iOS | [Xcode guide](iOS/README.md) and [Swift wrapper](iOS/Snowbells.swift) |
| Prepare a release or another app | [Store copy and repeatable release steps](iOS/AppStore.md) |
| Plan a change | [Contributor instructions](AGENTS.md) |

## Repository\n\nUse [kingnathanal/SnowbellsChristmasCountdown](https://github.com/kingnathanal/SnowbellsChristmasCountdown) for pull requests, Azure deployment checks and Xcode Cloud. Check `git remote -v` in existing clones. If the origin still uses the previous name, update it while keeping your existing HTTPS or SSH transport.\n\n## Local checks

Run these from the repository root with a current Node.js release and Python 3. No package installation is needed.

```sh
node --test tests/*.cjs
python3 -m http.server 8080 --bind 127.0.0.1
```

Open [the local preview](http://127.0.0.1:8080/). The service worker registers only over HTTPS. Test web offline behavior on the Azure preview after one successful online load. Check a second visit with networking disabled. For iOS, build in Xcode and launch in airplane mode.

## What ships where

Merging to `master` triggers Azure Static Web Apps. Check the production workflow and the live URL after merge. Xcode copies the root HTML into the app at build time. A website deployment cannot update an installed app. Archive and upload a new build to distribute changes through TestFlight or the App Store.

The [Snowbells policy](privacy.html) belongs here. Shared [app support](https://williambrittonjr.com/support/) lives in the [portfolio repository](https://github.com/kingnathanal/williambritton/tree/master/public/support). For another app, reuse the support route if appropriate and write a policy that matches that app's data practices.
