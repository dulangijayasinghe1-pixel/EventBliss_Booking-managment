import 'package:http/http.dart' as http;
import '../core/api_endpoints.dart';
import 'base_service.dart';

class PaymentService extends BaseService {
  Future<http.Response> confirmPayment(int bookingId) async {
    return await http.post(
      Uri.parse(ApiEndpoints.confirmPayment(bookingId)),
      headers: await getHeaders(),
    );
  }

  Future<http.Response> getPaymentHistory() async {
    return await http.get(
      Uri.parse(ApiEndpoints.paymentHistory),
      headers: await getHeaders(),
    );
  }
}
