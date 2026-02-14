import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/payment_model.dart';
import '../services/payment_service.dart';

class PaymentProvider with ChangeNotifier {
  final PaymentService _service = PaymentService();

  List<PaymentModel> _payments = [];
  bool _isLoading = false;

  List<PaymentModel> get payments => _payments;
  bool get isLoading => _isLoading;

  Future<void> loadPayments() async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _service.getPaymentHistory();
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List;
        _payments = data.map((e) => PaymentModel.fromJson(e)).toList();
      } else {
        debugPrint("Failed to load payments: ${res.body}");
      }
    } catch (e) {
      debugPrint("Error fetching payments: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> confirmPayment(int bookingId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _service.confirmPayment(bookingId);
      if (res.statusCode == 200) {
        await loadPayments();
        return true;
      }
      debugPrint("Payment confirm failed: ${res.body}");
      return false;
    } catch (e) {
      debugPrint("Error confirming payment: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
