class Peer {
  Peer(bool host, void Function(String) event) {
    throw UnsupportedError('Browser pairing requires a web browser.');
  }
  void send(String data) {}
  void close() {}
}

void openAddress(String address) => throw UnsupportedError('Browser only');
