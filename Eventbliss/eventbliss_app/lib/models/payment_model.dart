class PaymentModel {
  final int paymentId;
  final int bookingId;
  final String eventName;
  final String eventImage;
  final int ticketCount;
  final double totalAmount;
  final String paymentStatus;
  final DateTime paymentDate;

  PaymentModel({
    required this.paymentId,
    required this.bookingId,
    required this.eventName,
    required this.eventImage,
    required this.ticketCount,
    required this.totalAmount,
    required this.paymentStatus,
    required this.paymentDate,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      paymentId: json['paymentId'],
      bookingId: json['bookingId'],
      eventName: json['eventName'] ?? 'Unknown Event',
      eventImage: json['eventImage'] ?? '',
      ticketCount: json['ticketCount'] ?? 0,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      paymentStatus: json['paymentStatus'] ?? 'PENDING',
      paymentDate: DateTime.parse(json['paymentDate']),
    );
  }
}
