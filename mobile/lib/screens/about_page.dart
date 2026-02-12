import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'User Location Tracker\n\nThis app shows users and their latest locations based on rank visibility.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
