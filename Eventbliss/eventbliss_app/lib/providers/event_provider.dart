import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';
import 'package:http/http.dart' as http;

class EventProvider with ChangeNotifier {
  final EventService _eventService = EventService();

  List<EventModel> _allEvents = [];
  List<EventModel> _upcomingEvents = [];
  bool _isLoading = false;

  List<EventModel> get allEvents => _allEvents;
  List<EventModel> get upcomingEvents => _upcomingEvents;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearData() {
    _allEvents = [];
    _upcomingEvents = [];
    notifyListeners();
  }

  /// Initialize Home: fetch events + load favorites from local storage
  Future<void> initHome() async {
    _setLoading(true);
    await fetchAllEvents();
    await fetchUpcoming();
    await _loadFavoritesFromPrefs();
    _setLoading(false);
  }

  Future<void> fetchAllEvents() async {
    try {
      final response = await _eventService.getAllEvents();
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        _allEvents = data.map((e) => EventModel.fromJson(e)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Provider Error (fetchAllEvents): $e");
    }
  }

  Future<void> fetchUpcoming() async {
    try {
      final response = await _eventService.getUpcomingEvents();
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        _upcomingEvents = data.map((e) => EventModel.fromJson(e)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Provider Error (fetchUpcoming): $e");
    }
  }

  // --- FAVORITE LOGIC ---
  Future<void> toggleFavorite(int eventId) async {
    final index = _allEvents.indexWhere((e) => e.id == eventId);
    if (index != -1) {
      final event = _allEvents[index];
      final bool newStatus = !event.isFavorited;

      // Update in allEvents
      _allEvents[index] = event.copyWith(
        isFavorited: newStatus,
        favoriteCount: newStatus
            ? event.favoriteCount + 1
            : (event.favoriteCount > 0 ? event.favoriteCount - 1 : 0),
      );

      // Update in upcomingEvents if exists
      final upcomingIdx = _upcomingEvents.indexWhere((e) => e.id == eventId);
      if (upcomingIdx != -1) _upcomingEvents[upcomingIdx] = _allEvents[index];

      notifyListeners();

      // Save favorites locally
      await _saveFavoritesToPrefs();

      try {
        final response = await _eventService.toggleFavorite(eventId);
        if (response.statusCode != 200) {
          await fetchAllEvents();
        }
      } catch (e) {
        await fetchAllEvents();
      }
    }
  }

  Future<void> _saveFavoritesToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteIds =
        _allEvents.where((e) => e.isFavorited).map((e) => e.id.toString()).toList();
    await prefs.setStringList('favoriteEvents', favoriteIds);
  }

  Future<void> _loadFavoritesFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteIds = prefs.getStringList('favoriteEvents') ?? [];
    if (favoriteIds.isNotEmpty) {
      final favSet = favoriteIds.map(int.parse).toSet();
      _allEvents = _allEvents
          .map((e) => e.copyWith(isFavorited: favSet.contains(e.id)))
          .toList();
      _upcomingEvents = _upcomingEvents
          .map((e) => e.copyWith(isFavorited: favSet.contains(e.id)))
          .toList();
      notifyListeners();
    }
  }

  // --- ADMIN METHODS ---
  Future<bool> updateEvent(int id, Map<String, dynamic> data, dynamic image) async {
    _setLoading(true);
    try {
      final streamedResponse = await _eventService.updateEvent(id, data, image);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        await fetchAllEvents();
        await fetchUpcoming();
        return true;
      }
    } catch (e) {
      debugPrint("Provider: updateEvent Error -> $e");
    } finally {
      _setLoading(false);
    }
    return false;
  }

  Future<bool> createEvent(Map<String, dynamic> data, dynamic image) async {
    _setLoading(true);
    try {
      final streamedResponse = await _eventService.createEvent(data, image);
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchAllEvents();
        return true;
      }
    } catch (e) {
      debugPrint("Provider Error: $e");
    } finally {
      _setLoading(false);
    }
    return false;
  }

  Future<bool> deleteEvent(int id) async {
    try {
      final response = await _eventService.deleteEvent(id);
      if (response.statusCode == 200 || response.statusCode == 204) {
        _allEvents.removeWhere((e) => e.id == id);
        _upcomingEvents.removeWhere((e) => e.id == id);
        notifyListeners();
        await _saveFavoritesToPrefs(); // Update local storage
        return true;
      }
    } catch (e) {
      debugPrint("Provider Error: $e");
    }
    return false;
  }
}
