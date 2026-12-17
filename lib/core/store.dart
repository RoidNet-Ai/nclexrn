import 'package:shared_preferences/shared_preferences.dart';

/// On-device progress only. Keys use the locale-independent bank index.
class Store {
  Store(this._p);
  final SharedPreferences _p;

  static Future<Store> open() async => Store(await SharedPreferences.getInstance());

  static const _wrongKey = 'wrong';

  Set<int> get wrong =>
      (_p.getStringList(_wrongKey) ?? const []).map(int.parse).toSet();

  Future<void> record(String topic, int index, bool ok) async {
    final seen = _p.getInt('seen_$topic') ?? 0;
    final hit = _p.getInt('ok_$topic') ?? 0;
    await _p.setInt('seen_$topic', seen + 1);
    if (ok) await _p.setInt('ok_$topic', hit + 1);
    final w = wrong;
    ok ? w.remove(index) : w.add(index);
    await _p.setStringList(_wrongKey, [for (final i in w) '$i']);
  }

  Set<int> get flagged =>
      (_p.getStringList('flagged') ?? const []).map(int.parse).toSet();

  Future<bool> toggleFlagged(int index) async {
    final f = flagged;
    final on = !f.contains(index);
    on ? f.add(index) : f.remove(index);
    await _p.setStringList('flagged', [for (final i in f) '$i']);
    return on;
  }

  int seen(String topic) => _p.getInt('seen_$topic') ?? 0;
  int correct(String topic) => _p.getInt('ok_$topic') ?? 0;

  /// Percent correct for a topic, or null if never practised.
  int? readiness(String topic) {
    final s = seen(topic);
    return s == 0 ? null : (100 * correct(topic) / s).round();
  }

  Future<void> saveExam(int pct) async {
    final best = _p.getInt('exam_best') ?? 0;
    await _p.setInt('exam_last', pct);
    if (pct > best) await _p.setInt('exam_best', pct);
  }

  int? get examLast => _p.getInt('exam_last');
  int? get examBest => _p.getInt('exam_best');
}
