# Pocket Ludo

Play Ludo with **2–4 people on separate devices** over the same Wi-Fi network or phone hotspot. One phone or PC hosts the game. No internet connection is needed during play.

**[Download Pocket Ludo v1.2.0 for Android (APK)](downloads/Pocket-Ludo.apk?raw=true)**

Only the host needs the Android app or PC launcher. This APK uses the Android debug signing key.

## Join with one scan, fully offline

1. Turn on a phone hotspot or use a shared Wi-Fi network. Connect every player to it. If the phone says there’s no internet, stay connected.
2. On Android, open Pocket Ludo and tap **Host game**. On a PC, use the [local launcher](mobile/README.md#host-on-a-pc-or-phone) and select **Host game**.
3. Each guest scans the lobby QR code **once**. In the Android app, tap **Scan to join**. Guests without the app can use their phone camera and open the local link. The host assigns each guest a free color.
4. When 2–4 players are in the lobby, the host taps **Start game**.

No internet, account, app installation for guests, or second scan is needed. Share the QR code only with your players. It includes the room code when the room is locked.

### Playing from an iPhone or browser

Use the phone’s camera to open the QR link, even if you have never visited the website. If you already have [Pocket Ludo on Vercel](https://pocket-ludo.vercel.app/) open or cached, **Hotspot game** → **Scan to join** opens the same local game. A browser on its own can join a game. Hosting requires the Android app or PC launcher.

### Playing from the Android app

Tap **Scan to join** on the home screen or in **Nearby devices**. Allow camera access and point the camera at the host’s QR code. The app joins the room directly, including when a code is required. The scanner works offline.

Tap **Nearby devices** to join without scanning. The list updates automatically and shows each host’s name, local address, player count and whether the room requires a code. Select a host, choose a free color, enter the code if requested and tap **Join room**. Tap **Refresh** after switching networks.

## Playing the match

Tap the highlighted die on your turn. Roll a six to bring a pawn out and get all four pawns home to win. See the [full rules](mobile/README.md#rules).

**Keep the host app open.** Closing or refreshing a browser tab disconnects that player. If a player leaves during a match, the session ends and cannot be resumed.

## Can’t find a nearby game?

- Check that everyone is on the same network and that the host has opened the lobby.
- Allow local network access on each device. If you switched networks, reopen the lobby.
- If the hotspot blocks connections between devices, try another phone as host or switch to Wi-Fi.
- If the host shows several codes, scan the one for the shared network. Use the local HTTP link on a trusted network. If the host switches networks, reopen the lobby and scan the new code.

See the [network and device notes](mobile/README.md#host-on-a-pc-or-phone) for discovery limitations and port details.

## Playing on one screen

[Play Pocket Ludo on Vercel](https://pocket-ludo.vercel.app/) for **Single player** against a bot or **Local game** with 2–4 people and bots sharing one device.

To play offline on an iPhone, open the link in Safari, tap **Share** → **Add to Home Screen**, enable **Open as Web App** if offered, and tap **Add**. Launch it once while connected and let it finish loading before going offline. If iOS clears website data, reopen it while connected. See [Apple’s iPhone instructions](https://support.apple.com/guide/iphone/open-as-web-app-iphea86e5236/ios).

## Credits

[Yash Kumar Saini](https://github.com/yashksaini) created the [original Ludo game](https://github.com/yashksaini/Ludo) using HTML, CSS, and JavaScript.

[Natnael Ashenafi](https://github.com/Natnael9) developed **Pocket Ludo**, the Flutter adaptation for phones and browsers, adding bot opponents, saved player profiles, offline play, and nearby multiplayer.

## Build and deploy

The [Flutter project](mobile/) contains the phone and browser apps. Run `mobile/tool/build.sh` from the repository root to rebuild the web bundle and Android APK. Verify the static release with `node server/verify.cjs` using Node.js 22 or newer.

To deploy on Vercel, import the repository root with the **Other** preset. [vercel.json](vercel.json) verifies the bundle and serves `public/` over HTTPS. The static version requires no backend, database, or credentials.
