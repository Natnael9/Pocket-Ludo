# Pocket Ludo

Pocket Ludo is a Flutter adaptation of [Yash Kumar Saini’s original Ludo game](https://github.com/yashksaini/Ludo).

## Playing offline

Install the app on each phone. **Single player** pairs you with one computer opponent. No network is needed.

For **Local game**, choose 2–4 players on one phone. Set each color to **Person** or **Bot**, with at least one person. Tap **Start game** and pass the phone when the next person’s color appears. Bots take their turns automatically.

For **hotspot multiplayer**, keep the app open on all phones during play.

1. Turn on a personal hotspot in the host phone’s Settings. Friends connect to that hotspot. Shared Wi-Fi also works. Internet access is optional.
2. On the hotspot phone select **Host game**. Share the six-digit room code with friends.
3. Friends select **Join game**, tap the detected host or enter its IPv4 address, then enter the room code. If multiple addresses appear, use the hotspot gateway address shown in the guest’s Wi-Fi details.
4. Start when 2–4 players have joined.

Allow local network access when prompted. Some phones disable broadcast discovery, especially on iOS. Manual entry works if the network permits connections between devices. If the hotspot blocks local connections, try another phone as host or another Wi-Fi network. Use a trusted network. The host uses plain WebSockets on TCP 41862 and advertises the room via UDP 41862. Leaving during a match ends the session. There is no reconnect or saved game.

## Rules

Tap the highlighted die beside your corner to roll. Wait for the die to settle. Each move plays one hop per square before the next turn begins. Roll a six to bring a piece out. Tap a piece with a yellow ring to move it. Pieces shrink to share a square. If only one distinct move is legal, it plays automatically after the roll. Pieces on the same square or in the yard count as one option. Captured pawns slide backward along the track to their original yard slots. A six, capture or home finish grants another roll. The fourth home finish wins immediately. Stars protect pieces from capture. A piece needs the exact roll to reach home. Bring all four home to win.

The host or local phone generates each roll using [Dart Random.secure](https://api.dart.dev/dart-math/Random/Random.secure.html) and [nextInt(6)](https://api.dart.dev/dart-math/Random/nextInt.html) plus one. Each face has the same probability. Consecutive repeats are allowed. The dice animation has no effect on the result.

## Development

Use Flutter with Dart 3.12 or later. Run these commands from this directory.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --release
```

The Android package is written to `build/app/outputs/flutter-apk/app-release.apk`. The Flutter template uses debug signing for local installation. Configure release signing before publishing. iOS builds require macOS and Xcode with a signing team.
