import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../providers/event_provider.dart';
import '../../widgets/user_bottom_navbar.dart';

class AllEventsScreen extends StatefulWidget {
  const AllEventsScreen({super.key});

  @override
  State<AllEventsScreen> createState() => _AllEventsScreenState();
}

class _AllEventsScreenState extends State<AllEventsScreen> {
  String _searchQuery = "";
  int _currentIndex = 1;

  // 🎨 Theme colors
  final Color purpleTone = const Color(0xFF8E7BFF);
  final Color blueTone = const Color(0xFF6EC6FF);
  final Color bgLight = const Color(0xFFF6F7FB);

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<EventProvider>().initHome());
  }

  String _formatUrl(String? url) {
    if (url == null || url.isEmpty) return "https://via.placeholder.com/300";
    if (url.startsWith("http")) return url;
    const String host =
        kIsWeb ? "http://localhost:8080" : "http://10.0.2.2:8080";
    return "$host$url";
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "Unknown Date";
    return DateFormat('MMM d, yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();
    final filteredEvents = eventProvider.allEvents
        .where((e) =>
            e.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: bgLight,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            const SizedBox(height: 8),
            eventProvider.isLoading
                ? const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                : filteredEvents.isEmpty
                    ? const Expanded(
                        child: Center(child: Text("No events found 😔")),
                      )
                    : Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.64,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                          itemCount: filteredEvents.length,
                          itemBuilder: (context, index) =>
                              _buildEventCard(filteredEvents[index]),
                        ),
                      ),
          ],
        ),
      ),
      bottomNavigationBar: UserBottomNavBar(
        currentIndex: _currentIndex,
        onTabChanged: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/user_dashboard');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/all_events');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/payment_history');
          }
        },
      ),
    );
  }

  // 🔍 Search Bar
  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          purpleTone.withOpacity(0.12),
          blueTone.withOpacity(0.12)
        ]),
        borderRadius: BorderRadius.circular(18),
      ),
      child: TextField(
        onChanged: (val) => setState(() => _searchQuery = val),
        decoration: const InputDecoration(
          hintText: "Search events...",
          border: InputBorder.none,
          icon: Icon(Icons.search),
        ),
      ),
    );
  }

  // 🎟️ Event Card
  Widget _buildEventCard(EventModel event) {
    final bool isSoldOut = event.availableTickets <= 0;

    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(context, '/event_details', arguments: event),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              blueTone.withOpacity(0.08),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🖼️ Image
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(22)),
                  child: Image.network(
                    _formatUrl(event.imageUrl),
                    height: 130,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: () {
                      context
                          .read<EventProvider>()
                          .toggleFavorite(event.id);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        event.isFavorited
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 18,
                        color:
                            event.isFavorited ? Colors.red : purpleTone,
                      ),
                    ),
                  ),
                ),
                if (isSoldOut)
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.vertical(
                            top: Radius.circular(22)),
                      ),
                      child: const Center(
                        child: Text(
                          "SOLD OUT",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // 📄 Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.calendar_month,
                          size: 13, color: blueTone),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(event.eventDate),
                        style: const TextStyle(
                            fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "LKR ${event.price.toInt()}",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: purpleTone),
                  ),
                  const SizedBox(height: 10),

                  // 🎯 Button
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [purpleTone, blueTone]),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text(
                        "View Details",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
