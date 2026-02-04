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
  final List<Map<String, String>> doctors = [
    {"name": "Dr. Wonwoo", "specialist": "Dokter Umum"},
    {"name": "Dr. Jin", "specialist": "Dokter Gigi"},
    {"name": "Dr. Martin", "specialist": "Dokter Anak"},
    {"name": "Dr. Dowoon", "specialist": "Dokter Mata"},
    {"name": "Dr. Sehun", "specialist": "Dokter Kulit"},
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
