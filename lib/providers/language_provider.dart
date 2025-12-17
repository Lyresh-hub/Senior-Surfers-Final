import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LanguageProvider extends ChangeNotifier {
  String _language = 'English';
  final supabase = Supabase.instance.client;

  String get language => _language;

  LanguageProvider() {
    _loadLanguagePreference();
  }

  // Load language preference from Supabase
  Future<void> _loadLanguagePreference() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final response = await supabase
            .from('users')
            .select('preferred_language')
            .eq('id', user.id)
            .single();

        String fetchedLanguage = response['preferred_language'] ?? 'English';
        if (fetchedLanguage != 'English' && fetchedLanguage != 'Tagalog') {
          fetchedLanguage = 'English';
        }

        _language = fetchedLanguage;
        notifyListeners();
      }
    } catch (e) {
      print('Error loading language preference: $e');
    }
  }

  // Set language and save to Supabase
  Future<void> setLanguage(String newLanguage) async {
    if (newLanguage != 'English' && newLanguage != 'Tagalog') {
      print('Invalid language: $newLanguage');
      return;
    }

    _language = newLanguage;
    notifyListeners();

    // Save to Supabase
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        await supabase
            .from('users')
            .update({'preferred_language': newLanguage}).eq('id', user.id);
      }
    } catch (e) {
      print('Error saving language preference: $e');
    }
  }

  // Refresh language from database
  Future<void> refreshLanguage() async {
    await _loadLanguagePreference();
  }
}
