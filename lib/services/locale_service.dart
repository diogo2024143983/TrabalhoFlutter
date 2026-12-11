import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gere e persiste a preferência de idioma do utilizador (`pt`, `en`, ou `null`
/// para seguir o idioma do dispositivo).
class LocaleService extends ChangeNotifier {
  LocaleService({
    Future<SharedPreferences> Function()? prefsProvider,
  }) : _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  static const _storageKey = 'ufetch_locale_v1';

  final Future<SharedPreferences> Function() _prefsProvider;
  Locale? _locale;

  Locale? get locale => _locale;

  Future<Locale?> load() async {
    final prefs = await _prefsProvider();
    final code = prefs.getString(_storageKey);
    if (code == 'pt' || code == 'en') {
      _locale = Locale(code!);
    } else {
      _locale = null;
    }
    notifyListeners();
    return _locale;
  }

  Future<void> setLocale(Locale? locale) async {
    final normalized = _normalize(locale);
    if (_locale == normalized) return;

    final prefs = await _prefsProvider();
    if (normalized == null) {
      await prefs.remove(_storageKey);
    } else {
      await prefs.setString(_storageKey, normalized.languageCode);
    }
    _locale = normalized;
    notifyListeners();
  }

  static Locale? _normalize(Locale? locale) {
    if (locale == null) return null;
    final code = locale.languageCode.toLowerCase();
    if (code == 'pt' || code == 'en') return Locale(code);
    return null;
  }
}
