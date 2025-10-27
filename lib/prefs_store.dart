import 'package:shared_preferences/shared_preferences.dart';

const _stateKey = 'cluedoz_state';

Future<void> saveState(String jsonString) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_stateKey, jsonString);
}

Future<String?> loadState() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_stateKey);
}

Future<void> clearState() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_stateKey);
}
