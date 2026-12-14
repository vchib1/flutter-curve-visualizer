import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'graph_settings.dart';

class GraphSettingsProvider with ChangeNotifier {
  GraphSettingsProvider({required this.pref});

  final SharedPreferences pref;

  static const String _key = 'graph_settings';

  // Save
  Future<void> save(GraphSettings settings) async {
    final jsonString = jsonEncode(settings.toMap());
    await pref.setString(_key, jsonString);
  }

  // Load
  GraphSettings load() {
    final jsonString = pref.getString(_key);

    if (jsonString == null) return GraphSettings.init();

    return GraphSettings.fromMap(jsonDecode(jsonString));
  }

  // Clear
  Future<void> clear() async {
    await pref.remove(_key);
  }
}
