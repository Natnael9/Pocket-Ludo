# Pocket Ludo

Play Ludo with **2–4 people on separate devices** over the same Wi-Fi network or phone hotspot. One phone or PC hosts the game. No internet connection is needed during play.

**[Download Pocket Ludo for Android (APK)](downloads/Pocket-Ludo.apk?raw=true)**

Open the APK on each Android phone to install Pocket Ludo. This test build uses the Android debug signing key.

## Play nearby in a browser

Open [Pocket Ludo on Vercel](https://pocket-ludo.vercel.app/) on each device while online. Let it finish loading and caching, then connect everyone to the same Wi-Fi or phone hotspot. Choose **Hotspot game** on each device.

1. One player taps **Host game** → **Invite player**.
2. A friend taps **Join game** → **Scan invite** and scans the host’s QR code.
3. The host taps **Scan reply** and scans the code on the friend’s screen.
4. Repeat with a fresh invite for each additional player. Once 2–4 players appear, the host taps **Start game**.

Use the scanner inside Pocket Ludo. If a camera is unavailable, open **Use text codes instead** on each device and exchange the invite and reply by copy and paste. Share codes only with the intended player. Both browsers must support WebRTC. Moves travel directly between devices without an online room server.

Keep every game tab open and in the foreground. If pairing fails, try a new invite or another Wi-Fi network that allows devices to communicate.

## Play nearby with the Android app or PC launcher

### 1. Connect your devices

Join the same Wi-Fi network, or turn on a phone hotspot and have everyone else connect to it. Allow local network access when prompted. Use a trusted network.

### 2. Host a game

Choose one device to host the match.

- **Phone** — Open the native Pocket Ludo app.
- **PC** — From the `mobile` directory, run `dart tool/serve.dart` and open [Pocket Ludo on this PC](http://127.0.0.1:41862/). If this is your first time running the launcher, run `./tool/build.sh` first. Keep the terminal open during play.

Choose your name and color, then select **Host game**. Leave **Require room code** on and share the six-digit code with your friends. You can turn it off if everyone on the network is welcome to join.

### 3. Join from another device

Open the native app or PC launcher and select **Join game**.

**Joining from a browser?** On Vercel, select **Hotspot game** → **Join an Android app or PC host**. Enter the guest address from the Android lobby or PC terminal. Tap **Open local game**, then **Join game** on the host’s page. This opens the local host over HTTP on port 41862. Only use it on a trusted network.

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
- Use QR pairing when everyone is in the browser. For an Android app or PC launcher host, use the guest address instead.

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
