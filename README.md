# Pocket Ludo

Play Ludo with **2–4 people on separate devices** over the same Wi-Fi network or phone hotspot. One phone or PC hosts the game. No internet connection is needed during play.

**[Download Pocket Ludo v1.3.0 for Android (APK)](downloads/Pocket-Ludo.apk?raw=true)**

Only the host needs the Android app or PC launcher. This APK uses the Android debug signing key.

## Join with one scan, fully offline

1. Turn on a phone hotspot or use a shared Wi-Fi network. Connect every player to it. If the phone says there’s no internet, stay connected.
2. On Android, open Pocket Ludo and tap **Host game**. On a PC, click **Host game** on the desktop website. Start the [PC launcher](mobile/README.md#host-on-a-pc-or-phone), click **Open PC launcher**, then choose **Host game** in the local window.
3. Each guest scans the lobby QR code **once**. In the Android app, tap **Scan to join**. Guests without the app can use their phone camera and open the local link. The host assigns each guest a free color.
4. When 2–4 players are in the lobby, the host taps **Start game**.

No internet, account, app installation for guests, or second scan is needed. Rooms are open to everyone on your Wi-Fi or hotspot by default. Turn on **Require room code** to restrict new guests. The QR code includes the room code, so share it only with your players.

### Playing from an iPhone or browser

Use the phone’s camera to open the QR link, even if you have never visited the website. If you already have [Pocket Ludo on Vercel](https://pocket-ludo.vercel.app/) open or cached, **Hotspot game** → **Scan to join** opens the same local game. A browser on its own can join a game. Hosting requires the Android app or PC launcher.

### Playing from the Android app

Tap **Scan to join** on the home screen or in **Nearby devices**. Allow camera access and point the camera at the host’s QR code. The app joins the room directly, including when a code is required. The scanner works offline.

Tap **Nearby devices** to join without scanning. The list updates automatically and shows each host’s name, local address, player count and whether the room requires a code. Select a host, choose a free color, enter the code if requested and tap **Join room**. Tap **Refresh** after switching networks.

## Playing the match

Tap the highlighted die on your turn. Roll a six to bring a pawn out and get all four pawns home to win. See the [full rules](mobile/README.md#rules).

First place stays on screen while the remaining players compete for second and third. The last player takes the remaining place automatically. In solo and nearby games, your yard and die start at the bottom right. Tap **Rotate board** beside the speaker in any game mode to turn your view 90° clockwise. Other devices keep their own view. Each new match starts with the default view.

Each hop makes a wooden tap. Reaching home plays a short chime, and finishing all four pieces plays a victory jingle. Use the speaker button to mute or unmute these sounds.

**Keep the host running.** Android keeps nearby play active while you switch apps. During a match, guests have two minutes to reconnect automatically after a temporary connection loss. Keep the same app or browser tab open. Force-closing the app or reloading the tab loses the session. A guest who has finished can leave without ending the match.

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

[Natnael Ashenafi](https://github.com/Natnael9) developed **Pocket Ludo** in Flutter for phones and browsers, drawing inspiration from [Yash Kumar Saini’s Ludo project](https://github.com/yashksaini/Ludo) and Mini Militia’s offline multiplayer.

## Build and deploy

The [Flutter project](mobile/) contains the phone and browser apps. Run `mobile/tool/build.sh` from the repository root to rebuild the web bundle and Android APK. Verify the static release with `node server/verify.cjs` using Node.js 22 or newer.

To deploy on Vercel, import the repository root with the **Other** preset. [vercel.json](vercel.json) verifies the bundle and serves `public/` over HTTPS. The static version requires no backend, database, or credentials.
