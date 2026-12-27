import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_ble/universal_ble.dart';

import '../data/database.dart';
import '../data/providers.dart';

/// Live heart rate over Bluetooth, from any chest strap, arm band or watch that
/// speaks the standard heart rate service. Many watches have a "broadcast heart
/// rate" switch that turns this on.
class HeartMonitor extends ChangeNotifier {
  final AppDatabase _db;

  HeartMonitor(this._db);

  static const _service = '0000180d-0000-1000-8000-00805f9b34fb', _measurement = '00002a37-0000-1000-8000-00805f9b34fb';

  final List<BleDevice> found = [];
  final _subs = <StreamSubscription<Object?>>[];
  StreamSubscription<BleDevice>? _scan;
  Timer? _retry;
  bool scanning = false;
  bool _wanted = false;
  bool connected = false;
  String? name;
  String? problem;
  int? _bpm;
  DateTime _at = DateTime(0);

  /// Beats per minute, or null when nothing came in for ten seconds.
  int? get bpm => DateTime.now().difference(_at).inSeconds < 10 ? _bpm : null;

  Future<bool> _ready() async {
    problem = null;
    try {
      await UniversalBle.requestPermissions();
      final state = await UniversalBle.getBluetoothAvailabilityState();
      if (state == AvailabilityState.poweredOn) return true;
      problem = 'Bluetooth is off. Switch it on and try again.';
    } catch (_) {
      problem = 'Waddle needs the Bluetooth permission to find your watch or strap.';
    }
    notifyListeners();
    return false;
  }

  Future<void> scan() async {
    if (scanning || !await _ready()) return;
    found.clear();
    scanning = true;
    notifyListeners();
    _scan = UniversalBle.scanStream.listen((d) {
      if (found.any((x) => x.deviceId == d.deviceId)) return;
      found.add(d);
      notifyListeners();
    });
    try {
      await UniversalBle.startScan(scanFilter: ScanFilter(withServices: const [_service]));
      await Future<void>.delayed(const Duration(seconds: 12));
    } catch (e) {
      problem = 'The search did not work: $e';
    }
    await stopScan();
  }

  Future<void> stopScan() async {
    if (!scanning) return;
    scanning = false;
    unawaited(_scan?.cancel());
    notifyListeners();
    try {
      await UniversalBle.stopScan();
    } catch (_) {
      // already stopped
    }
  }

  Future<void> use(String id, String label) async {
    await stopScan();
    await _db.setSettings({'heart_id': id, 'heart_name': label});
    await connect();
  }

  Future<void> forget() async {
    await disconnect();
    await _db.setSettings({'heart_id': '', 'heart_name': ''});
    name = null;
    notifyListeners();
  }

  /// Connects to the saved device, if there is one, and keeps trying after a dropout.
  Future<void> connect() async {
    final settings = await _db.allSettings();
    final id = settings['heart_id'] ?? '';
    if (id.isEmpty || connected) return;
    name = settings['heart_name'];
    if (!await _ready()) return;
    _wanted = true;
    await _open(id);
  }

  Future<void> _open(String id) async {
    _clear();
    _subs.add(UniversalBle.connectionStream(id).listen((on) {
      connected = on;
      notifyListeners();
      if (!on && _wanted) _retry = Timer(const Duration(seconds: 5), () => _open(id));
    }));
    try {
      await UniversalBle.connect(id);
      connected = true;
      await UniversalBle.discoverServices(id);
      _subs.add(UniversalBle.characteristicValueStream(id, _measurement).listen((v) {
        final n = beatsFrom(v);
        if (n == null) return;
        _bpm = n;
        _at = DateTime.now();
        notifyListeners();
      }));
      await UniversalBle.subscribeNotifications(id, _service, _measurement);
    } catch (_) {
      connected = false;
      if (_wanted) _retry = Timer(const Duration(seconds: 10), () => _open(id));
    }
    notifyListeners();
  }

  void _clear() {
    _retry?.cancel();
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
  }

  Future<void> disconnect() async {
    _wanted = false;
    connected = false;
    _bpm = null;
    _clear();
    final id = (await _db.allSettings())['heart_id'] ?? '';
    if (id.isEmpty) return;
    try {
      await UniversalBle.disconnect(id);
    } catch (_) {
      // it was not connected
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _wanted = false;
    _clear();
    _scan?.cancel();
    super.dispose();
  }
}

/// Reads the standard heart rate message: one flag says whether the number has one byte or two.
int? beatsFrom(Uint8List v) {
  if (v.length < 2) return null;
  final n = v[0] & 1 == 0 ? v[1] : v.length < 3 ? 0 : v[1] | v[2] << 8;
  return n < 25 || n > 250 ? null : n;
}

final heartProvider = Provider<HeartMonitor>((ref) {
  final h = HeartMonitor(ref.watch(databaseProvider));
  ref.onDispose(h.dispose);
  return h;
});
