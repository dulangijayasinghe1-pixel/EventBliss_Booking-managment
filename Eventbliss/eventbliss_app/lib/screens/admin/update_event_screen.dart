import 'dart:io' show File;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../providers/event_provider.dart';

class UpdateEventScreen extends StatefulWidget {
  final EventModel event;
  const UpdateEventScreen({super.key, required this.event});

  @override
  State<UpdateEventScreen> createState() => _UpdateEventScreenState();
}

class _UpdateEventScreenState extends State<UpdateEventScreen> {
  late TextEditingController _title, _desc, _loc, _price, _tickets;
  DateTime? _selectedDateTime;
  XFile? _newImageFile;

  final Color primaryPurple = const Color(0xFF9575CD);
  final Color lightBlue = const Color(0xFF81D4FA);
  final Color accentDark = const Color(0xFF5E35B1);

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.event.title);
    _desc = TextEditingController(text: widget.event.description);
    _loc = TextEditingController(text: widget.event.location);
    _price = TextEditingController(text: widget.event.price.toStringAsFixed(0));
    _tickets = TextEditingController(text: widget.event.availableTickets.toString());
    _selectedDateTime = widget.event.eventDate;
  }

  @override
  void dispose() {
    _title.dispose(); _desc.dispose(); _loc.dispose();
    _price.dispose(); _tickets.dispose();
    super.dispose();
  }

  String _formatUrl(String? url) {
    if (url == null || url.isEmpty) return "";
    if (url.startsWith("http") || url.startsWith("blob:")) return url;
    const String host = kIsWeb ? "http://localhost:8080" : "http://10.0.2.2:8080";
    return "$host$url";
  }

  // 📅 Date & Time Picker Logic
  Future<void> _pickDateTime() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: primaryPurple, onPrimary: Colors.white, surface: Colors.white),
        ),
        child: child!,
      ),
    );

    if (date != null) {
      TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDateTime ?? DateTime.now()),
      );
      if (time != null) {
        setState(() {
          _selectedDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
        });
      }
    }
  }

  void _submitUpdate() async {
    final data = {
      "title": _title.text.trim(),
      "description": _desc.text.trim(),
      "location": _loc.text.trim(),
      "price": double.tryParse(_price.text) ?? 0.0,
      "availableTickets": int.tryParse(_tickets.text) ?? 0,
      "eventDate": _selectedDateTime?.toIso8601String() ?? widget.event.eventDate.toIso8601String(),
    };

    final success = await context.read<EventProvider>().updateEvent(widget.event.id, data, _newImageFile);
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: accentDark, content: const Text("Event successfully updated!").textColor(Colors.white).bold()),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final isLoading = context.watch<EventProvider>().isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 🌊 Artistic Header
          ClipPath(
            clipper: UpdateWaveClipper(),
            child: Container(
              height: h * 0.22,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [primaryPurple, lightBlue])),
            ),
          ),

          Column(
            children: [
              const SizedBox(height: 50),
              // Header Row
              Row(
                children: [
                  const BackButton(color: Colors.white),
                  const Text("Update Event Details").bold().fontSize(20).textColor(Colors.white),
                ],
              ).padding(horizontal: 10),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                  child: Column(
                    children: [
                      // 🖼️ Image Selection Card
                      _buildImagePicker(),
                      const SizedBox(height: 25),

                      // 📝 Form Fields
                      _field(_title, "Event Title", Icons.title_rounded),
                      _field(_desc, "Event Description", Icons.description_rounded, maxLines: 3),
                      _field(_loc, "Venue Location", Icons.location_on_rounded),
                      
                      const SizedBox(height: 5),
                      // 📅 Date & Time Selector
                      _dateTimeSelector(),
                      
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          _field(_price, "Price (LKR)", Icons.money_rounded).expanded(),
                          const SizedBox(width: 15),
                          // ✅ FIXED ICON NAME: Icons.confirmation_num_rounded
                          _field(_tickets, "Tickets", Icons.confirmation_num_rounded).expanded(),
                        ],
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // 🚀 Update Button
                      ElevatedButton(
                        onPressed: isLoading ? null : _submitUpdate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentDark,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          elevation: 5,
                        ),
                        child: isLoading 
                            ? const CircularProgressIndicator(color: Colors.white).center()
                            : const Text("SAVE CHANGES").bold().textColor(Colors.white).fontSize(16),
                      ).width(double.infinity).height(55),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: () async {
        final img = await ImagePicker().pickImage(source: ImageSource.gallery);
        if (img != null) setState(() => _newImageFile = img);
      },
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: primaryPurple.withOpacity(0.2), width: 2),
          image: DecorationImage(
            image: _newImageFile != null 
                ? (kIsWeb ? NetworkImage(_newImageFile!.path) : FileImage(File(_newImageFile!.path)) as ImageProvider)
                : NetworkImage(_formatUrl(widget.event.imageUrl)),
            fit: BoxFit.cover,
          ),
        ),
        // ✅ FIXED: Better transparency handling for overlay
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25), 
            color: const Color(0x3D000000), // Hex for black24 manually
          ),
          child: const Icon(Icons.add_a_photo_rounded, color: Colors.white, size: 35).center(),
        ),
      ),
    );
  }

  Widget _dateTimeSelector() {
    String formatted = _selectedDateTime != null 
        ? DateFormat('EEEE, MMM dd - hh:mm a').format(_selectedDateTime!)
        : "Select Date and Time";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today_rounded, color: primaryPurple, size: 20),
          const SizedBox(width: 15),
          Text(formatted).fontSize(15).textColor(Colors.black87).expanded(),
          const Icon(Icons.edit_calendar_rounded, color: Colors.grey, size: 20),
        ],
      ),
    ).gestures(onTap: _pickDateTime);
  }

  Widget _field(TextEditingController ctr, String label, IconData icon, {int maxLines = 1}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: ctr,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: primaryPurple, size: 20),
          labelStyle: TextStyle(color: Colors.grey.shade600),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: primaryPurple, width: 2)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }
}

class UpdateWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 30);
    path.quadraticBezierTo(size.width / 4, size.height, size.width / 2, size.height - 20);
    path.quadraticBezierTo(size.width * 3 / 4, size.height - 40, size.width, size.height - 10);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }
  @override bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}