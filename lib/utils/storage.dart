import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/entry.dart';

const _key = 'entries';
const _searchKey = 'last_searches';
const _tagsKey = 'custom_tags';
const _reminderEnabledKey = 'reminder_enabled';
const _reminderHourKey = 'reminder_hour';
const _reminderMinuteKey = 'reminder_minute';
const _themeKey = 'is_dark_mode';

// Save theme preference
Future<void> saveThemeMode(bool isDarkMode) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_themeKey, isDarkMode);
}

// Load theme preference
Future<bool> loadThemeMode() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_themeKey) ?? true; // Default to dark mode
}

// Save the full list of entries to the device
Future<void> saveEntries(List<Entry> entries) async {
  final prefs = await SharedPreferences.getInstance();
  final jsonList = entries.map((e) => jsonEncode(e.toJson())).toList();
  await prefs.setStringList(_key, jsonList);
}

// Load the full list of entries from the device
Future<List<Entry>> loadEntries() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonList = prefs.getStringList(_key) ?? [];
  return jsonList.map((s) => Entry.fromJson(jsonDecode(s))).toList();
}

// Save last 5 searches
Future<void> saveLastSearches(List<String> searches) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(_searchKey, searches);
}

// Load last searches
Future<List<String>> loadLastSearches() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getStringList(_searchKey) ?? [];
}

// Save tags
Future<void> saveTags(List<String> tags) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(_tagsKey, tags);
}

// Load tags
Future<List<String>> loadTags() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getStringList(_tagsKey) ?? [];
}

// Save reminder settings
Future<void> saveReminderSettings({required bool enabled, required int hour, required int minute}) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_reminderEnabledKey, enabled);
  await prefs.setInt(_reminderHourKey, hour);
  await prefs.setInt(_reminderMinuteKey, minute);
}

// Load reminder settings
Future<({bool enabled, int hour, int minute})> loadReminderSettings() async {
  final prefs = await SharedPreferences.getInstance();
  return (
    enabled: prefs.getBool(_reminderEnabledKey) ?? false,
    hour: prefs.getInt(_reminderHourKey) ?? 20,
    minute: prefs.getInt(_reminderMinuteKey) ?? 0,
  );
}

// Deprecated - keep for a moment to avoid immediate break if used elsewhere
Future<void> saveReminder(bool enabled) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_reminderEnabledKey, enabled);
}

Future<bool> loadReminder() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_reminderEnabledKey) ?? false;
}

// Clear all stored data
Future<void> clearAllData() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
}