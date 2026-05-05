import 'package:flutter/material.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(onPressed: () {}, child: const Text('Fixi blogs')),
            TextButton(
              onPressed: () {},
              child: const Text('Conditions generales'),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(onPressed: () {}, child: const Text('Mentions legales')),
            TextButton(onPressed: () {}, child: const Text('Contact')),
            TextButton(
              onPressed: () {},
              child: const Text('C\'est quoi FIXI+'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(icon: const Icon(Icons.facebook), onPressed: () {}),
            IconButton(icon: const Icon(Icons.camera_alt), onPressed: () {}),
            IconButton(icon: const Icon(Icons.work), onPressed: () {}),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          '© 2024 Fixi. All rights reserved.',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
