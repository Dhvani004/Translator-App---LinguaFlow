import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/translation_service.dart';
import '../widgets/language_dropdown.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final TranslationService _translationService = TranslationService();
  final TextEditingController _sourceController = TextEditingController();
  final ScrollController _sourceScrollController = ScrollController();
  final ScrollController _targetScrollController = ScrollController();

  String _sourceLanguage = 'en';
  String _targetLanguage = 'es';
  String _translatedText = '';
  bool _isTranslating = false;

  late AnimationController _animationController;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _sourceScrollController.dispose();
    _targetScrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _translate() async {
    if (_sourceController.text.trim().isEmpty) {
      setState(() => _translatedText = '');
      return;
    }

    setState(() => _isTranslating = true);

    String result = await _translationService.translate(
      text: _sourceController.text,
      sourceLanguage: _sourceLanguage,
      targetLanguage: _targetLanguage,
    );

    setState(() {
      _translatedText = result;
      _isTranslating = false;
    });
  }

  void _swapLanguages() {
    if (_sourceLanguage == 'auto') return; // Cannot swap 'auto' easily into target
    
    _animationController.forward(from: 0.0);
    
    setState(() {
      String temp = _sourceLanguage;
      _sourceLanguage = _targetLanguage;
      _targetLanguage = temp;

      _sourceController.text = _translatedText;
      _translatedText = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    
    return Scaffold(
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              _buildHeader(theme),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      _buildLanguageSelectors(theme),
                      const SizedBox(height: 24),
                      Expanded(
                        child: _buildInputArea(theme),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: _buildOutputArea(theme),
                      ),
                      const SizedBox(height: 24),
                      _buildTranslateButton(theme),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.translate_rounded, color: theme.colorScheme.primary, size: 28),
          const SizedBox(width: 12),
          Text(
            'Translator',
            style: theme.textTheme.displayMedium?.copyWith(fontSize: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelectors(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: LanguageDropdown(
            value: _sourceLanguage,
            items: TranslationService.supportedLanguages,
            onChanged: (val) {
              if (val != null) setState(() => _sourceLanguage = val);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: RotationTransition(
            turns: Tween(begin: 0.0, end: 1.0).animate(_animationController),
            child: IconButton(
              onPressed: _sourceLanguage == 'auto' ? null : _swapLanguages,
              icon: Icon(
                Icons.swap_horiz_rounded,
                color: _sourceLanguage == 'auto' 
                    ? theme.colorScheme.onSurface.withOpacity(0.3)
                    : theme.colorScheme.primary,
                size: 28,
              ),
              style: IconButton.styleFrom(
                backgroundColor: theme.colorScheme.surface,
                padding: const EdgeInsets.all(12),
              ),
            ),
          ),
        ),
        Expanded(
          child: LanguageDropdown(
            value: _targetLanguage,
            items: TranslationService.supportedLanguages,
            disableAuto: true,
            onChanged: (val) {
              if (val != null) setState(() => _targetLanguage = val);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInputArea(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.1), width: 1),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: TextField(
              controller: _sourceController,
              scrollController: _sourceScrollController,
              maxLines: null,
              expands: true,
              style: theme.textTheme.bodyLarge?.copyWith(fontSize: 18),
              decoration: InputDecoration(
                hintText: 'Enter text to translate...',
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 18, 
                  color: theme.colorScheme.onSurface.withOpacity(0.4)
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: IconButton(
              icon: Icon(Icons.clear_rounded, color: theme.colorScheme.onSurface.withOpacity(0.5)),
              onPressed: () {
                _sourceController.clear();
                setState(() => _translatedText = '');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputArea(ThemeData theme) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withOpacity(0.15),
            theme.colorScheme.secondary.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.3), width: 1),
      ),
      padding: const EdgeInsets.all(20.0),
      child: Stack(
        children: [
          if (_isTranslating)
            Center(
              child: CircularProgressIndicator(color: theme.colorScheme.primary),
            )
          else if (_translatedText.isEmpty)
             Center(
               child: Text(
                 'Translation will appear here',
                 style: theme.textTheme.bodyMedium?.copyWith(
                   fontStyle: FontStyle.italic,
                   color: theme.colorScheme.onSurface.withOpacity(0.4)
                 ),
               ),
             )
          else
            SingleChildScrollView(
              controller: _targetScrollController,
              child: Text(
                _translatedText,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          if (_translatedText.isNotEmpty && !_isTranslating)
            Positioned(
              right: -10,
              bottom: -10,
              child: IconButton(
                icon: Icon(Icons.copy_rounded, color: theme.colorScheme.primary),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _translatedText));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Copied to clipboard!', style: GoogleFonts.inter()),
                      backgroundColor: theme.colorScheme.surface,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTranslateButton(ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isTranslating ? null : _translate,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 5,
          shadowColor: theme.colorScheme.primary.withOpacity(0.5),
        ),
        child: Text(
          'Translate',
          style: theme.textTheme.displayMedium?.copyWith(
            fontSize: 20,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}
