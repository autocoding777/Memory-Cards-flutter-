import 'package:flutter/material.dart';
import 'package:memory_cards/utils/storage.dart';
import 'package:memory_cards/main.dart';

// in settings there will be option to add e tags, about description and maybe theme
import 'package:memory_cards/data/sample_entries.dart';




class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _tagController = TextEditingController();
  bool _remindersEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _isDarkMode = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final savedTags = await loadTags();
    final reminder = await loadReminderSettings();
    
    setState(() {
      if (savedTags.isNotEmpty) {
        availableTags = savedTags;
      }
      _remindersEnabled = reminder.enabled;
      _reminderTime = TimeOfDay(hour: reminder.hour, minute: reminder.minute);
      // Sync local switch with global theme state
      _isDarkMode = themeNotifier.value == ThemeMode.dark;
    });
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: Colors.blue.shade200,
              surface: Colors.grey.shade900,
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: Colors.grey.shade900,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _reminderTime) {
      setState(() {
        _reminderTime = picked;
      });

    }
  }

  void _showAddTagDialog() async {
    final String? newTag = await showDialog<String>(
      context: context,
      builder: (context) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: ColorScheme.dark(
            primary: Colors.blue.shade200,
            surface: Colors.grey.shade900,
          ),
        ),
        child: AlertDialog(
          backgroundColor: Colors.grey.shade900,
          title: const Text(
            'Add New Tag',
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: _tagController,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Tag name',
              hintStyle: TextStyle(color: Colors.white54),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white24),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.blue),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _tagController.clear();
                Navigator.pop(context);
              },
              child: const Text(
                'CANCEL',
                style: TextStyle(color: Colors.white54),
              ),
            ),
            TextButton(
              onPressed: () {
                final tag = _tagController.text.trim();
                Navigator.pop(context, tag);
                _tagController.clear();
              },
              child: Text('ADD', style: TextStyle(color: Colors.blue.shade200)),
            ),
          ],
        ),
      ),
    );

    if (newTag != null && newTag.isNotEmpty && !availableTags.contains(newTag)) {
      setState(() {
        availableTags.add(newTag);
      });
      await saveTags(availableTags);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "About the App",
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card.outlined(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Memory Cards 1.0 helps you capture and relive special moments from your Erasmus+ journey. "
                  "Created as part of the project program, it offers a simple way to save and revisit your experiences.",
                  style: TextStyle(color: textColor, height: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Tags Management",
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card.outlined(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Available Tags",
                      style: TextStyle(color: subTextColor, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: availableTags.map((tag) {
                        return Chip(
                          label: Text(tag),
                          labelStyle: TextStyle(color: isDark ? Colors.white : Colors.black),
                          side: BorderSide(color: Colors.blue.shade200),
                          deleteIcon: Icon(Icons.close, size: 14, color: subTextColor),
                          onDeleted: () async {
                            setState(() {
                              availableTags.remove(tag);
                            });
                            await saveTags(availableTags);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _showAddTagDialog,
                      icon: Icon(
                        Icons.add,
                        size: 18,
                        color: textColor,
                      ),
                      label: Text(
                        "Add tag",
                        style: TextStyle(color: textColor),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.blue.shade200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Notifications",
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card.outlined(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(
                      "Daily Reminder",
                      style: TextStyle(color: textColor),
                    ),
                    subtitle: Text(
                      "Get notified to capture a new memory every day",
                      style: TextStyle(color: subTextColor, fontSize: 12),
                    ),
                    value: _remindersEnabled,
                    activeColor: Colors.blue.shade200,
                    onChanged: (bool value) async {
                      setState(() {
                        _remindersEnabled = value;
                      });

                      await saveReminderSettings(
                        enabled: value,
                        hour: _reminderTime.hour,
                        minute: _reminderTime.minute,
                      );
                    },
                  ),
                  if (_remindersEnabled)
                    ListTile(
                      title: Text(
                        "Reminder Time",
                        style: TextStyle(color: textColor),
                      ),
                      trailing: TextButton(
                        onPressed: () async {
                          await _selectTime();
                          if (mounted) {
                            await saveReminderSettings(
                              enabled: _remindersEnabled,
                              hour: _reminderTime.hour,
                              minute: _reminderTime.minute,
                            );
                          }
                        },
                        child: Text(
                          _reminderTime.format(context),
                          style: TextStyle(
                            color: Colors.blue.shade200,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Appearance",
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card.outlined(
              child: SwitchListTile(
                secondary: Icon(
                  _isDarkMode ? Icons.dark_mode : Icons.light_mode,
                  color: _isDarkMode ? Colors.blue.shade200 : Colors.amber,
                ),
                title: Text(
                  "Dark Mode",
                  style: TextStyle(color: textColor),
                ),
                subtitle: Text(
                  _isDarkMode ? "Currently using Dark Theme" : "Currently using Light Theme",
                  style: TextStyle(color: subTextColor, fontSize: 12),
                ),
                value: _isDarkMode,
                activeColor: Colors.blue.shade200,
                onChanged: (bool value) async {
                  setState(() {
                    _isDarkMode = value;
                  });
                  // Update the global theme state
                  themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
                  // Persist the choice
                  await saveThemeMode(value);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
