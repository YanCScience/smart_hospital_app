import 'package:flutter/material.dart';
import 'doctor_detail_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Smart Hospital', home: HomePage());
  }
}

class HomePage extends StatelessWidget {
  final List<Map<String, dynamic>> doctors = [
    {
      "name": "Dr. Brian",
      "specialist": "Dokter Umum",
      "days": [1, 2, 3, 4, 5, 6],
      "start": 8,
      "end": 16,
    },
    {
      "name": "Dr. Jin",
      "specialist": "Dokter Gigi",
      "days": [1, 3, 5],
      "start": 13,
      "end": 17,
    },
    {
      "name": "Dr. Martin",
      "specialist": "Dokter Anak",
      "days": [2, 4, 6],
      "start": 8,
      "end": 12,
    },
    {
      "name": "Dr. Mark",
      "specialist": "Dokter Mata",
      "days": [1, 3, 5],
      "start": 9,
      "end": 13,
    },
    {
      "name": "Dr. Wisnu",
      "specialist": "Dokter Kulit",
      "days": [1, 2, 3, 4, 5],
      "start": 10,
      "end": 16,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Daftar Dokter")),
      body: ListView.builder(
        itemCount: doctors.length,
        itemBuilder: (context, index) {
          final doctor = doctors[index];

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Icon
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.blue.shade100,
                    child: const Icon(Icons.local_hospital, color: Colors.blue),
                  ),

                  const SizedBox(width: 16),

                  // Text Area
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor["name"] ?? "",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          doctor["specialist"] ?? "",
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),

                  // Button
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DoctorDetailPage(doctor: doctor),
                        ),
                      );
                    },
                    child: const Text("Book"),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
