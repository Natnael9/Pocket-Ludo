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

class _MatchState extends State<MatchPage> {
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
    } else {
      scan();
    }
  }

  void refresh() {
    if (mounted) setState(() {});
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
        title: Text(room.solo ? 'Single player' : 'Hotspot multiplayer'),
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
                  ] else if (room.state != null)
                    ...game(room.state!)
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

  List<Widget> game(Packet g) {
    final int turn = g['turn'], die = g['roll'], winner = g['winner'];
    final pieces = g['pieces'] as List;
    final mine = turn == room.seat;
    final c = colorOf(turn, pieces.length),
        me = colorOf(room.seat, pieces.length);
    final width = min(
      510.0,
      min(
        MediaQuery.sizeOf(context).width - 24,
        max(270.0, MediaQuery.sizeOf(context).height - 330),
      ),
    );
    final moves = [
      for (int i = 0; i < 4; i++)
        if (mine && legal(pieces[turn][i], die)) i,
    ];
    return [
      title(
        winner >= 0
            ? '${names[c]} wins!'
            : mine
            ? 'Your turn'
            : '${names[c]}’s turn',
        colors[c],
      ),
      Text('You are ${names[me]}   •   ${g['event']}'),
      gap,
      GestureDetector(
        onTapUp: (tap) {
          double best = 1.05;
          int? selected;
          for (final i in moves) {
            final delta =
                (tap.localPosition / (width / 15) -
                        const Offset(.5, .5) -
                        position(c, i, pieces[turn][i]))
                    .distance;
            if (delta < best) {
              best = delta;
              selected = i;
            }
          }
          if (selected != null) room.play(selected);
        },
        child: CustomPaint(
          size: Size.square(width),
          painter: Board(pieces, turn, die),
        ),
      ),
      gap,
      Wrap(
        spacing: 14,
        children: [
          for (int i = 0; i < pieces.length; i++)
            Text(
              '${names[colorOf(i, pieces.length)]} ${pieces[i].where((p) => p == 56).length}/4',
              style: TextStyle(
                color: colors[colorOf(i, pieces.length)],
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
      gap,
      if (winner >= 0)
        menu()
      else if (moves.isNotEmpty) ...[
        Text('Rolled $die · Tap an outlined piece'),
        Wrap(
          spacing: 6,
          children: [
            for (final i in moves)
              ActionChip(
                onPressed: () => room.play(i),
                label: Text('Move ${i + 1}'),
              ),
          ],
        ),
      ] else
        FilledButton.icon(
          onPressed: mine ? () => room.play(-1) : null,
          icon: const Icon(Icons.casino),
          label: Text(
            mine
                ? 'Roll dice'
                : room.solo
                ? 'Computer playing…'
                : 'Waiting for ${names[c]}…',
          ),
        ),
      gap,
      const Text(
        'Roll a six to enter. Stars are safe.\nA six or capture gives another roll.',
        textAlign: TextAlign.center,
      ),
    ];
  }
}
