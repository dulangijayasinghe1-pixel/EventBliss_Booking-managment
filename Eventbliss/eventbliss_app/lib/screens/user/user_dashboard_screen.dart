import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../providers/event_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/event_model.dart';
import '../../app_routes.dart';
import '../../widgets/user_bottom_navbar.dart'; // ✅ Import the navbar widget

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  String _searchQuery = "";
  int _currentIndex = 0;

  final Color purpleTone = const Color(0xFF9575CD);
  final Color blueTone = const Color(0xFF5C7AEA);
  final Color bgLight = const Color(0xFFF8F9FD);

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<EventProvider>().initHome());
  }

  String _formatUrl(String? url) {
    if (url == null || url.isEmpty) return "https://via.placeholder.com/300";
    if (url.startsWith("http")) return url;
    const String host = kIsWeb ? "http://localhost:8080" : "http://10.0.2.2:8080";
    return "$host$url";
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();
    final authProvider = context.watch<AuthProvider>();

    final filteredEvents = eventProvider.allEvents
        .where((e) => e.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: bgLight,
        title: const Text("Discover Events").bold().textColor(purpleTone),
        iconTheme: IconThemeData(color: purpleTone),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              icon: Icon(Icons.notifications_none_rounded, color: purpleTone),
              onPressed: () => debugPrint("Notifications Pressed"),
            ),
          ),
        ],
      ),
      drawer: _buildUserDrawer(context, authProvider),
      body: eventProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => eventProvider.initHome(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Hi, ${authProvider.user?.fullName ?? 'User'}")
                        .bold()
                        .fontSize(26)
                        .padding(top: 10),
                    const Text("Ready to book your next event?")
                        .fontSize(14)
                        .textColor(Colors.grey)
                        .padding(bottom: 20),
                    _buildModernSearchBar(),
                    const SizedBox(height: 25),
                    _sectionHeader("Upcoming Events",
                        () => Navigator.pushNamed(context, AppRoutes.allEvents)),
                    const SizedBox(height: 15),
                    if (filteredEvents.isEmpty)
                      const Text("No events found").center().padding(top: 50)
                    else
                      ...filteredEvents.map((event) => _buildEventCard(event)),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: UserBottomNavBar(
        currentIndex: _currentIndex,
        onTabChanged: (index) {
          setState(() => _currentIndex = index);
          if (index == 1) {
            Navigator.pushNamed(context, AppRoutes.allEvents);
          } else if (index == 2) {
            Navigator.pushNamed(context, AppRoutes.paymentHistory); // ✅ Bookings tab
          }
        },
      ),
    );
  }

  Widget _buildEventCard(EventModel event) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(_formatUrl(event.imageUrl),
                width: 80, height: 80, fit: BoxFit.cover),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title).bold().fontSize(16),
                Text(event.location,
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("LKR ${event.price.toInt()}").bold().textColor(blueTone),
                    IconButton(
                      icon: Icon(
                        event.isFavorited ? Icons.favorite : Icons.favorite_border,
                        color: event.isFavorited ? Colors.red : Colors.grey,
                      ),
                      onPressed: () =>
                          context.read<EventProvider>().toggleFavorite(event.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).gestures(
        onTap: () => Navigator.pushNamed(context, '/event_details', arguments: event));
  }

  Widget _buildModernSearchBar() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)]),
        child: TextField(
          onChanged: (val) => setState(() => _searchQuery = val),
          decoration: InputDecoration(
              hintText: "Search events...",
              icon: Icon(Icons.search, color: purpleTone),
              border: InputBorder.none),
        ),
      );

  Widget _sectionHeader(String title, VoidCallback onSeeAll) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title).bold().fontSize(18),
          const Text("See All").textColor(blueTone).bold().gestures(onTap: onSeeAll),
        ],
      );

  Widget _buildUserDrawer(BuildContext context, AuthProvider auth) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
                gradient: LinearGradient(colors: [purpleTone, blueTone])),
            accountName: Text(auth.user?.fullName ?? "User").bold(),
            accountEmail: Text(auth.user?.email ?? ""),
            currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: purpleTone, size: 40)),
          ),
          ListTile(
            leading: Icon(Icons.favorite_rounded, color: purpleTone),
            title: const Text("My Favorites"),
            onTap: () => Navigator.pushNamed(context, AppRoutes.favorites),
          ),
          ListTile(
            leading: Icon(Icons.confirmation_number_rounded, color: purpleTone),
            title: const Text("My Bookings"),
            onTap: () => Navigator.pushNamed(context, AppRoutes.myBookings),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.lock_outline_rounded),
            title: const Text("Change Password"),
            onTap: () => Navigator.pushNamed(context, AppRoutes.changePassword),
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () async {
              await auth.logout();
              if (context.mounted) {
                context.read<EventProvider>().clearData();
                Navigator.pushNamedAndRemoveUntil(
                    context, AppRoutes.login, (r) => false);
              }
            },
          ).padding(bottom: 20),
        ],
      ),
    );
  }
}
