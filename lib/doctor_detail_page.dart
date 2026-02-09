import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'history_page.dart';

class DoctorDetailPage extends StatefulWidget {
  final Map<String, dynamic> doctor;
  static const List<String> daysNames = [
    "Senin",
    "Selasa",
    "Rabu",
    "Kamis",
    "Jumat",
    "Sabtu",
    "Minggu",
  ];

  const DoctorDetailPage({super.key, required this.doctor});

  @override
  State<DoctorDetailPage> createState() => _DoctorDetailPageState();
}

class _DoctorDetailPageState extends State<DoctorDetailPage> {
  final nameController = TextEditingController();
  final dateController = TextEditingController();

  List<Map<String, String>> bookings = [];
  List<String> timeSlots = [];
  String selectedTime = "";
  String selectedDay = "";

  @override
  void dispose() {
    nameController.dispose();
    dateController.dispose();
    super.dispose();
  }

  void generateTimeSlots() {
    timeSlots.clear();
    int start = widget.doctor["start"];
    int end = widget.doctor["end"];

    for (int hour = start; hour < end; hour++) {
      timeSlots.add("$hour:00");
      timeSlots.add("$hour:30");
    }
  }

  DateTime getNextFromWeekday(int weekday) {
    DateTime now = DateTime.now();
    int daysToAdd = (weekday - now.weekday + 7) % 7;
    if (daysToAdd == 0) daysToAdd = 7;
    return now.add(Duration(days: daysToAdd));
  }

  Future<void> loadBookings() async {
    final prefs = await SharedPreferences.getInstance();

    String doctorId = widget.doctor["name"] ?? "generic";
    String? data = prefs.getString("bookings_$doctorId");

    if (data != null) {
      try {
        final List<dynamic> decodedData = jsonDecode(data);
        setState(() {
          bookings = decodedData
              .map((e) => Map<String, String>.from(e))
              .toList();
        });
      } catch (e) {
        debugPrint("Error loading data: $e");
      }
    }
  }

  Future<void> saveBookings() async {
    final prefs = await SharedPreferences.getInstance();
    String doctorId = widget.doctor["name"] ?? "generic";
    await prefs.setString("bookings_$doctorId", jsonEncode(bookings));
  }

  @override
  void initState() {
    super.initState();
    loadBookings();
    generateTimeSlots();
  }

  void _handleBooking() {
    final name = nameController.text;
    final date = dateController.text;

    if (name.isEmpty || date.isEmpty || selectedTime.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Silakan isi nama, tanggal, dan jam")),
      );
      return;
    }

    final hour = int.parse(selectedTime.split(':')[0]);
    final days = List<int>.from(widget.doctor["days"]);
    final start = widget.doctor["start"];
    final end = widget.doctor["end"];

    if (hour < start || hour >= end) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Dokter tidak tersedia di jam tersebut")),
      );
      return;
    }

    DateTime selectedDate = getNextFromWeekday(days.first);
    if (!days.contains(selectedDate.weekday)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Dokter tidak praktik di hari tersebut")),
      );
      return;
    }

    bool alreadyBooked = bookings.any(
      (b) => b["date"] == dateController.text && b["time"] == selectedTime,
    );

    if (alreadyBooked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Maaf, jadwal di jam ini sudah penuh")),
      );
      return;
    }

    setState(() {
      bookings.add({"name": name, "date": date, "time": selectedTime});
    });

    saveBookings();
    nameController.clear();
    dateController.clear();

    setState(() {
      selectedTime = "";
      selectedDay = "";
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Booking berhasil untuk $name pada $date")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Booking Dokter")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 50,
                      child: Icon(Icons.local_hospital, size: 40),
                    ),

                    const SizedBox(height: 16),
                    Text(
                      widget.doctor["name"] ?? "",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Nama Pasien",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),
              const Text(
                "Pilih Hari",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),

              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: List<int>.from(widget.doctor["days"]).map((day) {
                  final dayName = DoctorDetailPage.daysNames[day - 1];
                  return ChoiceChip(
                    label: Text(dayName),
                    selected: selectedDay == dayName,
                    onSelected: (_) {
                      DateTime nextDate = getNextFromWeekday(day);
                      setState(() {
                        selectedDay = dayName;
                        dateController.text =
                            "$dayName ${nextDate.day}/${nextDate.month}/${nextDate.year}";
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),
              const Text(
                "Pilih Jam",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),

              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: timeSlots.map((time) {
                  bool isBooked = bookings.any(
                    (b) =>
                        b["date"] == dateController.text && b["time"] == time,
                  );

                  return ChoiceChip(
                    label: Text(time),
                    selected: selectedTime == time,
                    onSelected: isBooked
                        ? null
                        : (selected) {
                            setState(() => selectedTime = time);
                          },
                    selectedColor: Colors.blue,
                    disabledColor: Colors.red.withValues(alpha: 0.3),
                    labelStyle: TextStyle(
                      color: isBooked
                          ? Colors.red
                          : (selectedTime == time
                                ? Colors.white
                                : Colors.black),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleBooking,
                  child: const Text("Submit Booking"),
                ),
              ),

              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.history),
                  label: const Text("Lihat Riwayat"),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HistoryPage(
                          bookings: bookings,
                          onDelete: (index) {
                            setState(() => bookings.removeAt(index));
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                "Daftar Booking Terkini:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: bookings.length,
                itemBuilder: (context, index) {
                  final item = bookings[index];
                  return Card(
                    child: ListTile(
                      title: Text(item["name"]!),
                      subtitle: Text("${item["date"]} - ${item["time"]}"),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
