import 'package:flutter/material.dart';
import 'package:memory_cards/data/sample_entries.dart';
import 'package:memory_cards/models/entry.dart';
import 'package:memory_cards/utils/storage.dart';

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final Set<String> _selectedTags = {};
  DateTime _selectedDate = DateTime.now();
  int titleLength = 0;
  int descriptionLength = 0;
  List<String> _availableTags = [];

  final textController = TextEditingController();
  final titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTags();
    titleController.addListener(() {
      setState(() {
        titleLength = titleController.text.length;
      });
    });
    textController.addListener(() {
      setState(() {
        descriptionLength = textController.text.length;
      });
    });
  }

  Future<void> _loadTags() async {
    final tags = await loadTags();
    setState(() {
      // If we have custom tags saved, use them. 
      // Otherwise, use the defaults from availableTags (imported from sample_entries.dart).
      _availableTags = tags.isNotEmpty ? tags : List.from(availableTags);
    });
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  void dispose() {
    textController.dispose();
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Memory Card'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            if (titleController.text.isNotEmpty || textController.text.isNotEmpty) {
              final shouldPop = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Discard changes?'),
                  content: const Text('You have unsaved work. Are you sure you want to leave?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('DISCARD')),
                  ],
                ),
              );
              if (shouldPop == true && context.mounted) Navigator.pop(context);
            } else {
              Navigator.pop(context);
            }
          },
          child: Card.outlined(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextField(
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      hintText: "Title",
                      hintStyle: TextStyle(color: subTextColor),
                      border: const UnderlineInputBorder(),
                    ),
                    controller: titleController,
                  ),
                  const SizedBox(height: 4),
                  Text("$titleLength characters", style: TextStyle(color: subTextColor, fontSize: 12)),
                  const SizedBox(height: 12),
                  TextField(
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      hintText: "Description",
                      hintStyle: TextStyle(color: subTextColor),
                      border: const UnderlineInputBorder(),
                    ),
                    maxLines: 5,
                    controller: textController,
                  ),
                  const SizedBox(height: 4),
                  Text("$descriptionLength characters", style: TextStyle(color: subTextColor, fontSize: 12)),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _pickDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: subTextColor.withOpacity(0.5)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: subTextColor,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                            style: TextStyle(color: textColor),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Tags", style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: _availableTags.map((tag) {
                        final isSelected = _selectedTags.contains(tag);
                        return FilterChip(
                          label: Text(tag),
                          selected: isSelected,
                          onSelected: (bool selected) {
                            setState(() {
                              if (selected) {
                                _selectedTags.add(tag);
                              } else {
                                _selectedTags.remove(tag);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade200,
                        foregroundColor: Colors.black87,
                      ),
                      onPressed: () {
                        final title = titleController.text.trim();
                        final txt = textController.text.trim();
                        if (title.isNotEmpty) {
                          var newEntry = Entry(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            title: title,
                            text: txt,
                            date: _selectedDate,
                            tags: _selectedTags.toList(),
                          );
                          Navigator.pop(context, newEntry);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Title cannot be empty"),
                            ),
                          );
                        }
                      },
                      child: const Text("SAVE MEMORY"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
