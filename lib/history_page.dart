import 'package:flutter/material.dart';

class HistoryPage extends StatelessWidget {
  final List<Map<String, String>> bookings;
  final Function(int) onDelete;

  const HistoryPage({
    super.key,
    required this.bookings,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Riwayat Booking")),
      body: bookings.isEmpty
          ? const Center(child: Text("Belum ada booking"))
          : ListView.builder(
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final item = bookings[index];

                return Card(
                  margin: const EdgeInsets.all(12),
                  child: ListTile(
                    leading: const Icon(Icons.history),
                    title: Text(item["name"]!),
                    subtitle: Text("${item["date"]} at ${item["time"] ?? "-"}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        onDelete(index);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
