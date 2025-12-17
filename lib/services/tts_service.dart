import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final TTSService _instance = TTSService._internal();
  factory TTSService() => _instance;
  TTSService._internal();

  FlutterTts? _flutterTts;
  bool _isInitialized = false;
  String _currentLanguage = 'en-US'; // Track current language

  Future<void> initialize() async {
    if (_isInitialized) return;

    _flutterTts = FlutterTts();

    // Set default settings
    await _flutterTts!.setLanguage("en-US");
    await _flutterTts!.setSpeechRate(0.45); // Slightly slower for seniors
    await _flutterTts!.setVolume(1.0);
    await _flutterTts!.setPitch(1.0);

    _isInitialized = true;
    print('✅ TTS Service initialized');
  }

  /// Set language for TTS - switches between English and Filipino
  Future<void> setLanguage(String language) async {
    if (!_isInitialized) await initialize();

    try {
      String locale;

      // Map app language to TTS locale
      if (language == 'Tagalog' || language == 'Filipino') {
        locale = 'fil-PH'; // Filipino (Philippines)
        print('🇵🇭 Setting TTS to Filipino (fil-PH)');
      } else {
        locale = 'en-US'; // English (US)
        print('🇺🇸 Setting TTS to English (en-US)');
      }

      // Only update if language changed
      if (locale != _currentLanguage) {
        await _flutterTts!.setLanguage(locale);
        _currentLanguage = locale;
        print('✅ TTS language changed to: $locale');
      }
    } catch (e) {
      print('❌ Error setting TTS language: $e');

      // Fallback to English if Filipino not available
      if (language == 'Tagalog' || language == 'Filipino') {
        try {
          await _flutterTts!.setLanguage('en-US');
          _currentLanguage = 'en-US';
          print('⚠️ Filipino TTS not available, using English');
        } catch (fallbackError) {
          print('❌ Error setting fallback language: $fallbackError');
        }
      }
    }
  }

  Future<void> speak(String text) async {
    if (!_isInitialized) await initialize();

    try {
      // Stop any current speech first
      await _flutterTts!.stop();
      // Speak the text
      await _flutterTts!.speak(text);
    } catch (e) {
      print('❌ Error speaking text: $e');
    }
  }

  Future<void> stop() async {
    if (!_isInitialized) return;

    try {
      await _flutterTts!.stop();
    } catch (e) {
      print('❌ Error stopping speech: $e');
    }
  }

  Future<void> pause() async {
    if (!_isInitialized) return;

    try {
      await _flutterTts!.pause();
    } catch (e) {
      print('❌ Error pausing speech: $e');
    }
  }

  Future<void> setSpeechRate(double rate) async {
    if (!_isInitialized) await initialize();

    try {
      await _flutterTts!.setSpeechRate(rate);
    } catch (e) {
      print('❌ Error setting speech rate: $e');
    }
  }

  Future<void> setVolume(double volume) async {
    if (!_isInitialized) await initialize();

    try {
      await _flutterTts!.setVolume(volume);
    } catch (e) {
      print('❌ Error setting volume: $e');
    }
  }

  /// Get current TTS language
  String getCurrentLanguage() {
    return _currentLanguage;
  }

  /// Check if TTS is initialized
  bool isInitialized() {
    return _isInitialized;
  }

  /// Get available languages on device
  Future<List<dynamic>> getAvailableLanguages() async {
    if (!_isInitialized) await initialize();

    try {
      return await _flutterTts!.getLanguages;
    } catch (e) {
      print('❌ Error getting available languages: $e');
      return [];
    }
  }

  /// Check if a specific language is available
  Future<bool> isLanguageAvailable(String language) async {
    try {
      final languages = await getAvailableLanguages();
      return languages.contains(language);
    } catch (e) {
      print('❌ Error checking language availability: $e');
      return false;
    }
  }
}
