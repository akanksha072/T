import 'package:flutter/material.dart';

class OutputSection extends StatelessWidget {
  final String translatedText;
  final VoidCallback onSpeak;
  final VoidCallback onStop;
  final VoidCallback onCopy;

  const OutputSection({
    super.key,
    required this.translatedText,
    required this.onSpeak,
    required this.onStop,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border.all(color: Colors.blue),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                onPressed: onSpeak,
                icon: const Icon(Icons.volume_up, color: Colors.blue),
                tooltip: "Speak",
              ),
              IconButton(
                onPressed: onStop,
                icon: const Icon(Icons.stop_circle, color: Colors.red),
                tooltip: "Stop",
              ),
              IconButton(
                onPressed: onCopy,
                icon: const Icon(Icons.copy, color: Colors.blue),
                tooltip: "Copy",
              ),
            ],
          ),

          // Translated text
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                translatedText,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}