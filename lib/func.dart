import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Color mainClr = const Color.fromARGB(255, 2, 36, 63);


String convertDate(commingDt) {
  final date = DateTime.parse(commingDt);
  final formatter = DateFormat("dd MMMM yyyy HH:m", "fr_FR");
  return formatter.format(date); // ex: 09 juillet 2025
}


void goTox(context, page) =>
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));

void back(context) => Navigator.pop(context);

double fullHeight(context) {
  return MediaQuery.of(context).size.height;
}

double fullWidth(context) {
  return MediaQuery.of(context).size.width;
}

double topHeight(context) {
  return MediaQuery.of(context).padding.top;
}

void messageInfo(BuildContext context, String message, bool isError) {
  final overlay = Overlay.of(context);
  final color = isError ? Colors.red : Colors.green;
  final icon = isError ? Icons.error : Icons.check_circle;

  final entry = OverlayEntry(
    builder: (context) => Positioned(
      top: 65,
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);

  Future.delayed(const Duration(seconds: 3), () => entry.remove());
}