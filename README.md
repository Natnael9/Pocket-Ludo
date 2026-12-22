# Pocket Ludo

Play Ludo with **2–4 people on separate devices** over the same Wi-Fi network or phone hotspot. One phone or PC hosts the game. No internet connection is needed during play.

**[Download Pocket Ludo for Android (APK)](downloads/Pocket-Ludo.apk?raw=true)**

Open the APK on each Android phone to install Pocket Ludo. This test build uses the Android debug signing key.

## Play nearby

### 1. Connect your devices

Join the same Wi-Fi network, or turn on a phone hotspot and have everyone else connect to it. Allow local network access when prompted. Use a trusted network.

### 2. Host a game

Choose one device to host the match.

- **Phone** — Open the native Pocket Ludo app.
- **PC** — From the `mobile` directory, run `dart tool/serve.dart` and open [Pocket Ludo on this PC](http://127.0.0.1:41862/). If this is your first time running the launcher, run `./tool/build.sh` first. Keep the terminal open during play.

Choose your name and color, then select **Host game**. Leave **Require room code** on and share the six-digit code with your friends. You can turn it off if everyone on the network is welcome to join.

### 3. Join from another device

Open the native app or PC launcher and select **Join game**. If a PC is hosting, guests can also open the **Guest address** printed in the host’s terminal in their browser and select **Join game**.

1. Select the host’s game from the nearby list.
2. Pick an available color and enter the room code if prompted.
3. Tap **Join room**.

### 4. Start the match

Once 2–4 players appear in the lobby, the host selects **Start game**. Tap the highlighted die on your turn. Roll a six to bring a pawn out and get all four pawns home to win. See the [full rules](mobile/README.md#rules).

**Keep the host app open.** Closing or refreshing a browser tab disconnects that player. If a player leaves during a match, the session ends and cannot be resumed.

## Can’t find a nearby game?

- Check that everyone is on the same network and that the host has opened the lobby.
- Allow local network access on each device. If you switched networks, reopen the lobby.
- If the hotspot blocks connections between devices, try another phone as host or switch to Wi-Fi.
- If you opened the Vercel site, switch to the native app, PC launcher, or the PC host’s guest address for nearby play.

See the [network and device notes](mobile/README.md#host-on-a-pc-or-phone) for discovery limitations and port details.

## Playing on one screen

[Play Pocket Ludo on Vercel](https://pocket-ludo.vercel.app/) for **Single player** against a bot or **Local game** with 2–4 people and bots sharing one device. The Vercel version supports these two modes only.

To play offline on an iPhone, open the link in Safari, tap **Share** → **Add to Home Screen**, enable **Open as Web App** if offered, and tap **Add**. Launch it once while connected and let it finish loading before going offline. If iOS clears website data, reopen it while connected. See [Apple’s iPhone instructions](https://support.apple.com/guide/iphone/open-as-web-app-iphea86e5236/ios).

## Credits

[Yash Kumar Saini](https://github.com/yashksaini) created the [original Ludo game](https://github.com/yashksaini/Ludo) using HTML, CSS, and JavaScript.

[Natnael Ashenafi](https://github.com/Natnael9) developed **Pocket Ludo**, the Flutter adaptation for phones and browsers, adding bot opponents, saved player profiles, offline play, and nearby multiplayer.

## Build and deploy

The [Flutter project](mobile/) contains the phone and browser apps. Run `mobile/tool/build.sh` from the repository root to rebuild the web bundle and Android APK. Verify the static release with `node server/verify.cjs` using Node.js 22 or newer.

To deploy on Vercel, import the repository root with the **Other** preset. [vercel.json](vercel.json) verifies the bundle and serves `public/` over HTTPS. The static version requires no backend, database, or credentials.
