import 'dart:io' show File;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:intl/intl.dart';
import '../../providers/event_provider.dart';
import '../../app_routes.dart';
import '../../widgets/admin_bottom_navbar.dart'; // ✅ Navbar import

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _loc = TextEditingController();
  final _price = TextEditingController();
  final _tickets = TextEditingController();
  XFile? _pickedFile;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);

  int _currentIndex = 2; // Navbar index for Add Event

  // 🎨 Consistent High-End Palette
  final Color primaryPurple = const Color(0xFF9575CD);
  final Color lightBlue = const Color(0xFF81D4FA);
  final Color accentBlue = const Color(0xFF5C7AEA);

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _loc.dispose();
    _price.dispose();
    _tickets.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();
    final isLoading = eventProvider.isLoading;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Create Event").bold().fontSize(22).textColor(Colors.white),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard),
        ),
      ),
      body: Stack(
        children: [
          // 🌊 Signature Top Wave
          ClipPath(
            clipper: ArtisticWaveClipper(),
            child: Container(
              height: h * 0.3,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [primaryPurple, lightBlue]),
              ),
            ),
          ),

          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                SizedBox(height: h * 0.15),
                _eventFormCard(isLoading),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: _currentIndex,
        onTabChanged: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
          if (index == 1) Navigator.pushReplacementNamed(context, AppRoutes.manageEvents);
          if (index == 2) Navigator.pushReplacementNamed(context, AppRoutes.addEvent);
        },
      ),
    );
  }

  // 🟢 Event Form Card
  Widget _eventFormCard(bool isLoading) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 30, offset: const Offset(0, 15))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _imagePicker(),
            const Text("Basic Info").bold().fontSize(18).padding(bottom: 15),
            _modernField(_title, "Event Title", Icons.title_rounded),
            _modernField(_desc, "Describe your event", Icons.notes_rounded, maxLines: 3),
            _modernField(_loc, "Venue / Location", Icons.location_on_rounded),
            const SizedBox(height: 10),
            Row(
              children: [
                _dateTimeTile("Date", DateFormat('MMM dd').format(_selectedDate), Icons.calendar_today_rounded, _selectDate).expanded(),
                const SizedBox(width: 15),
                _dateTimeTile("Time", _selectedTime.format(context), Icons.alarm_rounded, _selectTime).expanded(),
              ],
            ).padding(bottom: 20),
            Row(
              children: [
                _modernField(_price, "Price", Icons.sell_rounded).expanded(),
                const SizedBox(width: 15),
                _modernField(_tickets, "Tickets", Icons.confirmation_number_rounded).expanded(),
              ],
            ),
            const SizedBox(height: 15),
            _gradientButton(isLoading),
          ],
        ),
      );

  // ✨ Image Picker
  Widget _imagePicker() => GestureDetector(
        onTap: _pickImage,
        child: Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.grey.shade100, width: 2),
            image: _pickedFile != null
                ? DecorationImage(
                    image: kIsWeb ? NetworkImage(_pickedFile!.path) : FileImage(File(_pickedFile!.path)) as ImageProvider,
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: _pickedFile == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_upload_outlined, size: 42, color: primaryPurple.withOpacity(0.5)),
                    const SizedBox(height: 8),
                    const Text("Upload Cover Photo").fontSize(14).textColor(Colors.grey),
                  ],
                )
              : const Icon(Icons.edit_square, color: Colors.white).padding(all: 10).decorated(color: Colors.black45, shape: BoxShape.circle).center(),
        ),
      ).padding(bottom: 25);

  // ✨ Gradient Button
  Widget _gradientButton(bool isLoading) => Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(colors: [primaryPurple, accentBlue]),
          boxShadow: [BoxShadow(color: accentBlue.withOpacity(0.35), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : _handlePublish,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2).center()
              : const Text("PUBLISH EVENT").bold().fontSize(16).textColor(Colors.white).letterSpacing(1.2),
        ),
      );

  Widget _dateTimeTile(String label, String value, IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.grey.shade100)),
          child: Row(
            children: [
              Icon(icon, size: 20, color: primaryPurple).padding(right: 10),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label).fontSize(10).textColor(Colors.grey), Text(value).bold().fontSize(13)]),
            ],
          ),
        ),
      );

  Widget _modernField(TextEditingController ctr, String hint, IconData icon, {int maxLines = 1}) => TextField(
        controller: ctr,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          labelText: hint,
          labelStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          prefixIcon: Icon(icon, color: primaryPurple.withOpacity(0.7), size: 20),
          filled: true,
          fillColor: Colors.grey.shade50,
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: Colors.grey.shade100)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: primaryPurple.withOpacity(0.5), width: 1.5)),
        ),
      ).padding(bottom: 18);

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _pickedFile = picked);
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime.now(), lastDate: DateTime(2030));
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(context: context, initialTime: _selectedTime);
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _handlePublish() async {
    if (_title.text.isEmpty || _price.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Required fields missing")));
      return;
    }
    final combinedDateTime = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _selectedTime.hour, _selectedTime.minute);
    final data = {
      "title": _title.text.trim(),
      "description": _desc.text.trim(),
      "location": _loc.text.trim(),
      "price": double.tryParse(_price.text) ?? 0.0,
      "availableTickets": int.tryParse(_tickets.text) ?? 0,
      "eventDate": combinedDateTime.toIso8601String(),
    };
    final success = await context.read<EventProvider>().createEvent(data, _pickedFile);
    if (success && mounted) Navigator.pop(context);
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
