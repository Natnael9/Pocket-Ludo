import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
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
                const Text('Share one screen with friends and bots.'),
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
                  option('Host game', Icons.wifi_tethering, 'host'),
                option('Join game', Icons.group_outlined, 'join'),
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
  bool manual = false;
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
      if (kIsWeb && !pcHost) ip.text = Uri.base.host;
      room.scan();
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

  Future<void> connect() async {
    setState(() {
      busy = true;
      warning = null;
    });
    try {
      await room.join(ip.text.trim(), pin.text.trim());
      ready = true;
    } catch (_) {
      warning =
          'Could not join. Check the room code and that you’re on the same Wi-Fi.';
    }
    busy = false;
    refresh();
  }

  @override
  void dispose() {
    animation.dispose();
    room.dispose();
    ip.dispose();
    pin.dispose();
    super.dispose();
  }

  List<Widget> joinLobby() {
    final locked = room.nearby[ip.text];
    return [
      title('Available games'),
      gap,
      if (room.nearby.isEmpty) ...[
        const LinearProgressIndicator(),
        gap,
        const Text('Looking for games on this Wi-Fi…'),
      ],
      for (final entry in room.nearby.entries)
        Card(
          child: ListTile(
            leading: Icon(entry.value ? Icons.lock_outline : Icons.lock_open),
            title: Text(entry.key),
            subtitle: Text(entry.value ? 'Code required' : 'Open game'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: busy
                ? null
                : () {
                    ip.text = entry.key;
                    pin.clear();
                    setState(() {
                      warning = null;
                      manual = false;
                    });
                    if (!entry.value) connect();
                  },
          ),
        ),
      gap,
      if (!kIsWeb || pcHost)
        TextButton(
          onPressed: busy
              ? null
              : () => setState(() {
                  manual = !manual;
                  ip.clear();
                  pin.clear();
                  warning = null;
                }),
          child: Text(manual ? 'Back to scan' : 'Enter host IP manually'),
        ),
      if (manual)
        TextField(
          controller: ip,
          decoration: const InputDecoration(
            labelText: 'Host IP',
            hintText: '192.168.43.1',
          ),
        ),
      if (manual || locked == true) ...[
        TextField(
          controller: pin,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: manual
                ? 'Room code (blank for open games)'
                : 'Room code',
          ),
          onSubmitted: (_) {
            if (!busy) connect();
          },
        ),
        gap,
        FilledButton(
          onPressed: busy ? null : connect,
          child: Text(busy ? 'Connecting…' : 'Join room'),
        ),
      ],
      if (busy && !manual && locked != true) const CircularProgressIndicator(),
      if (warning != null)
        Text(warning!, style: TextStyle(color: colors.first)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final error = room.error;
    final inSession =
        error == null && (shown != null ? shown!['winner'] == -1 : ready);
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
                  : widget.mode == 'host' || shown != null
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
                    else if (widget.mode == 'join' && !ready)
                      ...joinLobby()
                    else if (!ready) ...[
                      const CircularProgressIndicator(),
                    ] else ...[
                      title('Waiting room'),
                      gap,
                      if (widget.mode == 'host') ...[
                        SwitchListTile(
                          title: const Text('Require room code'),
                          subtitle: Text(
                            room.locked
                                ? 'Share this code with your players.'
                                : 'Anyone on this Wi-Fi can join.',
                          ),
                          value: room.locked,
                          onChanged: room.setLocked,
                        ),
                        if (room.locked) title(room.code),
                        gap,
                        if (room.browserReady) ...[
                          const Text('Open on a computer or phone browser'),
                          for (final ip in room.addresses)
                            SelectableText(
                              'http://$ip:$port/',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ] else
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
    final screen = MediaQuery.sizeOf(context);
    final wide = kIsWeb && screen.width >= 900 && screen.width > screen.height;
    final width = wide
        ? min(1040.0, min(screen.width - 350, max(350.0, screen.height - 98)))
        : min(720.0, min(screen.width - 24, max(270.0, screen.height - 265)));
    final status = <Widget>[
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
    ];
    final board = AnimatedBuilder(
      animation: animation,
      builder: (_, _) => PlayBoard(
        motion: moving ? BoardMotion.between(g, next, animation.value) : null,
        bots: room.bots,
        width: width,
        wide: wide,
        pieces: pieces,
        faces: (rolling ? next : g)['faces'] ?? const [0, 0, 0, 0],
        active: winner < 0 ? turn : -1,
        die: moving ? 0 : die,
        onPlay: !moving && !automatic && mine && winner < 0 ? room.play : null,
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
                    status.first,
                    gap,
                    Text(
                      local
                          ? g['event']
                          : 'You are ${names[me]}\n${g['event']}',
                      textAlign: TextAlign.center,
                    ),
                    if (winner >= 0) ...[gap, menu()],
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
      if (winner >= 0) ...[gap, menu()],
    ];
  }
}
