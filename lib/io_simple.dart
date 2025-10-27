import 'dart:convert';
import 'model.dart';

String mapToJson(List<Player> players, Map<String, Mark> grid) {
  final data = {
    'players': players.map((p) => {'id': p.id, 'name': p.name}).toList(),
    'grid': grid.map((key, value) => MapEntry(key, value.index)),
  };
  return jsonEncode(data);
}

Map<String, dynamic>? jsonToState(String jsonString) {
  try {
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    final playersList = decoded['players'] as List<dynamic>?;
    if (playersList == null) return null;
    
    final players = <Player>[];
    for (final p in playersList) {
      if (p is! Map<String, dynamic>) return null;
      final id = p['id'] as String?;
      final name = p['name'] as String?;
      if (id == null || name == null) return null;
      players.add(Player(id: id, name: name));
    }
    
    final gridMap = decoded['grid'] as Map<String, dynamic>?;
    if (gridMap == null) return null;
    
    final grid = <String, Mark>{};
    for (final entry in gridMap.entries) {
      final markIndex = entry.value as int?;
      if (markIndex == null || markIndex < 0 || markIndex >= Mark.values.length) {
        continue;
      }
      grid[entry.key] = Mark.values[markIndex];
    }
    
    return {'players': players, 'grid': grid};
  } catch (e) {
    return null;
  }
}
