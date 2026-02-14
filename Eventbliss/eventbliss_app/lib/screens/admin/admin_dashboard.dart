import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:styled_widget/styled_widget.dart';

import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/event_provider.dart';
import '../../app_routes.dart';
import '../../widgets/admin_bottom_navbar.dart'; // ✅ New navbar

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _searchQuery = "";
  int _currentIndex = 0;

  // Theme colors
  final Color gradientStart = const Color(0xFF9575CD);
  final Color gradientEnd = const Color(0xFF5C7AEA);
  final Color surfaceDark = const Color(0xFF1A1D1E);
  final Color successGreen = const Color(0xFF10B981);
  final Color bgColor = const Color(0xFFF4F7FA);

  final List<LinearGradient> _cardGradients = [
    const LinearGradient(colors: [Color(0xFFEDE7F6), Color(0xFFD1C4E9)]),
    const LinearGradient(colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)]),
    const LinearGradient(colors: [Color(0xFFF3E5F5), Color(0xFFE1BEE7)]),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<BookingProvider>().fetchUserBookings();
        context.read<EventProvider>().fetchAllEvents();
      }
    });
  }

  String _formatUrl(String? url) {
    if (url == null || url.isEmpty) return "";
    if (url.startsWith("http")) return url;
    const String host = kIsWeb ? "http://localhost:8080" : "http://10.0.2.2:8080";
    final String cleanPath = url.startsWith('/') ? url : '/$url';
    return "$host$cleanPath";
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final bookingProvider = context.watch<BookingProvider>();
    final eventProvider = context.watch<EventProvider>();

    String adminName = authProvider.user?.fullName ?? "Admin";
    double totalIncome =
        bookingProvider.userBookings.fold(0, (sum, item) => sum + item.totalPrice);
    int totalBookings = bookingProvider.userBookings.length;

    final filteredEvents = eventProvider.allEvents
        .where((e) => e.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: bgColor,
      drawer: _buildDrawer(context, adminName, authProvider),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 70,
        leading: Icon(Icons.menu_open_rounded, color: surfaceDark, size: 28)
            .padding(all: 12)
            .decorated(color: Colors.white, borderRadius: BorderRadius.circular(12))
            .gestures(onTap: () => _scaffoldKey.currentState?.openDrawer())
            .padding(left: 20, top: 8, bottom: 8),
        title: TextField(
          controller: _searchController,
          onChanged: (val) => setState(() => _searchQuery = val),
          decoration: InputDecoration(
            hintText: "Search events...",
            prefixIcon: Icon(Icons.search_rounded, color: gradientStart),
            filled: true,
            fillColor: bgColor,
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ).height(45).padding(right: 15),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(adminName),
            _buildStatsGrid(totalIncome, totalBookings, filteredEvents.length),
            const SizedBox(height: 30),
            _buildSectionTitle(context),
            const SizedBox(height: 20),
            if (eventProvider.isLoading)
              const CircularProgressIndicator().center().padding(top: 50)
            else
              _buildEventList(filteredEvents),
            const SizedBox(height: 120),
          ],
        ),
      ),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: _currentIndex,
        onTabChanged: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) {
            // Insights/Dashboard
            Navigator.pushNamed(context, '/');
          } else if (index == 1) {
            // Manage Events
            Navigator.pushNamed(context, AppRoutes.manageEvents);
          } else if (index == 2) {
            // Add Event
            Navigator.pushNamed(context, AppRoutes.addEvent);
          }
        },
      ),
    );
  }

  Widget _buildHeader(String name) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 25),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                    color: gradientStart, borderRadius: BorderRadius.circular(10))),
            const SizedBox(width: 10),
            const Text("MANAGEMENT CONSOLE")
                .fontSize(12)
                .bold()
                .textColor(gradientStart)
                .letterSpacing(1.5),
          ]),
          const SizedBox(height: 8),
          ShaderMask(
            shaderCallback: (Rect bounds) {
              return LinearGradient(colors: [gradientStart, gradientEnd]).createShader(bounds);
            },
            child: Text(
              "Welcome, $name",
              style: const TextStyle(
                  fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ]),
      );

  Widget _buildStatsGrid(double income, int bookings, int eventCount) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 1.5,
          children: [
            _modernStatCard("Revenue", "LKR ${income.toInt()}", Icons.account_balance_wallet,
                gradientStart),
            _modernStatCard("Bookings", "$bookings", Icons.confirmation_num, successGreen),
            _modernStatCard("Events", "$eventCount", Icons.event_available, gradientEnd),
            _modernStatCard("Growth", "+18.2%", Icons.trending_up, Colors.orange),
          ],
        ),
      );

  Widget _buildSectionTitle(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Row(
          children: [
            const Text("Live Inventory").bold().fontSize(20).textColor(surfaceDark),
            const Spacer(),
            const Text("Manage All")
                .textColor(gradientStart)
                .fontSize(13)
                .bold()
                .gestures(onTap: () => Navigator.pushNamed(context, AppRoutes.manageEvents)),
          ],
        ),
      );

  Widget _buildEventList(List<EventModel> events) => SizedBox(
        height: 400,
        child: ListView.builder(
          padding: const EdgeInsets.only(left: 25, right: 10),
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: events.length,
          itemBuilder: (context, index) => _eventCard(events[index], index),
        ),
      );

  Widget _eventCard(EventModel event, int index) {
    final gradient = _cardGradients[index % _cardGradients.length];
    final fullImageUrl = _formatUrl(event.imageUrl);
    String formattedDate = DateFormat('EEE, MMM d').format(event.eventDate);
    String formattedTime = DateFormat('hh:mm a').format(event.eventDate);

    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 20, bottom: 20, top: 5),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
              color: surfaceDark.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 8))
        ],
      ),
      child: Column(children: [
        Stack(children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: Image.network(
              fullImageUrl,
              height: 170,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (ctx, err, stack) =>
                  Container(height: 170, color: Colors.grey[200], child: const Icon(Icons.broken_image)),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration:
                  BoxDecoration(color: successGreen, borderRadius: BorderRadius.circular(8)),
              child: const Text("LIVE").fontSize(10).bold().textColor(Colors.white),
            ),
          )
        ]),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis)
                    .bold()
                    .fontSize(17)
                    .textColor(surfaceDark),
                const SizedBox(height: 6),
                _iconInfo(Icons.calendar_month, formattedDate, gradientStart),
                const SizedBox(height: 4),
                _iconInfo(Icons.access_time_rounded, formattedTime, Colors.grey),
                const Spacer(),
                const Divider(color: Colors.black12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("LKR ${event.price.toInt()}")
                        .bold()
                        .fontSize(16)
                        .textColor(gradientStart),
                    const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.grey),
                  ],
                ),
              ],
            ),
          ),
        )
      ]),
    ).gestures(onTap: () => Navigator.pushNamed(context, '/event_details', arguments: event));
  }

  Widget _iconInfo(IconData icon, String text, Color color) => Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(text)
              .fontSize(11)
              .textColor(color == gradientStart ? Colors.grey[700]! : color),
        ],
      );

  Widget _modernStatCard(String label, String value, IconData icon, Color color) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: color.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 10),
            Text(value).bold().fontSize(16).textColor(surfaceDark),
            Text(label).fontSize(10).textColor(Colors.grey[600]!).bold(),
          ],
        ),
      );

  Widget _buildDrawer(BuildContext context, String name, AuthProvider auth) => Drawer(
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.horizontal(right: Radius.circular(25))),
        child: Column(children: [
          const SizedBox(height: 60),
          CircleAvatar(
            radius: 35,
            backgroundColor: bgColor,
            child: ShaderMask(
              shaderCallback: (bounds) =>
                  LinearGradient(colors: [gradientStart, gradientEnd]).createShader(bounds),
              child: Text(name.isNotEmpty ? name[0].toUpperCase() : "A",
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 15),
          Text(name, textAlign: TextAlign.center).bold().fontSize(18).textColor(gradientStart),
          const Text("System Administrator").fontSize(11).textColor(Colors.grey),
          const SizedBox(height: 30),
          const Divider(),
          _drawerItem(Icons.grid_view_rounded, "Dashboard", true),
          _drawerItem(Icons.receipt_long_rounded, "Total Bookings", false,
              () => Navigator.pushNamed(context, AppRoutes.allBookings)),
          _drawerItem(Icons.settings_outlined, "Security Settings", false,
              () => Navigator.pushNamed(context, AppRoutes.changePassword)),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            title: const Text("Sign Out").textColor(Colors.redAccent).bold(),
            onTap: () async {
              await auth.logout();
              if (context.mounted) Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
            },
          ).padding(bottom: 20),
        ]),
      );

  Widget _drawerItem(IconData icon, String title, bool isSelected, [VoidCallback? onTap]) =>
      ListTile(
        leading: Icon(icon, color: isSelected ? gradientStart : Colors.grey[600]),
        title: Text(title).bold().textColor(isSelected ? gradientStart : surfaceDark),
        onTap: onTap,
      );
}
