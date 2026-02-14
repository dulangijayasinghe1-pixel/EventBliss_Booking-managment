class ApiEndpoints {
  static const String baseUrl = "http://localhost:8080/api";

  // ---------- AUTH ----------
  static const String login = "$baseUrl/auth/login";
  static const String register = "$baseUrl/auth/register";
  static const String verifyOtp = "$baseUrl/auth/verify-otp";
  static const String forgotPassword = "$baseUrl/auth/forgot-password";
  static const String resetPassword = "$baseUrl/auth/reset-password";
  static const String changePassword = "$baseUrl/auth/change-password";
  static const String logout = "$baseUrl/auth/logout";

  // ---------- EVENTS ----------
  static const String events = "$baseUrl/events";
  static const String allEvents = "$baseUrl/events/all";
  static const String searchEvents = "$baseUrl/events/search";
  static const String upcomingEvents = "$baseUrl/events/upcoming";
  static const String topEvents = "$baseUrl/events/top";

  // Favorite endpoint
  static String favoriteEvent(int eventId) => "$baseUrl/events/$eventId/favorite";

  // ---------- BOOKINGS ----------
  static const String bookings = "$baseUrl/bookings";
  static const String myBookings = "$baseUrl/bookings/my";

  // ---------- PAYMENTS ----------
  static const String payments = "$baseUrl/payments";

  // Payment confirm for a specific booking
  static String confirmPayment(int bookingId) => "$baseUrl/payments/confirm/$bookingId";

  // Payment history for logged-in user
  static const String paymentHistory = "$baseUrl/payments/history";
}
