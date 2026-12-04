import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/localization/app_localizations.dart';

class ManualScreen extends StatefulWidget {
  const ManualScreen({super.key});

  @override
  State<ManualScreen> createState() => _ManualScreenState();
}

class _ManualScreenState extends State<ManualScreen> {
  String _content = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await rootBundle.loadString('assets/manuel_utilisateur.md');
      setState(() {
        _content = data;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _content = context
            .tr('Manuel non trouvé. Voir le fichier docs/manuel_utilisateur.md');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: Text(context.tr("Manuel d'utilisation"))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: _buildSections(),
            ),
    );
  }

  List<Widget> _buildSections() {
    final lines = _content.split('\n');
    final sections = <_Section>[];
    _Section? current;

    for (final line in lines) {
      if (line.startsWith('## ')) {
        current = _Section(title: line.replaceFirst('## ', ''));
        sections.add(current);
      } else if (line.startsWith('---')) {
        // skip separators
      } else if (current != null) {
        current.lines.add(line);
      }
    }

    return [
      for (final s in sections) _buildExpansionTile(s),
    ];
  }

  Widget _buildExpansionTile(_Section section) {
    final bodyWidgets = _parseLines(section.lines);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ExpansionTile(
        title: Text(section.title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        childrenPadding:
            const EdgeInsets.only(left: 16, right: 16, bottom: 12),
        children: bodyWidgets,
      ),
    );
  }

  List<Widget> _parseLines(List<String> lines) {
    final widgets = <Widget>[];
    bool inTable = false;

    for (final line in lines) {
      if (line.startsWith('### ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(line.replaceFirst('### ', ''),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ));
      } else if (line.startsWith('|')) {
        inTable = true;
      } else {
        if (inTable) {
          inTable = false;
          widgets.add(const SizedBox(height: 8));
        }
        String text = line.replaceAll('**', '');
        if (text.startsWith('- ')) {
          widgets.add(Padding(
            padding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('  \u2022  ',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Expanded(child: Text(text.substring(2))),
              ],
            ),
          ));
        } else if (RegExp(r'^\d+\. ').hasMatch(text)) {
          widgets.add(Padding(
            padding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
            child: Text(text),
          ));
        } else if (text.startsWith('```')) {
          // skip code block markers
        } else if (text.trim().isNotEmpty) {
          widgets.add(Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(text),
          ));
        }
      }
    }
    return widgets;
  }
}

class _Section {
  final String title;
  final List<String> lines;
  _Section({required this.title, List<String>? lines}) : lines = lines ?? [];
}
