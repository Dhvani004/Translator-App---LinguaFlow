import 'package:translator/translator.dart';

class TranslationService {
  final GoogleTranslator _translator = GoogleTranslator();

  /// Translates text from source language to target language.
  Future<String> translate({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    if (text.trim().isEmpty) return '';
    try {
      var translation = await _translator.translate(
        text,
        from: sourceLanguage,
        to: targetLanguage,
      );
      return translation.text;
    } catch (e) {
      return 'Error: Could not translate. Please try again.';
    }
  }

  /// Provides a list of supported languages (abbreviated list for UI simplicity)
  static final Map<String, String> supportedLanguages = {
    'auto': 'Automatic',
    'en': 'English',
    'es': 'Spanish',
    'fr': 'French',
    'de': 'German',
    'it': 'Italian',
    'pt': 'Portuguese',
    'ru': 'Russian',
    'zh-cn': 'Chinese (Simplified)',
    'ja': 'Japanese',
    'ko': 'Korean',
    'ar': 'Arabic',
    'hi': 'Hindi',
  };
}
