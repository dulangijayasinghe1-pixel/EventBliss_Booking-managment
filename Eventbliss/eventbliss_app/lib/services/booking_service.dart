import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/api_endpoints.dart';
import 'base_service.dart';

class BookingService extends BaseService {
  Future<http.Response> createBooking(int eventId, int tickets) async {
    final headers = await getHeaders();
    return await http.post(
      Uri.parse(ApiEndpoints.bookings),
      headers: headers,
      body: jsonEncode({
        "eventId": eventId,
        "ticketCount": tickets,
      }),
    );
  }

  Future<http.Response> getMyBookings() async {
    return await http.get(
      Uri.parse(ApiEndpoints.myBookings),
      headers: await getHeaders(),
    );
  }

  Future<http.Response> adminGetAllBookings() async {
    return await http.get(
      Uri.parse(ApiEndpoints.bookings),
      headers: await getHeaders(),
    );
  }
}
