import 'dart:math';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel, PlatformException;
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:pocket_ludo/profile.dart';
import 'board.dart';
import 'profile_native.dart'
    if (dart.library.js_interop) 'profile_web.dart'
    as device;
import 'game.dart';
import 'room.dart';
import 'hotspot.dart';

bool get androidDiscovery =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

bool get desktopBrowser =>
    kIsWeb &&
    switch (defaultTargetPlatform) {
      TargetPlatform.linux ||
      TargetPlatform.macOS ||
      TargetPlatform.windows => true,
      _ => false,
    };

bool muted = false;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Profile? prefs;
  try {
    prefs = await Profile.load();
    muted = await device.read('mute') == 'yes';
  } catch (_) {
    /* Storage can be disabled by the browser. */
  }
  runApp(PocketLudo(prefs: prefs));
}

Widget colorChoices(int selected, List<int> taken, ValueChanged<int> choose) =>
    Wrap(
      spacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (int i = 0; i < 4; i++)
          Semantics(
            label: names[i],
            selected: selected == i,
            button: true,
            enabled: !taken.contains(i),
            child: IconButton(
              key: ValueKey('color-$i'),
              tooltip: taken.contains(i) ? '${names[i]} is taken' : names[i],
              onPressed: taken.contains(i) ? null : () => choose(i),
              icon: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors[i].withAlpha(taken.contains(i) ? 60 : 255),
                  border: selected == i
                      ? Border.all(width: 2, color: ink)
                      : null,
                ),
                child: Icon(
                  taken.contains(i)
                      ? Icons.close
                      : selected == i
                      ? Icons.check
                      : null,
                  color: taken.contains(i) ? ink : Colors.white,
                  size: 21,
                ),
              ),
            ),
          ),
      ],
    );

class PocketLudo extends StatelessWidget {
  const PocketLudo({super.key, this.prefs});
  final Profile? prefs;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Pocket Ludo',
    theme: ThemeData(
      scaffoldBackgroundColor: const Color(0xfff6f5ef),
      colorScheme: ColorScheme.fromSeed(seedColor: ink, primary: ink),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(240, 54),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
    ),
    home: Home(prefs: prefs),
  );
}

Widget title(String text, [Color color = ink]) => Text(
  text,
  textAlign: TextAlign.center,
  style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.w900),
);
const gap = SizedBox(height: 16);

class Home extends StatefulWidget {
  const Home({super.key, this.prefs});
  final Profile? prefs;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late final nickname = TextEditingController(
    text: playerName(widget.prefs?.name),
  );
  late int selected = (widget.prefs?.color ?? 0) % 4;
  String? invalid;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    if (inviteToken(initialInvite, Uri.base.port) == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MatchPage(
            'lanInvite',
            name: playerName(nickname.text),
            preferred: selected,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    nickname.dispose();
    super.dispose();
  }

  void save(String value) {
    final clean = playerName(value);
    final ok = clean == value.trim().replaceAll(RegExp(r'\s+'), ' ');
    setState(
      () =>
          invalid = ok ? null : 'Use a name with up to 20 letters or numbers.',
    );
    if (ok) widget.prefs?.saveName(clean);
  }

  Future<void> showPcLauncher() => showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Host on this PC'),
      content: const SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'The PC launcher connects players on your Wi-Fi or hotspot. If it’s already running, open it below.',
            ),
            gap,
            Text(
              'To start it, run this command from the Pocket Ludo project folder with Dart installed.',
            ),
            gap,
            SelectableText(
              'dart mobile/tool/serve.dart',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            gap,
            Text(
              'Keep the terminal open. In the launcher, select Host game to show your QR code.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => openPcLauncher(port),
          child: const Text('Open PC launcher'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    Widget option(String label, IconData icon, String mode) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: FilledButton.icon(
        onPressed: invalid != null
            ? null
            : mode == 'launcher'
            ? showPcLauncher
            : () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MatchPage(
                    mode,
                    name: playerName(nickname.text),
                    preferred: selected,
                  ),
                ),
              ),
        icon: Icon(icon),
        label: Text(label),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Text(
                  'P O C K E T',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: ink,
                    letterSpacing: 3,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < 4; i++)
                      Text(
                        'LUDO'[i],
                        style: TextStyle(
                          fontSize: 80,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          color: colors[i],
                        ),
                      ),
                  ],
                ),
                gap,
                SizedBox(
                  width: 260,
                  child: TextField(
                    key: const ValueKey('nickname'),
                    controller: nickname,
                    onChanged: save,
                    textAlign: TextAlign.center,
                    maxLength: 20,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Your name',
                      errorText: invalid,
                      counterText: '',
                      suffixIcon: const Icon(Icons.edit_outlined),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                gap,
                Text(
                  'Your color · ${names[selected]}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                colorChoices(selected, [], (color) {
                  setState(() => selected = color);
                  widget.prefs?.saveColor(color);
                }),
                gap,
                option('Single player', Icons.smart_toy_outlined, 'solo'),
                option('Local game', Icons.people_alt_outlined, 'local'),
                const SizedBox(height: 8),
                const Text('Share one screen with friends and bots.'),
                if (kIsWeb && Uri.base.port != port) ...[
                  if (desktopBrowser)
                    option('Host game', Icons.wifi_tethering, 'launcher'),
                  option(
                    desktopBrowser ? 'Join game' : 'Hotspot game',
                    Icons.wifi,
                    'hotspot',
                  ),
                  const SizedBox(height: 8),
                  const Text('Play on separate devices over Wi-Fi.'),
                ] else ...[
                  gap,
                  gap,
                  const Text(
                    'MULTIPLAYER',
                    style: TextStyle(
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!kIsWeb || pcHost)
                    option('Host game', Icons.wifi_tethering, 'host')
                  else if (desktopBrowser)
                    option('Host game', Icons.wifi_tethering, 'launcher'),
                  if (androidDiscovery) ...[
                    option('Nearby devices', Icons.devices, 'join'),
                    option('Scan to join', Icons.qr_code_scanner, 'scan'),
                  ] else
                    option('Join game', Icons.group_outlined, 'join'),
                ],
                gap,
                const Text(
                  'Developed by Natnael Ashenafi\n'
                  'Inspired by Yash Kumar Saini’s Ludo project\n'
                  'and Mini Militia’s offline multiplayer.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ink, fontSize: 13, height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MatchPage extends StatefulWidget {
  final String mode;
  final String name;
  final int preferred;
  const MatchPage(
    this.mode, {
    super.key,
    required this.name,
    required this.preferred,
  });
  @override
  State<MatchPage> createState() => _MatchState();
}

class _MatchState extends State<MatchPage> with SingleTickerProviderStateMixin {
  int players = 2;
  int boardRotation = 0;
  final roles = [false, false, true, true];
  final pending = <Packet>[];
  Packet? shown;
  late final AnimationController animation;

  bool keepingAlive = false;
  void keepAlive(bool value) {
    if (!androidDiscovery || value == keepingAlive) return;
    keepingAlive = value;
    device.background(value);
  }

  BoardMotion? movement;
  int sounded = 0;

  void playLanding() {
    final move = movement;
    if (move == null || pending.isEmpty) return;
    final landed = move.landedAt(animation.value);
    if (landed <= sounded) return;
    sounded = landed;
    if (muted ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    final placed = (pending.first['places'] as List? ?? []).contains(
      shown!['turn'],
    );
    device.sound(move.landingSound(landed, placed));
  }

  void animateNext() {
    sounded = 0;
    movement = BoardMotion.between(shown!, pending.first, 0);
    animation.duration = movement!.duration;
    animation.forward(from: 0);
  }

  late final room = Room(name: widget.name, preferred: widget.preferred);
  final pin = TextEditingController();
  String? selectedRoom;
  bool ready = false, busy = false;
  String? warning;
  @override
  void initState() {
    super.initState();
    animation = AnimationController(vsync: this)
      ..addListener(playLanding)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            movement = null;
            shown = pending.removeAt(0);
          });
          if (pending.isNotEmpty) animateNext();
        }
      });
    room.addListener(refresh);
    if (widget.mode == 'solo') {
      room.single();
    } else if (widget.mode == 'lanInvite') {
      joinInvite();
    } else if (widget.mode == 'host') {
      host();
    } else if (joining) {
      room.scan();
      if (widget.mode == 'scan') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) scanAndroidRoom();
        });
      }
    }
  }

  void refresh() {
    if (!mounted) return;
    if (selectedRoom != null &&
        !busy &&
        !room.nearby.containsKey(selectedRoom)) {
      selectedRoom = null;
      pin.clear();
      warning = 'That game is no longer available.';
    }
    final next = room.state;
    keepAlive(
      !room.offline &&
          room.error == null &&
          room.labels.isNotEmpty &&
          next?['finished'] != true,
    );
    if (next != null) {
      final previous = pending.isEmpty ? shown : pending.last;
      if (previous == null) {
        shown = next;
      } else if (next['version'] > previous['version'] + 1 ||
          pending.length > 5) {
        animation.stop();
        pending.clear();
        shown = next;
      } else if (next['version'] > previous['version']) {
        pending.add(next);
        if (pending.length == 1) animateNext();
      }
    }
    setState(() {});
  }

  Future<void> joinInvite() async {
    final token = inviteToken(initialInvite, Uri.base.port)!;
    // The server assigns an available color, even on a guest's first visit.
    room.preferred = null;
    try {
      await room.join(Uri.base.host, token == 'open' ? '' : token);
      ready = true;
    } catch (_) {
      room.error = 'This invite is unavailable. Scan the current host code.';
    }
    refresh();
  }

  Future<void> host() async {
    try {
      await room.host();
      ready = true;
    } catch (_) {
      room.error = 'Unable to host a game right now. Please try again.';
    }
    refresh();
  }

  bool get joining => widget.mode == 'join' || widget.mode == 'scan';

  Future<void> scanAndroidRoom() async {
    if (busy || !androidDiscovery) return;
    setState(() {
      busy = true;
      warning = null;
      selectedRoom = null;
      pin.clear();
    });
    final preferred = room.preferred;
    try {
      const scanner = MethodChannel('pocket_ludo/qr');
      final raw = await scanner.invokeMethod<String>('scan');
      if (!mounted || raw == null) return;
      final invite = parseRoomQr(raw);
      if (invite == null) {
        warning = 'Scan the QR code displayed in a Pocket Ludo lobby.';
        return;
      }
      // The host assigns a free color even if our preferred color is taken.
      room.preferred = null;
      await room.join(invite.address, invite.pin);
      ready = true;
    } on PlatformException catch (e) {
      warning = e.code == 'permission'
          ? 'Allow camera access in Android settings or choose a nearby device.'
          : 'Camera unavailable. Choose a nearby device instead.';
    } catch (_) {
      warning =
          'Could not join. Check the hotspot and scan the current room code.';
    } finally {
      if (!ready) room.preferred = preferred;
      busy = false;
      refresh();
    }
  }

  Future<void> connect() async {
    setState(() {
      busy = true;
      warning = null;
    });
    try {
      final key = selectedRoom!;
      await room.join(
        key,
        room.nearby[key]?.locked == true ? pin.text.trim() : '',
      );
      ready = true;
    } catch (_) {
      warning =
          'Could not join. Check the color and room code, then try again.';
    }
    busy = false;
    refresh();
  }

  @override
  void dispose() {
    keepAlive(false);
    device.sound('');
    animation.dispose();
    room.dispose();

    pin.dispose();
    super.dispose();
  }

  List<Widget> joinLobby() {
    final listing = room.nearby[selectedRoom];
    final unavailable = listing?.taken.contains(room.preferred) ?? false;
    return [
      if (androidDiscovery) ...[
        title('Nearby devices'),
        gap,
        const Text(
          'Connect to the same Wi-Fi or hotspot. Scan the host’s QR code or select their device below.',
          textAlign: TextAlign.center,
        ),
        gap,
        FilledButton.icon(
          onPressed: busy ? null : scanAndroidRoom,
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Scan to join'),
        ),
        if (busy && selectedRoom == null) const Text('Joining…'),
        if (warning != null && selectedRoom == null)
          Text(
            warning!,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.first),
          ),
        TextButton.icon(
          onPressed: busy
              ? null
              : () {
                  setState(() {
                    selectedRoom = null;
                    warning = null;
                    pin.clear();
                    room.scan();
                  });
                },
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh'),
        ),
      ] else
        title('Available games'),
      gap,
      if (room.discoveryFailed)
        const Text(
          'Could not listen for nearby games. Check local network access and try again.',
          textAlign: TextAlign.center,
        )
      else if (room.nearby.isEmpty) ...[
        const LinearProgressIndicator(),
        gap,
        const Text('Looking for nearby games…'),
      ],
      for (final entry in room.nearby.entries)
        Card(
          child: ListTile(
            selected: entry.key == selectedRoom,
            leading: Icon(
              entry.value.locked ? Icons.lock_outline : Icons.lock_open,
            ),
            title: Text("${entry.value.name}’s game"),
            subtitle: Text(
              [
                if (androidDiscovery) entry.key,
                entry.value.locked ? 'Code required' : 'Open game',
              ].join(' · '),
            ),
            trailing: Text('${entry.value.taken.length}/4'),
            onTap: busy
                ? null
                : () {
                    selectedRoom = entry.key;
                    pin.clear();
                    final free = [
                      for (int i = 0; i < 4; i++)
                        if (!entry.value.taken.contains(i)) i,
                    ];
                    if (!free.contains(room.preferred)) {
                      room.preferred = free.firstOrNull;
                    }
                    setState(() => warning = null);
                  },
          ),
        ),
      if (listing != null) ...[
        gap,
        Text(unavailable ? 'Choose another color' : 'Choose your color'),
        colorChoices(
          room.preferred ?? -1,
          listing.taken,
          (c) => setState(() => room.preferred = c),
        ),
        if (listing.locked)
          TextField(
            controller: pin,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'Room code',
              counterText: '',
            ),
          ),
        gap,
        FilledButton(
          onPressed: busy || unavailable || room.preferred == null
              ? null
              : connect,
          child: Text(busy ? 'Joining…' : 'Join room'),
        ),
      ],
      if (warning != null && (!androidDiscovery || selectedRoom != null))
        Text(warning!, style: TextStyle(color: colors.first)),
    ];
  }

  Widget roster() => Column(
    children: [
      for (int i = 0; i < room.labels.length; i++)
        ListTile(
          leading: Icon(Icons.circle, color: colors[room.seatColors[i]]),
          title: Text(room.labels[i]),
          subtitle: Text(names[room.seatColors[i]]),
          trailing: Text(
            i == room.seat
                ? 'You'
                : i == 0
                ? 'Host'
                : '',
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final error = room.error;
    final hosting = widget.mode == 'host';
    final inSession =
        error == null && (shown != null ? shown!['finished'] != true : ready);
    return PopScope<void>(
      canPop: !inSession,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || !inSession || ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
        final leave = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: Text(shown == null ? 'Leave room?' : 'Leave game?'),
            content: Text(
              room.offline
                  ? 'Your progress in this game will be lost.'
                  : !hosting &&
                        (shown?['places'] as List? ?? []).contains(room.seat)
                  ? 'Your place is saved. The other players can continue.'
                  : hosting || shown != null
                  ? 'Leaving will end this session for everyone.'
                  : 'You will leave the waiting room.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Stay'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Leave'),
              ),
            ],
          ),
        );
        if (leave == true && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [
            if (shown != null && error == null)
              IconButton(
                tooltip: 'Rotate board',
                icon: const Icon(Icons.rotate_right),
                onPressed: () =>
                    setState(() => boardRotation = (boardRotation + 1) % 4),
              ),
            IconButton(
              tooltip: muted ? 'Unmute sound' : 'Mute sound',
              icon: Icon(muted ? Icons.volume_off : Icons.volume_up),
              onPressed: () {
                setState(() => muted = !muted);
                if (muted) device.sound('');
                device.write('mute', muted ? 'yes' : 'no').catchError((_) {});
              },
            ),
          ],
          backgroundColor: Colors.transparent,
          title: Text(
            room.solo
                ? 'Single player'
                : widget.mode == 'local'
                ? 'Local game'
                : 'Multiplayer',
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: shown == null ? 520 : 1400,
                ),
                child: Column(
                  children: [
                    if (error != null) ...[
                      title('Match ended'),
                      gap,
                      Text(error),
                      gap,
                      menu(),
                    ] else if (shown != null)
                      ...game(shown!)
                    else if (widget.mode == 'local')
                      ...localSetup()
                    else if (joining && !ready)
                      ...joinLobby()
                    else if (widget.mode == 'hotspot')
                      ...hotspotSetup()
                    else if (!ready) ...[
                      const CircularProgressIndicator(),
                    ] else ...[
                      title(
                        room.labels.isEmpty
                            ? 'Waiting room'
                            : "${room.labels.first}’s game",
                      ),
                      gap,
                      if (widget.mode == 'host') ...[
                        SwitchListTile(
                          title: const Text('Require room code'),
                          subtitle: Text(
                            room.locked
                                ? 'Scanning the QR code includes the room code.'
                                : 'Anyone on this Wi-Fi or hotspot can join.',
                          ),
                          value: room.locked,
                          onChanged: room.setLocked,
                        ),
                        if (room.locked) title(room.code),
                        if (room.count < 4 &&
                            room.addresses.every((ip) => guestUrl(ip) == null))
                          const Text(
                            'Connect to Wi-Fi or turn on your hotspot, then reopen the room to get a QR code.',
                            textAlign: TextAlign.center,
                          ),
                        if (room.count < 4 && room.code.isNotEmpty)
                          for (final ip in room.addresses)
                            if (guestUrl(ip) != null)
                              Column(
                                children: [
                                  QrImageView(
                                    data:
                                        "${guestUrl(ip)}#join=${room.locked ? room.code : 'open'}",
                                    backgroundColor: Colors.white,
                                    size: 190,
                                    semanticsLabel: 'Scan to join on $ip',
                                  ),
                                  Text('Scan with your phone camera · $ip'),
                                ],
                              ),
                        gap,
                      ],
                      roster(),
                      Text('${room.count} of 4 players connected'),
                      gap,
                      if (hosting)
                        FilledButton(
                          onPressed: room.count >= 2 ? room.start : null,
                          child: const Text('Start game'),
                        )
                      else
                        const Text('Waiting for the host to start…'),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget menu() => FilledButton(
    onPressed: () => Navigator.pop(context),
    child: const Text('Main menu'),
  );

  List<Widget> hotspotSetup() => [
    title('Join a hotspot game'),
    gap,
    const Text(
      'One player opens Host game in the Android app or PC launcher. Connect to their Wi-Fi or hotspot, then scan the QR code in their lobby.',
      textAlign: TextAlign.center,
    ),
    gap,
    FilledButton.icon(
      icon: const Icon(Icons.qr_code_scanner),
      label: const Text('Scan to join'),
      onPressed: () => scanInvite(),
    ),
    gap,
    const Text(
      'You can also use your phone camera. The game opens directly from the host without internet.',
      textAlign: TextAlign.center,
    ),
  ];

  List<Widget> localSetup() {
    final seats = roles.take(players).toList();
    final hasHuman = seats.contains(false);
    return [
      title('Share this screen'),
      gap,
      const Text('Number of players'),
      gap,
      SegmentedButton<int>(
        segments: [
          for (int i = 2; i <= 4; i++)
            ButtonSegment(value: i, label: Text('$i')),
        ],
        selected: {players},
        showSelectedIcon: false,
        onSelectionChanged: (value) => setState(() => players = value.first),
      ),
      gap,
      for (int i = 0; i < players; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Icon(
                Icons.circle,
                color: colors[(widget.preferred + colorOf(i, players)) % 4],
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  names[(widget.preferred + colorOf(i, players)) % 4],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Person')),
                  ButtonSegment(value: true, label: Text('Bot')),
                ],
                selected: {roles[i]},
                showSelectedIcon: false,
                onSelectionChanged: (value) =>
                    setState(() => roles[i] = value.first),
              ),
            ],
          ),
        ),
      gap,
      if (!hasHuman) const Text('Choose at least one person.'),
      FilledButton(
        onPressed: hasHuman ? () => room.local(seats) : null,
        child: const Text('Start game'),
      ),
    ];
  }

  List<Widget> game(Packet g) {
    final int turn = g['turn'], die = g['roll'];
    final places = List<int>.from(g['places'] ?? []);
    final done = g['finished'] ?? (g['winner'] >= 0);
    final pieces = g['pieces'] as List;
    final local = widget.mode == 'local';
    final mine = local ? !room.bots[turn] : turn == room.seat;
    final next = pending.firstOrNull;
    final moving = next != null;
    final automatic = g['forced'] != null;
    final rolling = moving && die == 0;
    final palette = List<int>.from(
      g['colors'] ??
          List.generate(pieces.length, (i) => colorOf(i, pieces.length)),
    );
    final c = palette[turn], me = palette[room.seat];
    final current = room.labels.length > turn ? room.labels[turn] : names[c];
    final cue = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, color: colors[me], size: 15),
        const SizedBox(width: 6),
        Text(
          'You · ${names[me]}',
          style: const TextStyle(fontWeight: FontWeight.bold, color: ink),
        ),
      ],
    );
    final screen = MediaQuery.sizeOf(context);
    final wide = kIsWeb && screen.width >= 900 && screen.width > screen.height;
    final width = wide
        ? min(1040.0, min(screen.width - 350, max(350.0, screen.height - 98)))
        : min(720.0, min(screen.width - 24, max(270.0, screen.height - 286)));
    String label(int seat) {
      final color = names[palette[seat]];
      return local
          ? '$color${room.bots[seat] ? " bot" : ""}'
          : '${room.labels[seat]} ($color)';
    }

    final status = <Widget>[
      if (room.reconnecting)
        const Text('Reconnecting…')
      else if (room.away.isNotEmpty)
        Text('Waiting for ${room.away.join(", ")} to reconnect'),
      if (places.isNotEmpty)
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            for (int i = 0; i < places.length; i++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    i == 0 ? Icons.emoji_events : Icons.circle,
                    size: i == 0 ? 20 : 12,
                    color: colors[palette[places[i]]],
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '${ordinals[i]} · ${label(places[i])}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
          ],
        ),
      title(
        done
            ? 'Final standings'
            : local
            ? "${names[c]}${mine ? '' : ' bot'}’s turn"
            : mine
            ? 'Your turn'
            : '$current’s turn',
        colors[c],
      ),
      if (!local) cue,
      Text(g['event']),
    ];
    final board = AnimatedBuilder(
      animation: animation,
      builder: (_, _) => PlayBoard(
        motion: moving ? BoardMotion.between(g, next, animation.value) : null,
        bots: room.bots,
        labels: room.labels,
        seatColors: palette,
        mySeat: local ? null : room.seat,
        rotation: boardRotation,
        width: width,
        wide: wide,
        pieces: pieces,
        faces: (rolling ? next : g)['faces'] ?? const [0, 0, 0, 0],
        active: !done ? turn : -1,
        die: moving ? 0 : die,
        onPlay: !moving && !automatic && mine && !done && !room.reconnecting
            ? room.play
            : null,
      ),
    );
    if (wide) {
      return [
        Stack(
          alignment: Alignment.center,
          children: [
            board,
            Positioned(
              left: 0,
              child: SizedBox(
                width: 146,
                child: Column(
                  children: [
                    ...status,
                    if (done) ...[gap, menu()],
                  ],
                ),
              ),
            ),
          ],
        ),
      ];
    }
    return [
      ...status,
      gap,
      board,
      if (done) ...[gap, menu()],
    ];
  }
}
