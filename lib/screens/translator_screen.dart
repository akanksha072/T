import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:translator/translator.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:js' as js;
import '../constants/languages.dart';
import '../widgets/language_dropdown.dart';
import '../widgets/input_section.dart';
import '../widgets/output_section.dart';

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  final TextEditingController _inputController = TextEditingController();
  final GoogleTranslator _translator = GoogleTranslator();
  late stt.SpeechToText _speech;

  String _translatedText = "Translation will appear here";
  bool _isLoading = false;
  bool _isListening = false;
  String _fromLanguage = 'en';
  String _toLanguage = 'hi';

  final Map<String, String> _ttsLanguages = {
    'en': 'en-US',
    'hi': 'hi-IN',
    'te': 'te-IN',
    'ta': 'ta-IN',
    'fr': 'fr-FR',
    'es': 'es-ES',
    'de': 'de-DE',
    'ar': 'ar-SA',
    'zh-cn': 'zh-CN',
    'ja': 'ja-JP',
    'ko': 'ko-KR',
    'ru': 'ru-RU',
    'pt': 'pt-PT',
    'it': 'it-IT',
  };

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  // 🔊 Speak using Web Speech API
  void _speakTranslation() {
    if (_translatedText == "Translation will appear here") return;

    String ttsLang = _ttsLanguages[_toLanguage] ?? 'en-US';

    // ✅ Clean text to avoid JS string issues
    String cleanText = _translatedText
        .replaceAll('"', '\\"')
        .replaceAll("'", "\\'")
        .replaceAll('\n', ' ')
        .replaceAll('\r', '');

    js.context.callMethod('eval', [
      '''
      window.speechSynthesis.cancel();
      setTimeout(function() {
        var utterance = new SpeechSynthesisUtterance('$cleanText');
        utterance.lang = '$ttsLang';
        utterance.rate = 0.8;
        utterance.volume = 1;
        window.speechSynthesis.speak(utterance);
      }, 300);
      '''
    ]);
  }

  // ⏹ Stop Speaking
  void _stopSpeaking() {
    js.context.callMethod('eval', [
      'window.speechSynthesis.cancel();'
    ]);
  }

  // 🎤 Voice Input
  void _toggleListening() async {
    if (_isListening) {
      _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    bool available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          setState(() => _isListening = false);
        }
      },
      onError: (error) {
        setState(() => _isListening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Mic not supported for this language"),
            backgroundColor: Colors.red,
          ),
        );
      },
    );

    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (result) {
          setState(() {
            _inputController.text = result.recognizedWords;
          });
        },
        localeId: locales[_fromLanguage] ?? 'en_US',
      );
    }
  }

  // 🌍 Translate
  void _translate() async {
    if (_inputController.text.isEmpty) return;
    _stopSpeaking();
    setState(() => _isLoading = true);

    final translation = await _translator.translate(
      _inputController.text,
      from: _fromLanguage,
      to: _toLanguage,
    );

    setState(() {
      _translatedText = translation.text;
      _isLoading = false;
    });
  }

  // 🔄 Swap Languages
  void _swapLanguages() {
    _stopSpeaking();
    setState(() {
      String temp = _fromLanguage;
      _fromLanguage = _toLanguage;
      _toLanguage = temp;
      _inputController.clear();
      _translatedText = "Translation will appear here";
    });
  }

  // 📋 Copy Translation
  void _copyTranslation() {
    Clipboard.setData(ClipboardData(text: _translatedText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Translation copied!")),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Language Translator"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // Language Selection Row
              Row(
                children: [
                  Expanded(
                    child: LanguageDropdown(
                      selectedLanguage: _fromLanguage,
                      onChanged: (value) =>
                          setState(() => _fromLanguage = value!),
                    ),
                  ),
                  IconButton(
                    onPressed: _swapLanguages,
                    icon: const Icon(
                      Icons.swap_horiz,
                      color: Colors.blue,
                      size: 30,
                    ),
                  ),
                  Expanded(
                    child: LanguageDropdown(
                      selectedLanguage: _toLanguage,
                      onChanged: (value) =>
                          setState(() => _toLanguage = value!),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Input Section
              InputSection(
                controller: _inputController,
                isListening: _isListening,
                onMicPressed: _toggleListening,
              ),

              const SizedBox(height: 16),

              // Translate Button
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _translate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Translate",
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // Output Section
              Expanded(
                child: OutputSection(
                  translatedText: _translatedText,
                  onSpeak: _speakTranslation,
                  onStop: _stopSpeaking,
                  onCopy: _copyTranslation,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}