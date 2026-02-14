import 'dart:convert';
import 'package:flutter/foundation.dart'; 
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../core/api_endpoints.dart';
import 'base_service.dart';

class EventService extends BaseService {
  
  // -------------------------------------------------------------------------
  // READ METHODS
  // -------------------------------------------------------------------------

  Future<http.Response> getAllEvents() async {
    return await http.get(Uri.parse(ApiEndpoints.allEvents), headers: await getHeaders());
  }

  Future<http.Response> getUpcomingEvents() async {
    return await http.get(Uri.parse(ApiEndpoints.upcomingEvents), headers: await getHeaders());
  }

  Future<http.Response> searchEvents(String query) async {
    return await http.get(
      Uri.parse("${ApiEndpoints.events}/search?query=$query"), 
      headers: await getHeaders()
    );
  }

  // -------------------------------------------------------------------------
  // WRITE METHODS
  // -------------------------------------------------------------------------

  Future<http.Response> toggleFavorite(int eventId) async {
    return await http.post(
      Uri.parse(ApiEndpoints.favoriteEvent(eventId)),
      headers: await getHeaders(),
    );
  }

  Future<http.StreamedResponse> createEvent(Map<String, dynamic> eventData, dynamic imageFile) async {
    var request = http.MultipartRequest('POST', Uri.parse(ApiEndpoints.events));
    request.headers.addAll(await getHeaders());

    request.files.add(http.MultipartFile.fromString(
      'event',
      jsonEncode(eventData),
      contentType: MediaType('application', 'json'),
    ));

    if (imageFile != null) await _attachImage(request, imageFile);
    return await request.send();
  }

  Future<http.StreamedResponse> updateEvent(int id, Map<String, dynamic> eventData, dynamic imageFile) async {
    var request = http.MultipartRequest('PUT', Uri.parse("${ApiEndpoints.events}/$id"));
    request.headers.addAll(await getHeaders());

    request.files.add(http.MultipartFile.fromString(
      'event',
      jsonEncode(eventData),
      contentType: MediaType('application', 'json'),
    ));

    if (imageFile != null) await _attachImage(request, imageFile);
    return await request.send();
  }

  Future<http.Response> deleteEvent(int id) async {
    return await http.delete(Uri.parse("${ApiEndpoints.events}/$id"), headers: await getHeaders());
  }

  // -------------------------------------------------------------------------
  // HELPER METHODS
  // -------------------------------------------------------------------------

  Future<void> _attachImage(http.MultipartRequest request, dynamic imageFile) async {
    if (kIsWeb) {
      final bytes = await imageFile.readAsBytes();
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: 'upload_${DateTime.now().millisecondsSinceEpoch}.jpg',
        contentType: MediaType('image', 'jpeg'),
      ));
    } else {
      request.files.add(await http.MultipartFile.fromPath(
        'image', 
        imageFile.path,
        contentType: MediaType('image', 'jpeg'), 
      ));
    }
  }
}
