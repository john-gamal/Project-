import 'package:flutter/material.dart';

class ExtrasGallery extends StatelessWidget {
  const ExtrasGallery({super.key});

  @override
  Widget build(BuildContext context) {
    const pages = <String, String>{
      '1 · Assistant home': '/extras/assistant',
      '2 · Answer · Warnings': '/extras/assistant/answer',
      '3 · Out of scope': '/extras/assistant/out-of-scope',
      '4 · Emergency indicators': '/extras/assistant/emergency',
      '5 · Low confidence': '/extras/assistant/low-confidence',
      '6 · Emergency card': '/extras/emergency-card',
      '7 · Edit card': '/extras/emergency-card/edit',
      '8 · Lock screen preview': '/extras/emergency-card/lock-preview',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('CareVault · Extras')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
                'Team preview: these are demo screens, not a live AI service or a device lock screen.'),
          ),
          for (final entry in pages.entries)
            Card(
              child: ListTile(
                minTileHeight: 56,
                title: Text(entry.key),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, entry.value),
              ),
            ),
        ],
      ),
    );
  }
}
