# Pocket Ludo

Natnael Ashenafi developed Pocket Ludo in Flutter, inspired by [Yash Kumar Saini’s Ludo project](https://github.com/yashksaini/Ludo) and Mini Militia’s offline multiplayer.

On the first launch your name is **Nobbie**. Edit it on the start screen and pick a preferred color. These choices are saved locally on this device or browser. Your color appears beside your name in the lobby and by the board during play.

## Playing offline

**Single player** pairs you with a bot. **Local game** lets 2–4 people and bots share one device. Both modes work without a network.

## Host on a PC or phone

Connect all devices to the same Wi-Fi network or phone hotspot. Internet access is optional.

* **PC** — With Dart installed, run `dart mobile/tool/serve.dart` from the project root. The launcher uses the included `public/` files. On the desktop website, select **Host game** → **Open PC launcher**, or go straight to [Pocket Ludo on this computer](http://127.0.0.1:41862/). Leave the terminal running during play. Press Ctrl+C to stop the launcher.
* **Phone** — Open the updated app.

1. Select **Host game**. Anyone on the network can join by default. Turn on **Require room code** to restrict access. Changes apply to new arrivals. The code is never broadcast.
2. Android guests can tap **Scan to join** on the home screen or in **Nearby devices**. Allow camera access and scan the lobby QR code to join inside Pocket Ludo. Guests without the app can scan with their phone camera and open the local link. This works offline, even without a previously installed or cached app. The guest automatically joins the room and gets a free color. To join without scanning, tap **Nearby devices** on Android or **Join game** on the PC launcher. Select the host, choose a free color, enter the code for a locked game and tap **Join room**. Android’s **Refresh** button restarts discovery.
3. When 2–4 players are connected, the host selects **Start game**.

The Android app and PC launcher discover local games. If the hotspot blocks discovery, allow local network access and check that devices can reach each other. Reopen the lobby after changing networks. The [Home Screen version](../README.md#join-with-one-scan-fully-offline) can scan the same QR code through **Hotspot game** → **Scan to join**. It can also play solo and shared-screen games. A web-only browser cannot host a local server.

Keep the host app open. The back arrow and Android Back ask before leaving a game or joined lobby. **Stay** keeps the match open. Closing a browser tab or refreshing it disconnects that player.

Allow local network access when prompted. Some phones disable broadcast discovery, especially on iOS. If the hotspot blocks local connections, try another phone as host or another Wi-Fi network. Use a trusted network. The host uses plain WebSockets on TCP 41862 and advertises the room via UDP 41862. Android uses a foreground service during nearby play. If a guest temporarily loses connection during a match, the game reserves their seat for two minutes and retries automatically. Stay in the same app or tab. The host must keep running. Leaving deliberately ends the match unless you are a guest who has already finished.

## Rules

Tap the highlighted die beside your corner to roll. Wait for the die to settle. Each move plays one hop per square before the next turn begins. Roll a six to bring a piece out. Tap a piece with a yellow ring to move it. Pieces shrink to share a square. If only one distinct move is legal, it plays automatically after the roll. Pieces on the same square or in the yard count as one option. Captured pawns slide backward along the track to their original yard slots. A six, capture or home finish grants another roll. Bringing all four pawns home locks in your place. Play continues until one player remains. In solo and nearby games, your yard and die start at the bottom right. Tap **Rotate board** beside the speaker in any game mode to turn your view 90° clockwise. Other devices keep their own view. Each new match starts with the default view. The speaker button mutes or unmutes wooden taps, home chimes and victory jingles. The setting is saved per device. Stars protect pieces from capture. A piece needs the exact roll to reach home. Bring all four home to win.

The host or local phone generates each roll using [Dart Random.secure](https://api.dart.dev/dart-math/Random/Random.secure.html) and [nextInt(6)](https://api.dart.dev/dart-math/Random/nextInt.html) plus one. Each face has the same probability. Consecutive repeats are allowed. The dice animation has no effect on the result.

## Development

Use Flutter with Dart 3.12 or later. Run these commands from this directory.

```sh
flutter pub get
flutter analyze
./tool/build.sh
flutter test --concurrency=1
flutter run
```

Run `./tool/build.sh` after changes to rebuild the browser client, package it for offline use and build the Android app. The generated files in `browser/` and `build/` are ignored by Git. A plain APK build without generating the browser files supports native clients only. Serve `../public/` for web play. It includes the guest scanner and offline cache configuration. The build also refreshes the static Home Screen client and its offline cache in `../public/`. Use Node.js 22 or newer for the server checks. Stop the launcher before running tests because the integration tests use its port.

The Android package is written to `build/app/outputs/flutter-apk/app-release.apk`. The Flutter template uses debug signing for local installation. Configure release signing before publishing. iOS builds require macOS and Xcode with a signing team.

## Test browser hotspot play

Build the guest bundle first and run `flutter test` in `mobile/`. For the end-to-end test, connect to a private Wi-Fi network, stop the PC launcher and run the following from the repository root with Chrome and Dart installed.

```sh
tools=$(mktemp -d)
npm install --prefix "$tools" playwright-core@1.56.1
NODE_PATH="$tools/node_modules" node mobile/tool/hotspot_smoke.cjs
```

Set `CHROME_EXECUTABLE` if Chrome is outside `/usr/bin/google-chrome`. The test checks the credits, opens the PC launcher from the desktop site, reloads the web scanner from its offline cache, supplies the lobby QR image through a simulated camera, and checks that the host’s roll reaches the guest. Test on physical devices too, since network permissions and hotspot isolation vary.

The static site bundles `jsqr@1.4.0` in `public/qr.js` for offline scanning. Its license is in `public/qr-licenses.txt`. The host renders QR codes with `qr_flutter`.
