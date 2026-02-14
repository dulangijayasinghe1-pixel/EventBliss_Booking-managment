import 'package:flutter/material.dart';
import 'models/event_model.dart';

// ================= AUTH =================
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/otp_verify_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/reset_password.dart';
import 'screens/auth/change_password_screen.dart';

// ================= USER =================
import 'screens/user/user_dashboard_screen.dart';
import 'screens/user/all_event_screen.dart';
import 'screens/user/booking_screen.dart';
import 'screens/user/payment_screen.dart';            // ✅ PAYMENT SCREEN
import 'screens/user/my_booking_screen.dart';         // ✅ MY BOOKINGS
import 'screens/user/payment_history_screen.dart';    // ✅ PAYMENT HISTORY
import 'screens/user/favourite_screen.dart';
import 'screens/user/event_details_screen.dart';

// ================= ADMIN =================
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/manage_events_screen.dart';
import 'screens/admin/add_event_screen.dart';
import 'screens/admin/update_event_screen.dart';
import 'screens/admin/all_bookings_screen.dart';

// ================= COMMON / GUEST =================
import 'screens/guest/home_guest_screen.dart';
import 'screens/common/splash_screen.dart';

class AppRoutes {
  // ================= ROUTE NAMES =================
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const otpVerify = '/otp_verify';
  static const forgotPassword = '/forgot';
  static const resetPassword = '/reset';
  static const changePassword = '/change_password';

  static const guestHome = '/guest_home';

  // USER
  static const userDashboard = '/user_dashboard';
  static const allEvents = '/all_events';
  static const eventDetails = '/event_details';
  static const booking = '/booking';
  static const payment = '/payment';                   // ✅ ADDED
  static const myBookings = '/my_bookings';
  static const paymentHistory = '/payment_history';
  static const favorites = '/favorites';

  // ADMIN
  static const adminDashboard = '/admin_dashboard';
  static const manageEvents = '/manage_events';
  static const allBookings = '/all_bookings';
  static const addEvent = '/add_event';
  static const updateEvent = '/update_event';

  // ================= ROUTES MAP =================
  static Map<String, WidgetBuilder> routes = {
    // -------- Splash --------
    splash: (_) => const SplashScreen(),

    // -------- Auth --------
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    forgotPassword: (_) => const ForgotPasswordScreen(),
    changePassword: (_) => const ChangePasswordScreen(),
    guestHome: (_) => const GuestHomeScreen(),

    otpVerify: (context) {
      final email =
          ModalRoute.of(context)?.settings.arguments as String? ?? "";
      return OtpVerifyScreen(email: email);
    },

    resetPassword: (context) {
      final email =
          ModalRoute.of(context)?.settings.arguments as String? ?? "";
      return ResetPasswordScreen(email: email);
    },

    // -------- User --------
    userDashboard: (_) => const UserDashboard(),
    allEvents: (_) => const AllEventsScreen(),
    favorites: (_) => const FavoritesScreen(),

    eventDetails: (context) {
      final event =
          ModalRoute.of(context)?.settings.arguments as EventModel?;
      return event != null
          ? EventDetailsScreen(event: event)
          : const AllEventsScreen();
    },

    // Booking (ticket selection)
    booking: (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final event = args?['event'] as EventModel?;
      if (event == null) return const AllEventsScreen();
      return BookingScreen(event: event);
    },

    // ✅ PAYMENT SCREEN (checkout / confirm)
    payment: (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return PaymentScreen(data: args ?? {});
    },

    // My Bookings
    myBookings: (_) => const MyBookingsScreen(),

    // Payment History
    paymentHistory: (_) => const PaymentHistoryScreen(),

    // -------- Admin --------
    adminDashboard: (_) => const AdminDashboard(),
    manageEvents: (_) => const ManageEventsScreen(),
    allBookings: (_) => const AllBookingsScreen(),
    addEvent: (_) => const AddEventScreen(),

    updateEvent: (context) {
      final event =
          ModalRoute.of(context)?.settings.arguments as EventModel?;
      return event != null
          ? UpdateEventScreen(event: event)
          : const ManageEventsScreen();
    },
  };
}
