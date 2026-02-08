import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'history_page.dart';

class DoctorDetailPage extends StatefulWidget {
  final Map<String, String> doctor;

  const DoctorDetailPage({super.key, required this.doctor});

  @override
  State<DoctorDetailPage> createState() => _DoctorDetailPageState();
}

class _DoctorDetailPageState extends State<DoctorDetailPage> {
  final nameController = TextEditingController();
  final dateController = TextEditingController();

  List<Map<String, String>> bookings = [];

  @override
  void dispose() {
    nameController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> saveBookings() async {
    final prefs = await SharedPreferences.getInstance();
    String doctorId = widget.doctor["name"] ?? "generic";
    await prefs.setString("bookings_$doctorId", jsonEncode(bookings));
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
        print("Error loading data: $e");
      }
    }
  }

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return Scaffold(
      appBar: AppBar(title: const Text("Booking Dokter")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              child: const Icon(Icons.local_hospital, size: 40),
            ),

            const SizedBox(height: 16),

            Text(
              doctor["name"] ?? "",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 24),

            // Name Input
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Nama Pasien",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // Date Input
            TextField(
              controller: dateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Tanggal Booking",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              onTap: () async {
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime(2026),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2030),
                );

                if (pickedDate != null) {
                  dateController.text =
                      "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                }
              },
            ),

            const SizedBox(height: 24),

            // Book Now Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final name = nameController.text;
                  final date = dateController.text;

                  if (name.isEmpty || date.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Semua field harus diisi")),
                    );
                    return;
                  }

                  setState(() {
                    bookings.add({"name": name, "date": date});
                  });
                  saveBookings();

                  nameController.clear();
                  dateController.clear();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Booking berhasil untuk $name pada $date"),
                    ),
                  );
                },
                child: const Text("Submit Booking"),
              ),
            ),

            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.history),
                label: const Text("Lihat Riwayat Booking"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HistoryPage(
                        bookings: bookings,
                        onDelete: (index) {
                          setState(() {
                            bookings.removeAt(index);
                          });
                          saveBookings();
                        },
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: bookings.length,
                itemBuilder: (context, index) {
                  final item = bookings[index];

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.history),
                      title: Text(item["name"]!),
                      subtitle: Text(item["date"]!),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            bookings.removeAt(index);
                          });
                          saveBookings();
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
