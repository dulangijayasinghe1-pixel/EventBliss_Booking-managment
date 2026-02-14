import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../providers/event_provider.dart';
import '../../models/event_model.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  final Color purpleTone = const Color(0xFFA594F9);
  final Color blueTone = const Color(0xFF91DDCF);

  String _formatUrl(String? url) {
    if (url == null || url.isEmpty) return "https://via.placeholder.com/300";
    if (url.startsWith("http")) return url;
    const String host = kIsWeb ? "http://localhost:8080" : "http://10.0.2.2:8080";
    return "$host$url";
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();

    final favoriteEvents = eventProvider.allEvents
        .where((event) => event.isFavorited)
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("My Favorites").bold().textColor(purpleTone),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: purpleTone),
      ),
      body: favoriteEvents.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: favoriteEvents.length,
              itemBuilder: (context, index) {
                final event = favoriteEvents[index];
                return _buildFavoriteCard(context, event, eventProvider);
              },
            ),
    );
  }

  // 🌈 Gradient Card for Each Favorite
  Widget _buildFavoriteCard(BuildContext context, EventModel event, EventProvider provider) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/event_details', arguments: event),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [purpleTone.withOpacity(0.8), blueTone.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: purpleTone.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  _formatUrl(event.imageUrl),
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(width: 70, height: 70, color: Colors.grey[200]),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title)
                        .bold()
                        .fontSize(16)
                        .textColor(Colors.white),
                    const SizedBox(height: 4),
                    Text(event.location)
                        .fontSize(12)
                        .textColor(Colors.white70),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.favorite, color: Colors.red),
                onPressed: () async {
                  await provider.toggleFavorite(event.id);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🌟 Empty State with Matching Colors
  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.favorite_border, size: 90, color: Colors.grey[300]),
        const SizedBox(height: 20),
        const Text("Your favorites list is empty")
            .bold()
            .fontSize(20)
            .textColor(Colors.grey),
        const SizedBox(height: 8),
        const Text("Explore events and heart them to see them here!")
            .textColor(Colors.grey)
            .fontSize(14)
            .alignment(Alignment.center),
      ],
    ).center();
  }
}
