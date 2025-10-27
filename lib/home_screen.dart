import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'model.dart';
import 'io_simple.dart';
import 'prefs_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Player> players = [];
  List<CardItem> cards = buildDefaultDeck();
  final Map<String, Mark> grid = {};
  final TextEditingController _nameController = TextEditingController();

  final Player centerPlayer = Player(id: 'center', name: 'Mitte');

  String _filterMode = 'Alle';

  CardLanguage _cardLanguage = CardLanguage.english;

  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _loadSavedState();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedState() async {
    final savedJson = await loadState();
    if (savedJson != null && savedJson.isNotEmpty) {
      final result = jsonToState(savedJson);
      if (result != null) {
        setState(() {
          players.clear();
          players.addAll(result['players'] as List<Player>);
          grid.clear();
          grid.addAll(result['grid'] as Map<String, Mark>);
        });
      }
    }
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 300), () {
      final jsonString = mapToJson(players, grid);
      saveState(jsonString);
    });
  }

  Mark getMark(String playerId, String cardId) {
    return grid['$playerId|$cardId'] ?? Mark.unknown;
  }

  void cycleMark(String playerId, String cardId) {
    setState(() {
      final key = '$playerId|$cardId';
      final current = grid[key] ?? Mark.unknown;
      final nextIndex = (current.index + 1) % Mark.values.length;
      grid[key] = Mark.values[nextIndex];
    });
    _scheduleSave();
  }

  void _addPlayer() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() {
      final id = 'player_${DateTime.now().millisecondsSinceEpoch}';
      players.add(Player(id: id, name: name));
      _nameController.clear();
    });
    _scheduleSave();
  }

  void _removePlayer(String playerId) {
    setState(() {
      players.removeWhere((p) => p.id == playerId);
      grid.removeWhere((key, _) => key.startsWith('$playerId|'));
    });
    _scheduleSave();
  }

  void _resetAllMarks() {
    setState(() {
      grid.clear();
    });
    _scheduleSave();
  }

  void _changeLanguage(CardLanguage newLanguage) {
    if (newLanguage == _cardLanguage) return;

    setState(() {
      _cardLanguage = newLanguage;
      cards = buildDefaultDeck(language: newLanguage);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newLanguage == CardLanguage.english
              ? 'Switched to English edition'
              : 'Auf deutsche Version gewechselt',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showExportDialog() {
    final jsonString = mapToJson(players, grid);
    final controller = TextEditingController(text: jsonString);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                readOnly: true,
                maxLines: 10,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'JSON Export',
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: jsonString));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('In Zwischenablage kopiert')),
                  );
                },
                icon: const Icon(Icons.copy),
                label: const Text('Kopieren'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Schließen'),
          ),
        ],
      ),
    );
  }

  void _showImportDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import'),
        content: SizedBox(
          width: 400,
          child: TextField(
            controller: controller,
            maxLines: 10,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'JSON hier einfügen...',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton(
            onPressed: () {
              final jsonString = controller.text.trim();
              if (jsonString.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kein Text eingegeben')),
                );
                return;
              }

              final result = jsonToState(jsonString);
              if (result == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ungültiges JSON-Format')),
                );
                return;
              }

              setState(() {
                players.clear();
                players.addAll(result['players'] as List<Player>);
                grid.clear();
                grid.addAll(result['grid'] as Map<String, Mark>);
              });
              _scheduleSave();

              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Erfolgreich importiert')),
              );
            },
            child: const Text('Übernehmen'),
          ),
        ],
      ),
    );
  }

  bool _shouldShowCard(CardItem card, List<Player> allPlayers) {
    if (_filterMode == 'Alle') return true;

    Mark targetMark;
    switch (_filterMode) {
      case 'Nur "?"':
        targetMark = Mark.maybe;
        break;
      case 'Nur "✓"':
        targetMark = Mark.yes;
        break;
      case 'Nur "✕"':
        targetMark = Mark.no;
        break;
      default:
        return true;
    }

    for (final player in allPlayers) {
      if (getMark(player.id, card.id) == targetMark) {
        return true;
      }
    }
    return false;
  }

  Widget _buildCell(String playerId, String cardId) {
    final mark = getMark(playerId, cardId);
    String symbol;
    Color symbolColor;
    Color backgroundColor;

    switch (mark) {
      case Mark.unknown:
        symbol = '';
        symbolColor = Colors.grey;
        backgroundColor = Colors.transparent;
      case Mark.no:
        symbol = '✕';
        symbolColor = Colors.red.shade700;
        backgroundColor = Colors.red.shade50;
      case Mark.maybe:
        symbol = '?';
        symbolColor = Colors.orange.shade700;
        backgroundColor = Colors.amber.shade50;
      case Mark.yes:
        symbol = '✓';
        symbolColor = Colors.green.shade700;
        backgroundColor = Colors.green.shade50;
    }

    return Tooltip(
      message: 'Tippen zum Umschalten (✕ → ? → ✓ → leer)',
      waitDuration: const Duration(milliseconds: 500),
      child: InkWell(
        onTap: () => cycleMark(playerId, cardId),
        onLongPress: () => _showMarkMenu(playerId, cardId),
        child: Container(
          width: 60,
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            color: backgroundColor,
          ),
          alignment: Alignment.center,
          child: Text(
            symbol,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: symbolColor,
            ),
          ),
        ),
      ),
    );
  }

  void _showMarkMenu(String playerId, String cardId) {
    final RenderBox? overlay = Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;

    showMenu<Mark>(
      context: context,
      position: RelativeRect.fromLTRB(100, 100, 100, 100),
      items: [
        const PopupMenuItem(
          value: Mark.yes,
          child: Row(
            children: [
              Icon(Icons.check, color: Colors.green, size: 18),
              SizedBox(width: 8),
              Text('✓ Ja'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: Mark.maybe,
          child: Row(
            children: [
              Icon(Icons.help_outline, color: Colors.orange, size: 18),
              SizedBox(width: 8),
              Text('? Vielleicht'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: Mark.no,
          child: Row(
            children: [
              Icon(Icons.close, color: Colors.red, size: 18),
              SizedBox(width: 8),
              Text('✕ Nein'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: Mark.unknown,
          child: Row(
            children: [
              Icon(Icons.remove, color: Colors.grey, size: 18),
              SizedBox(width: 8),
              Text('Leer'),
            ],
          ),
        ),
      ],
    ).then((selectedMark) {
      if (selectedMark != null) {
        setState(() {
          grid['$playerId|$cardId'] = selectedMark;
        });
        _scheduleSave();
      }
    });
  }

  Widget _buildCategoryHeader(String category) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            category,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Divider(
            height: 1,
            thickness: 2,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(CardItem card, List<Player> allPlayers) {
    return Row(
      children: [
        SizedBox(
          width: 150,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              card.name,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ),
        ...allPlayers.map((player) => _buildCell(player.id, card.id)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final allPlayers = [...players, centerPlayer];

    final cardsByCategory = <String, List<CardItem>>{};
    for (final card in cards) {
      cardsByCategory.putIfAbsent(card.category, () => []).add(card);
    }
    final categories = cardsByCategory.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CluedoZ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload),
            tooltip: 'Export',
            onPressed: _showExportDialog,
          ),
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Import',
            onPressed: _showImportDialog,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: _buildToolbar(),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;

          if (isMobile) {
            return Column(
              children: [
                _buildPlayerManagement(compact: true),
                const Divider(height: 1),
                Expanded(child: _buildMatrix(allPlayers, cardsByCategory, categories)),
              ],
            );
          } else {
            return Row(
              children: [
                SizedBox(
                  width: 300,
                  child: _buildPlayerManagement(),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _buildMatrix(allPlayers, cardsByCategory, categories)),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text('Edition:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          DropdownButton<CardLanguage>(
            value: _cardLanguage,
            items: const [
              DropdownMenuItem(
                value: CardLanguage.english,
                child: Text('🇬🇧 English'),
              ),
              DropdownMenuItem(
                value: CardLanguage.german,
                child: Text('🇩🇪 Deutsch'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                _changeLanguage(value);
              }
            },
          ),
          const SizedBox(width: 24),
          const Text('Filter:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 12),
          DropdownButton<String>(
            value: _filterMode,
            items: const [
              DropdownMenuItem(value: 'Alle', child: Text('Alle')),
              DropdownMenuItem(value: 'Nur "?"', child: Text('Nur "?"')),
              DropdownMenuItem(value: 'Nur "✓"', child: Text('Nur "✓"')),
              DropdownMenuItem(value: 'Nur "✕"', child: Text('Nur "✕"')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _filterMode = value;
                });
              }
            },
          ),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: _resetAllMarks,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerManagement({bool compact = false}) {
    if (compact) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                    onSubmitted: (_) => _addPlayer(),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: _addPlayer,
                  icon: const Icon(Icons.add_circle),
                  tooltip: 'Hinzufügen',
                ),
              ],
            ),
          ),
          if (players.isNotEmpty)
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: players.length,
                itemBuilder: (context, index) {
                  final player = players[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Chip(
                      label: Text(player.name),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => _removePlayer(player.id),
                    ),
                  );
                },
              ),
            ),
        ],
      );
    }
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _addPlayer(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addPlayer,
                child: const Text('Hinzufügen'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: players.length,
            itemBuilder: (context, index) {
              final player = players[index];
              return ListTile(
                title: Text(player.name),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, size: 20),
                  onPressed: () => _removePlayer(player.id),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMatrix(
    List<Player> allPlayers,
    Map<String, List<CardItem>> cardsByCategory,
    List<String> categories,
  ) {
    final scrollController = ScrollController();
    
    return Scrollbar(
      controller: scrollController,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: 150 + (allPlayers.length * 60).toDouble(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SizedBox(width: 150),
                  ...allPlayers.map((player) => SizedBox(
                        width: 60,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Text(
                              player.name,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      )),
                ],
              ),
              const Divider(height: 1),
              Expanded(
                child: Builder(
                  builder: (context) {
                    final filteredCardsByCategory = <String, List<CardItem>>{};
                    for (final category in categories) {
                      final categoryCards = cardsByCategory[category] ?? [];
                      final filtered = categoryCards
                          .where((card) => _shouldShowCard(card, allPlayers))
                          .toList();
                      if (filtered.isNotEmpty) {
                        filteredCardsByCategory[category] = filtered;
                      }
                    }

                    final visibleCategories = categories
                        .where((cat) => filteredCardsByCategory.containsKey(cat))
                        .toList();

                    return ListView.builder(
                      itemCount: visibleCategories.fold<int>(
                        0,
                        (sum, cat) =>
                            sum + 1 + (filteredCardsByCategory[cat]?.length ?? 0),
                      ),
                      itemBuilder: (context, index) {
                        int currentIndex = 0;
                        for (final category in visibleCategories) {
                          if (index == currentIndex) {
                            return _buildCategoryHeader(category);
                          }
                          currentIndex++;

                          final categoryCards = filteredCardsByCategory[category] ?? [];
                          if (index < currentIndex + categoryCards.length) {
                            final cardIndex = index - currentIndex;
                            return _buildRow(categoryCards[cardIndex], allPlayers);
                          }
                          currentIndex += categoryCards.length;
                        }
                        return const SizedBox.shrink();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
