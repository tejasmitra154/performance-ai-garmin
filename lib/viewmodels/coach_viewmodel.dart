import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../services/storage_service.dart';
import '../services/ai_service.dart';

class CoachViewModel extends ChangeNotifier {
  CoachViewModel(this.storage, this.secure) {
    latestCheckIn = checkIn;
    messages.addAll(
      storage.readList('coach_messages').map((m) => m.cast<String, String>()),
    );
    model =
        storage.readMap('coach_settings')?['model'] as String? ??
        'gpt-4.1-mini';
  }
  Map<String, dynamic>? get checkIn => storage.readMap('daily_check_in');
  Map<String, dynamic>? latestCheckIn;
  bool checkInBusy = false;
  String? checkInError;
  Future<void> generateCheckIn(Map<String, dynamic> context) async {
    final key = _key;
    if (key == null || busy || checkInBusy) return;
    checkInBusy = true;
    checkInError = null;
    notifyListeners();
    try {
      final recent = messages
          .skip(messages.length > 12 ? messages.length - 12 : 0)
          .toList();
      final answer = await AiService().reply(key, model, [
        ...recent,
        {
          'role': 'user',
          'content': 'Give me a daily coach check-in in plain text, at most 220 words. Use short sections: Overall, Recovery, Training, Nutrition, Today’s focus. Use only available data and relevant conversation context. Distinguish incomplete meal logs and partial days from actual intake; do not infer a calorie deficit from Garmin estimates. Do not infer HRV trends from one reading. Flag missing or stale data. Give practical, flexible suggestions and prioritize adequate fueling and rest. Do not diagnose or prescribe restrictive calorie targets.',
        },
      ], context);
      latestCheckIn = {
        'text': answer,
        'generatedAt': DateTime.now().toIso8601String(),
      };
      storage.write('daily_check_in', latestCheckIn!);
    } catch (_) {
      checkInError = 'Check-in failed. Check your AI settings, billing and connection, then retry.';
    } finally {
      checkInBusy = false;
      notifyListeners();
    }
  }

  final StorageService storage;
  final FlutterSecureStorage secure;
  final messages = <Map<String, String>>[];
  String? _key;
  late String model;
  bool busy = false;
  bool ready = false;
  String? error;
  bool get configured => _key != null;
  Future<void> restore() async {
    try {
      _key = await secure.read(key: 'openai_key');
    } catch (_) {
      error = 'Could not read AI credentials.';
    }
    ready = true;
    notifyListeners();
  }

  Future<void> configure(String key, String newModel) async {
    if (busy || checkInBusy) return;
    try {
      if (key.isNotEmpty) {
        await secure.write(key: 'openai_key', value: key);
        _key = key;
      }
      model = newModel;
      storage.write('coach_settings', {'model': model});
      error = null;
    } catch (_) {
      error = 'Could not save AI settings.';
    }
    notifyListeners();
  }

  Future<void> forgetKey() async {
    if (busy || checkInBusy) return;
    try {
      await secure.delete(key: 'openai_key');
      _key = null;
      error = null;
    } catch (_) {
      error = 'Could not remove key.';
    }
    notifyListeners();
  }

  void clear() {
    if (busy || checkInBusy) return;
    messages.clear();
    storage.write('coach_messages', messages);
    error = null;
    notifyListeners();
  }

  Future<void> send(String text, Map<String, dynamic> context) async {
    final key = _key;
    if (busy || checkInBusy || key == null || text.trim().isEmpty) return;
    busy = true;
    error = null;
    messages.add({'role': 'user', 'content': text.trim()});
    storage.write('coach_messages', messages);
    notifyListeners();
    try {
      final recent = messages
          .skip(messages.length > 30 ? messages.length - 30 : 0)
          .toList();
      final answer = await AiService().reply(key, model, recent, context);
      messages.add({'role': 'assistant', 'content': answer});
      storage.write('coach_messages', messages);
    } catch (_) {
      error = 'AI request failed. Check your key, model, API billing and connection. Your message is saved.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
