import 'package:flutter/material.dart';
import '../constants/languages.dart';

class LanguageDropdown extends StatelessWidget {
  final String selectedLanguage;
  final ValueChanged<String?> onChanged;

  const LanguageDropdown({
    super.key,
    required this.selectedLanguage,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(  // ✅ Removed Expanded from here
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedLanguage,
          isExpanded: true,
          items: languages.entries.map((e) {
            return DropdownMenuItem(
              value: e.value,
              child: Text(e.key),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}