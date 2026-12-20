# Pocket Ludo

Pocket Ludo is a Flutter adaptation of [Yash Kumar Saini’s original Ludo game](https://github.com/yashksaini/Ludo).

## Playing offline

**Single player** pairs you with a bot. **Local game** lets 2–4 people and bots share one device. Both modes work without a network.

## Host on a PC or phone

Connect all devices to the same Wi-Fi network or phone hotspot. Internet access is optional.

* **PC** — From the `mobile` directory, run `dart tool/serve.dart` and open [Pocket Ludo on this computer](http://127.0.0.1:41862/). Leave the server running during play. The first build requires `./tool/build.sh` to generate the browser client. Press Ctrl+C to stop the launcher.
* **Phone** — Open the updated app.

1. Select **Host game**. Leave **Require room code** on to protect the room, or turn it off for one-tap joining on a trusted network. Changes apply to new arrivals. The code is never broadcast.
2. On another device, open **Join game** in the updated app or PC launcher. Nearby games appear automatically. Tap an open room to join immediately, or select a locked room and enter the six-digit code.
3. A guest without the app can open the exact HTTP address shown in the lobby, such as `http://192.168.43.1:41862/`. Select **Join game**. The browser lists the room served by that host. Only the computer running the launcher can control its PC host.
4. When 2–4 players are connected, the host selects **Start game**.

If discovery is blocked, choose **Enter host IP manually** and use the IPv4 address in the host lobby. Leave the code blank for an open room. A phone cannot use the computer's loopback address (127.0.0.1). Use the Wi-Fi address instead. Check that both devices are on the same network and local clients can reach each other. If the network changes, reopen the lobby.

Keep the host app open. The back arrow and Android Back ask before leaving a game or joined lobby. **Stay** keeps the match open. Closing a browser tab or refreshing it disconnects that player.

Allow local network access when prompted. Some phones disable broadcast discovery, especially on iOS. Manual entry works if the network permits connections between devices. If the hotspot blocks local connections, try another phone as host or another Wi-Fi network. Use a trusted network. The host uses plain WebSockets on TCP 41862 and advertises the room via UDP 41862. Leaving during a match ends the session. There is no reconnect or saved game.

## Rules

Tap the highlighted die beside your corner to roll. Wait for the die to settle. Each move plays one hop per square before the next turn begins. Roll a six to bring a piece out. Tap a piece with a yellow ring to move it. Pieces shrink to share a square. If only one distinct move is legal, it plays automatically after the roll. Pieces on the same square or in the yard count as one option. Captured pawns slide backward along the track to their original yard slots. A six, capture or home finish grants another roll. The fourth home finish wins immediately. Stars protect pieces from capture. A piece needs the exact roll to reach home. Bring all four home to win.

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

Run `./tool/build.sh` after changes to rebuild the browser client, package it for offline use and build the Android app. The generated files in `browser/` and `build/` are ignored by Git. A plain APK build without generating the browser files supports native clients only. The web output in `build/web/` can also be served as static files for solo and local games. For multiplayer, run the PC launcher or host from a phone. Stop the launcher before running tests because the integration tests use its port.

The Android package is written to `build/app/outputs/flutter-apk/app-release.apk`. The Flutter template uses debug signing for local installation. Configure release signing before publishing. iOS builds require macOS and Xcode with a signing team.
