import 'profile_native.dart'
    if (dart.library.js_interop) 'profile_web.dart'
    as storage;

class Profile {
  Profile({this.name, this.color, this.write});
  String? name;
  int? color;
  final Future<void> Function(String, String)? write;

  static Future<Profile> load() async => Profile(
    name: await storage.read('name'),
    color: int.tryParse(await storage.read('color') ?? ''),
    write: storage.write,
  );

  Future<void> _save(String key, String value) async {
    try {
      await write?.call(key, value);
    } catch (_) {
      // Keep the current session playable if local storage is disabled.
    }
  }

  void saveName(String value) {
    name = value;
    _save('name', value);
  }

  void saveColor(int value) {
    color = value;
    _save('color', value.toString());
  }
}
