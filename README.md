# Pocket Ludo

Play [Pocket Ludo](mobile/) offline against a bot, share a screen with friends, or host a game from a PC or phone on the same Wi-Fi or hotspot.

## Save Pocket Ludo on an iPhone

Online rooms are paused. A future static deployment can serve the installable version from `public/` over HTTPS. It offers single player and shared-screen games. Nearby multiplayer stays in the native app and PC launcher.

1. Open the deployed site in Safari. Tap **Share**, then **Add to Home Screen**.
2. Enable **Open as Web App** if offered and tap **Add**.
3. Launch Pocket Ludo from its icon while still connected. Let the game finish loading and caching, then test it in airplane mode. If iOS clears website data, open the app with a connection again.

See [Apple's iPhone instructions](https://support.apple.com/guide/iphone/open-as-web-app-iphea86e5236/ios). Names and colors are stored locally. A Home Screen installation can have its own storage.

### Optional static hosting

For a future Vercel deployment, import the repository root using the Other preset. The checked-in `vercel.json` verifies the static bundle and serves `public/`. No backend, database or credentials are required. Run `node server/verify.cjs` with Node 22 or newer to verify the release. Use `mobile/tool/build.sh` after source changes to rebuild it.

## Credits

Pocket Ludo by Natnael Ashenafi, based on the [original Ludo game](https://github.com/yashksaini/Ludo) by Yash Kumar Saini.
