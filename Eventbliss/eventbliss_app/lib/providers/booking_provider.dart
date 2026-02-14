import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../models/payment_model.dart';
import '../services/booking_service.dart';
import '../services/payment_service.dart';

class BookingProvider with ChangeNotifier {
  final BookingService _bookingService = BookingService();
  final PaymentService _paymentService = PaymentService();

  List<BookingModel> _userBookings = [];
  bool _isLoading = false;

  List<BookingModel> get userBookings => _userBookings;
  bool get isLoading => _isLoading;

  // =========================================================
  // 1️⃣ FETCH BOOKINGS FOR LOGGED-IN USER
  // =========================================================
  Future<void> fetchUserBookings() async {
    _setLoading(true);

    try {
      final response = await _bookingService.getMyBookings();

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        _userBookings =
            data.map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
                .toList();
      } else {
        debugPrint("Failed to fetch user bookings: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error fetching user bookings: $e");
    } finally {
      _setLoading(false);
    }
  }

  // =========================================================
  // 2️⃣ FETCH ALL BOOKINGS (ADMIN)
  // =========================================================
  Future<void> fetchAllBookings() async {
    _setLoading(true);

    try {
      final response = await _bookingService.adminGetAllBookings();

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        _userBookings =
            data.map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
                .toList();
      } else {
        debugPrint("Failed to fetch all bookings: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error fetching all bookings: $e");
    } finally {
      _setLoading(false);
    }
  }

  // =========================================================
  // 3️⃣ CREATE BOOKING → RETURNS bookingId
  // =========================================================
  Future<int?> placeBooking(int eventId, int ticketCount) async {
    _setLoading(true);

    try {
      final response = await _bookingService.createBooking(eventId, ticketCount);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final int bookingId = data['id'] as int;
        debugPrint("Booking created with ID: $bookingId");

        // Refresh user bookings
        await fetchUserBookings();

        return bookingId;
      } else {
        debugPrint("Booking failed: ${response.body}");
        return null;
      }
    } catch (e) {
      debugPrint("Booking error: $e");
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // =========================================================
  // 4️⃣ CONFIRM MANUAL PAYMENT FOR A BOOKING
  // =========================================================
  Future<bool> confirmPayment(int bookingId) async {
    _setLoading(true);

    try {
      final response = await _paymentService.confirmPayment(bookingId);

      if (response.statusCode == 200) {
        debugPrint("Payment confirmed for booking: $bookingId");

        // Refresh bookings after successful payment
        await fetchUserBookings();

        return true;
      } else {
        debugPrint("Payment confirmation failed: ${response.body}");
        return false;
      }
    } catch (e) {
      debugPrint("Error confirming payment: $e");
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // =========================================================
  // 5️⃣ GET PAYMENT HISTORY FOR LOGGED-IN USER
  // =========================================================
  Future<List<PaymentModel>> getPaymentHistory() async {
    _setLoading(true);

    try {
      final response = await _paymentService.getPaymentHistory();

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data
            .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        debugPrint("Failed to fetch payment history: ${response.body}");
        return [];
      }
    } catch (e) {
      debugPrint("Error fetching payment history: $e");
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // =========================================================
  // PRIVATE METHOD TO HANDLE LOADING STATE
  // =========================================================
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
