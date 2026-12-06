import 'package:flutter/material.dart';
import 'app.dart';
import 'data/models.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  try {
    state.verses = await loadVerses();
  } catch (_) {
    state.verses = [];
  }
  // Restore theme, reciter, icon choice and user notes (shared_prefs).
  try {
    await state.init();
  } catch (_) {
    // Defaults apply if stored settings cannot be read.
  }
  runApp(AnwarApp(state: state));
}
