import 'package:flutter/material.dart';
import 'package:memory_cards/utils/storage.dart';
import '../models/entry.dart';
import '../widgets/empty1.dart';
import 'add_memory.dart';
import '../widgets/entry_card.dart';
import 'settings.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Entry> _entries = [];
  List<String> _lastSearches = [];
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadFromStorage();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFromStorage() async {
    final savedEntries = await loadEntries();
    final savedSearches = await loadLastSearches();
    setState(() {
      _entries = savedEntries;
      _lastSearches = savedSearches;
    });
  }

  Future<void> _addSearchQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    setState(() {
      _lastSearches.remove(trimmed);
      _lastSearches.insert(0, trimmed);
      if (_lastSearches.length > 5) {
        _lastSearches = _lastSearches.sublist(0, 5);
      }
    });
    await saveLastSearches(_lastSearches);
  }

  List<Entry> get _filteredEntries {
    if (_searchQuery.isEmpty) return _entries;
    final query = _searchQuery.toLowerCase();
    return _entries
        .where((entry) =>
    entry.title.toLowerCase().contains(query) ||
        entry.text.toLowerCase().contains(query) ||
        entry.tags.any((tag) => tag.toLowerCase().contains(query)))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredEntries;
    final numberOfMemories = _entries.length;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
          controller: _searchController,
          autofocus: true,
          style: TextStyle(color: textColor),
          decoration: InputDecoration(
            hintText: 'Search memories...',
            hintStyle: TextStyle(color: textColor.withOpacity(0.6)),
            border: InputBorder.none,
          ),
          onChanged: (value) {
            setState(() => _searchQuery = value);
          },
          onSubmitted: (value) {
            _addSearchQuery(value);
          },
        )
            : Text(
          'Memory Cards ($numberOfMemories)',
          style: TextStyle(
              color: textColor, fontWeight: FontWeight.bold),
        ),
        bottom: _isSearching && _lastSearches.isNotEmpty
            ? PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _lastSearches.length,
              separatorBuilder: (context, index) =>
              const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final search = _lastSearches[index];
                return ActionChip(
                  label:
                  Text(search, style: const TextStyle(fontSize: 12)),
                  onPressed: () {
                    setState(() {
                      _searchQuery = search;
                      _searchController.text = search;
                      // Move cursor to the end
                      _searchController.selection = TextSelection.fromPosition(
                        TextPosition(offset: _searchController.text.length),
                      );
                    });
                  },
                  labelStyle: TextStyle(color: textColor),
                  padding: EdgeInsets.zero,
                );
              },
            ),
          ),
        )
            : null,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            icon: Icon(Icons.settings, color: textColor),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchQuery = '';
                  _searchController.clear();
                }
              });
            },
            icon: Icon(_isSearching ? Icons.close : Icons.search, color: textColor),
            tooltip: "search memories",
          ),
        ],
      ),
      body: filtered.isEmpty
          ? (_searchQuery.isNotEmpty
          ? Center(
          child: Text('No results found.',
              style: TextStyle(color: textColor.withOpacity(0.6))))
          : EmptyPlaceholder())
          : ListView.builder(
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final entry = filtered[index];
          return Dismissible(
            key: ValueKey(entry.id),
            direction: DismissDirection.horizontal,
            background: Container(
              color: Colors.blue.shade400,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 16),
              child: Icon(
                entry.isFavorite ? Icons.star_border : Icons.star,
                color: Colors.white,
              ),
            ),
            secondaryBackground: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                // Handle Favorite
                final updatedEntry =
                    entry.copyWith(isFavorite: !entry.isFavorite);
                setState(() {
                  final index = _entries.indexWhere((e) => e.id == entry.id);
                  if (index != -1) {
                    _entries[index] = updatedEntry;
                  }
                });
                await saveEntries(_entries);

                if (mounted) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 1),
                      content: Text(updatedEntry.isFavorite
                          ? 'Added to favorites'
                          : 'Removed from favorites'),
                    ),
                  );
                }
                return false; // Don't dismiss the card
              }
              return true; // Allow delete dismissal
            },
            onDismissed: (direction) {
              if (direction == DismissDirection.endToStart) {
                final removedEntry = entry;
                final removedIndex = _entries.indexWhere((e) => e.id == entry.id);

                setState(() {
                  if (removedIndex != -1) {
                    _entries.removeAt(removedIndex);
                  }
                });
                saveEntries(_entries);

                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Deleted "${removedEntry.title}"'),
                    action: SnackBarAction(
                      label: 'UNDO',
                      onPressed: () {
                        setState(() {
                          if (removedIndex != -1) {
                            _entries.insert(removedIndex, removedEntry);
                          } else {
                            _entries.add(removedEntry);
                          }
                        });
                        saveEntries(_entries);
                      },
                    ),
                  ),
                );
              }
            },
            child: EntryCard(entry: entry),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newEntry = await Navigator.push<Entry>(
            context,
            MaterialPageRoute(builder: (context) => const AddScreen()),
          );

          if (newEntry != null && mounted) {
            setState(() {
              _entries.insert(0, newEntry);
              saveEntries(_entries);
            });
          }
        },
        tooltip: 'Add memory',
        backgroundColor: Colors.blue.shade200,
        child: const Icon(Icons.add),
      ),
    );
  }
}
