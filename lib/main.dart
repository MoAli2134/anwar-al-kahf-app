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
  runApp(AnwarApp(state: state));
}
