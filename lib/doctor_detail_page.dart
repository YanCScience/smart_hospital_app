import 'package:flutter/material.dart';

class DoctorDetailPage extends StatefulWidget {
  final Map<String, String> doctor;

  const DoctorDetailPage({super.key, required this.doctor});

  @override
  State<DoctorDetailPage> createState() => _DoctorDetailPageState();
}

class _DoctorDetailPageState extends State<DoctorDetailPage> {
  final nameController = TextEditingController();
  final dateController = TextEditingController();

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
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2030),
                );

                if (pickedDate != null) {
                  String formatted =
                      "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";

                  setState(() {
                    dateController.text = formatted;
                  });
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

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Booking berhasil untuk $name pada $date"),
                    ),
                  );
                },
                child: const Text("Submit Booking"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
