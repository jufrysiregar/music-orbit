import 'dart:async';

/// A tiny broadcast bus used to make the sqflite reads *reactive* like SQLDelight's
/// reactive flows. Any write (scan upsert, metadata edit, play-count bump, lyrics save,
/// favorite toggle) calls [notify]; listeners re-run their query.
class DbChangeBus {
  DbChangeBus._();
  static final DbChangeBus instance = DbChangeBus._();

  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get changes => _controller.stream;

  void notify() {
    if (!_controller.isClosed) _controller.add(null);
  }

  Future<void> dispose() => _controller.close();
}
