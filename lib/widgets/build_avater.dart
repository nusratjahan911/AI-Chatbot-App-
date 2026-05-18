import 'package:flutter/material.dart';

class build_avatar extends StatelessWidget {
  const build_avatar({
    super.key,
    required this.isUser,
  });

  final bool isUser;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        gradient: isUser ? LinearGradient(colors: [Colors.blueAccent, Colors.purple]) : LinearGradient(colors: [Colors.green, Colors.greenAccent]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(isUser ? Icons.person : Icons.smart_toy,
        color: Colors.white,
        size: 16,
      ),
    );
  }
}