import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../providers/event_provider.dart';
import '../../app_routes.dart';
import 'update_event_screen.dart';
import '../../widgets/admin_bottom_navbar.dart'; // ✅ New navbar import

class ManageEventsScreen extends StatefulWidget {
  const ManageEventsScreen({super.key});

  @override
  State<ManageEventsScreen> createState() => _ManageEventsScreenState();
}

class _ManageEventsScreenState extends State<ManageEventsScreen> {
  String _searchQuery = "";
  int _currentIndex = 1; // Navbar index for Manage Events

  // 🌈 Signature Colors
  final Color primaryPurple = const Color(0xFF9575CD);
  final Color lightBlue = const Color(0xFF81D4FA);
  final Color accentDark = const Color(0xFF5E35B1);

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<EventProvider>().fetchAllEvents());
  }

  String _formatUrl(String? url) {
    if (url == null || url.isEmpty) return "";
    if (url.startsWith("http")) return url;
    const String host = kIsWeb ? "http://localhost:8080" : "http://10.0.2.2:8080";
    return "$host$url";
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventProvider>();
    final filteredEvents = provider.allEvents
        .where((e) => e.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    double screenWidth = MediaQuery.of(context).size.width;
    bool isLargeScreen = screenWidth > 800;
    int crossAxisCount = screenWidth > 1200 ? 4 : (isLargeScreen ? 2 : 1);
    double aspectRatio = isLargeScreen ? 0.90 : 2.2;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 🌊 Wave Header
          ClipPath(
            clipper: ArtisticWaveClipper(),
            child: Container(
              height: h * 0.25,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [primaryPurple, lightBlue]),
              ),
            ),
          ),

          Column(
            children: [
              const SizedBox(height: 50),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
                    onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard),
                  ),
                  const Text("Event Inventory")
                      .bold()
                      .fontSize(22)
                      .textColor(Colors.white),
                  const SizedBox(width: 48),
                ],
              ).padding(horizontal: 10),

              const SizedBox(height: 20),

              _buildSearchBar(),

              const SizedBox(height: 10),

              provider.isLoading
                  ? const CircularProgressIndicator().center().expanded()
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: aspectRatio,
                      ),
                      itemCount: filteredEvents.length,
                      itemBuilder: (context, index) => _eventCard(filteredEvents[index], isLargeScreen),
                    ).expanded(),
            ],
          ),
        ],
      ),
      floatingActionButton: _glassButton(
        label: "Create New",
        icon: Icons.add_circle_outline,
        onTap: () => Navigator.pushNamed(context, AppRoutes.addEvent),
      ).padding(bottom: 10),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: _currentIndex,
        onTabChanged: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
          if (index == 1) Navigator.pushReplacementNamed(context, AppRoutes.manageEvents);
          if (index == 2) Navigator.pushNamed(context, AppRoutes.addEvent);
        },
      ),
    );
  }

  Widget _glassButton({required String label, required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [accentDark, primaryPurple]),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(color: accentDark.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(label.toUpperCase()).bold().fontSize(14).textColor(Colors.white).letterSpacing(1.1),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: "Search your events...",
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
          prefixIcon: Icon(Icons.search_rounded, color: primaryPurple),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        ),
      ),
    );
  }

  Widget _eventCard(EventModel event, bool isGrid) {
    final fullImageUrl = _formatUrl(event.imageUrl);
    String formattedDate = DateFormat('MMM dd, yyyy').format(event.eventDate);
    String formattedTime = DateFormat('hh:mm a').format(event.eventDate);

    Widget imageSection = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: fullImageUrl.isNotEmpty
          ? Image.network(fullImageUrl, fit: BoxFit.cover).clipRRect(all: 20)
          : Container(color: Colors.white.withOpacity(0.5), child: Icon(Icons.image_outlined, color: primaryPurple)).clipRRect(all: 20),
    );

    Widget detailsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis).bold().fontSize(17).textColor(accentDark),
        const SizedBox(height: 6),
        _infoRow(Icons.location_on_rounded, event.location),
        const SizedBox(height: 4),
        Row(
          children: [
            _infoRow(Icons.calendar_month_rounded, formattedDate).expanded(),
            _infoRow(Icons.access_time_rounded, formattedTime).expanded(),
          ],
        ),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("LKR ${event.price.toStringAsFixed(0)}")
                .bold()
                .textColor(Colors.white)
                .fontSize(13)
                .padding(horizontal: 8, vertical: 4)
                .decorated(color: accentDark, borderRadius: BorderRadius.circular(10)),
            Text("${event.availableTickets} left").fontSize(11).bold().textColor(accentDark),
          ],
        ),
      ],
    ).padding(all: 12).expanded();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [lightBlue.withOpacity(0.3), primaryPurple.withOpacity(0.3)]),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
        boxShadow: [BoxShadow(color: primaryPurple.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: isGrid
          ? Column(
              children: [
                imageSection.height(130).width(double.infinity).padding(all: 8),
                detailsSection,
                _actionButtons(event).padding(bottom: 12),
              ],
            )
          : Row(
              children: [
                imageSection.width(110).height(110).padding(all: 10),
                detailsSection,
                _actionButtons(event, vertical: true).padding(right: 15),
              ],
            ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: accentDark.withOpacity(0.5)),
        const SizedBox(width: 4),
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis).fontSize(11).textColor(accentDark.withOpacity(0.7)),
      ],
    );
  }

  Widget _actionButtons(EventModel event, {bool vertical = false}) {
    final editIcon = Icon(Icons.edit_note_rounded, color: Colors.blue.shade600, size: 28)
        .gestures(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UpdateEventScreen(event: event))));
    final deleteIcon = Icon(Icons.delete_sweep_rounded, color: Colors.red.shade600, size: 26)
        .gestures(onTap: () => _confirmDelete(event));

    return vertical
        ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [editIcon, const SizedBox(height: 10), deleteIcon])
        : Row(mainAxisAlignment: MainAxisAlignment.end, children: [editIcon, const SizedBox(width: 10), deleteIcon]);
  }

  void _confirmDelete(EventModel event) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        title: const Text("Remove Event").bold().center(),
        content: Text("Delete '${event.title}'? This action cannot be undone.").textAlignment(TextAlign.center),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel").textColor(Colors.grey)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
            onPressed: () async {
              await context.read<EventProvider>().deleteEvent(event.id);
              if (mounted) Navigator.pop(ctx);
            },
            child: const Text("Delete Now").textColor(Colors.white).bold(),
          ).padding(right: 10),
        ],
      ),
    );
  }
}

class ArtisticWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 40);
    path.cubicTo(size.width * 0.3, size.height + 20, size.width * 0.7, size.height - 80, size.width, size.height - 40);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
