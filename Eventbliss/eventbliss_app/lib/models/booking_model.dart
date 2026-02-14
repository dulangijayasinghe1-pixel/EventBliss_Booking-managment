class BookingModel {
  final int bookingId;
  final String eventTitle;
  final String eventImage;
  final int ticketCount;
  final double totalPrice;
  final String status;
  final DateTime bookingDate;

  BookingModel({
    required this.bookingId,
    required this.eventTitle,
    required this.eventImage,
    required this.ticketCount,
    required this.totalPrice,
    required this.status,
    required this.bookingDate,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      bookingId: json['id'],
      eventTitle: json['eventTitle'] ?? 'Unknown Event',
      eventImage: json['eventImage'] ?? '',
      ticketCount: json['ticketCount'] ?? 0,
      totalPrice: (json['totalPrice'] as num).toDouble(),
      status: json['status'] ?? 'PENDING',
      bookingDate: DateTime.parse(json['bookingDate']),
    );
  }
}
