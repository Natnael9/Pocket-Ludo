import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'board.dart';
import 'game.dart';
import 'room.dart';

void main() => runApp(const PocketLudo());

class PocketLudo extends StatelessWidget {
  const PocketLudo({super.key});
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
    home: const Home(),
  );
}

Widget title(String text, [Color color = ink]) => Text(
  text,
  textAlign: TextAlign.center,
  style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.w900),
);
const gap = SizedBox(height: 16);

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    Widget option(String label, IconData icon, String mode) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: FilledButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MatchPage(mode)),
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
                const Text('Four pieces. One race home.'),
                gap,
                option('Single player', Icons.smart_toy_outlined, 'solo'),
                option('Local game', Icons.people_alt_outlined, 'local'),
                const SizedBox(height: 8),
                const Text('Share one phone with friends and bots.'),
                gap,
                gap,
                const Text(
                  'MULTIPLAYER',
                  style: TextStyle(
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                option('Host game', Icons.wifi_tethering, 'host'),
                option('Join game', Icons.group_outlined, 'join'),
                gap,
                const Text(
                  '2–4 phones on one hotspot or Wi-Fi.\nNo internet needed.',
                  textAlign: TextAlign.center,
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
  const MatchPage(this.mode, {super.key});
  @override
  State<MatchPage> createState() => _MatchState();
}

class _MatchState extends State<MatchPage> with SingleTickerProviderStateMixin {
  int players = 2;
  final roles = [false, false, true, true];
  final pending = <Packet>[];
  Packet? shown;
  late final AnimationController animation = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          shown = pending.removeAt(0);
        });
        if (pending.isNotEmpty) animateNext();
      }
    });

  void animateNext() {
    animation.duration = BoardMotion.between(shown!, pending.first, 0).duration;
    animation.forward(from: 0);
  }

  final room = Room();
  final ip = TextEditingController(), pin = TextEditingController();
  final nearby = <String>{};
  RawDatagramSocket? scanner;
  bool ready = false, busy = false;
  String? warning;
  @override
  void initState() {
    super.initState();
    room.addListener(refresh);
    if (widget.mode == 'solo') {
      room.single();
    } else if (widget.mode == 'host') {
      host();
    } else if (widget.mode == 'join') {
      scan();
    }
  }

  void refresh() {
    if (!mounted) return;
    final next = room.state;
    if (next != null) {
      final previous = pending.isEmpty ? shown : pending.last;
      if (previous == null) {
        shown = next;
      } else if (next['version'] > previous['version']) {
        pending.add(next);
        if (pending.length == 1) animateNext();
      }
    }
    setState(() {});
  }

  Future<void> host() async {
    try {
      await room.host();
      ready = true;
    } catch (_) {
      room.error = 'Cannot open room. Check Wi-Fi and try again.';
    }
    refresh();
  }

  Future<void> scan() async {
    try {
      final socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        port,
      );
      if (!mounted || ready) {
        socket.close();
        return;
      }
      scanner = socket;
      socket.listen((event) {
        if (event != RawSocketEvent.read) return;
        final packet = socket.receive();
        if (packet != null &&
            utf8.decode(packet.data, allowMalformed: true) == 'pocket-ludo-1' &&
            nearby.add(packet.address.address)) {
          refresh();
        }
      }, onError: (_) {});
    } on SocketException {
      /* Use manual IP entry. */
    }
  }

  Future<void> connect() async {
    setState(() {
      busy = true;
      warning = null;
    });
    try {
      await room.join(ip.text.trim(), pin.text.trim());
      scanner?.close();
      ready = true;
    } catch (_) {
      warning = 'Check the host IP, room code and hotspot.';
    }
    busy = false;
    refresh();
  }

  @override
  void dispose() {
    scanner?.close();
    animation.dispose();
    room.dispose();
    ip.dispose();
    pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = room.error;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          room.solo
              ? 'Single player'
              : widget.mode == 'local'
              ? 'Local game'
              : 'Hotspot multiplayer',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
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
                  else if (widget.mode == 'join' && !ready) ...[
                    title('Join a room'),
                    gap,
                    const Text(
                      'Connect to the host’s hotspot in Settings. Select a nearby host or enter their IP.',
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final addr in nearby)
                          ActionChip(
                            label: Text(addr),
                            onPressed: () => ip.text = addr,
                          ),
                      ],
                    ),
                    TextField(
                      controller: ip,
                      decoration: const InputDecoration(
                        labelText: 'Host IP',
                        hintText: '192.168.43.1',
                      ),
                    ),
                    TextField(
                      controller: pin,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Room code'),
                    ),
                    gap,
                    if (warning != null)
                      Text(warning!, style: TextStyle(color: colors.first)),
                    gap,
                    FilledButton(
                      onPressed: busy ? null : connect,
                      child: Text(busy ? 'Connecting…' : 'Join room'),
                    ),
                  ] else if (!ready) ...[
                    const CircularProgressIndicator(),
                  ] else ...[
                    title('Waiting room'),
                    gap,
                    if (widget.mode == 'host') ...[
                      const Text(
                        'Share your hotspot or use the same Wi-Fi.\nGive friends this room code.',
                        textAlign: TextAlign.center,
                      ),
                      gap,
                      title(room.code),
                      gap,
                      Text('Host IP · ${room.addresses.join(" / ")}'),
                      gap,
                    ],
                    Text('${room.count} of 4 players connected'),
                    gap,
                    if (widget.mode == 'host')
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
    );
  }

  Widget menu() => FilledButton(
    onPressed: () => Navigator.pop(context),
    child: const Text('Main menu'),
  );

  List<Widget> localSetup() {
    final seats = roles.take(players).toList();
    final hasHuman = seats.contains(false);
    return [
      title('Share this phone'),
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
              Icon(Icons.circle, color: colors[colorOf(i, players)], size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  names[colorOf(i, players)],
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
    final int turn = g['turn'], die = g['roll'], winner = g['winner'];
    final pieces = g['pieces'] as List;
    final local = widget.mode == 'local';
    final mine = local ? !room.bots[turn] : turn == room.seat;
    final next = pending.firstOrNull;
    final moving = next != null;
    final automatic = g['forced'] != null;
    final rolling = moving && die == 0;
    final c = colorOf(turn, pieces.length),
        me = colorOf(room.seat, pieces.length);
    final width = min(
      510.0,
      min(
        MediaQuery.sizeOf(context).width - 24,
        max(270.0, MediaQuery.sizeOf(context).height - 360),
      ),
    );
    return [
      title(
        winner >= 0
            ? '${names[c]} wins!'
            : local
            ? "${names[c]}${mine ? '' : ' bot'}’s turn"
            : mine
            ? 'Your turn'
            : '${names[c]}’s turn',
        colors[c],
      ),
      Text(local ? g['event'] : 'You are ${names[me]}   •   ${g['event']}'),
      gap,
      AnimatedBuilder(
        animation: animation,
        builder: (_, _) => PlayBoard(
          motion: moving ? BoardMotion.between(g, next, animation.value) : null,
          bots: room.bots,
          width: width,
          pieces: pieces,
          faces: (rolling ? next : g)['faces'] ?? const [0, 0, 0, 0],
          active: winner < 0 ? turn : -1,
          die: moving ? 0 : die,
          onPlay: !moving && !automatic && mine && winner < 0
              ? room.play
              : null,
        ),
      ),
      gap,
      if (winner >= 0)
        menu()
      else
        Text(
          moving
              ? (rolling ? 'Rolling the die…' : 'Moving the piece…')
              : automatic
              ? 'Rolled $die · Moving automatically…'
              : !mine
              ? (room.offline
                    ? 'Computer playing…'
                    : 'Waiting for ${names[c]}…')
              : die == 0
              ? 'Tap your die to roll'
              : 'Rolled $die · Tap a glowing piece',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: ink,
          ),
        ),
      gap,
      const Text(
        'Roll a six to enter. Stars are safe.\nRoll again on a six, capture or home finish.',
        textAlign: TextAlign.center,
      ),
    ];
  }
}
