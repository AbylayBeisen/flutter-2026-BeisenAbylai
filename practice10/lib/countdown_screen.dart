import 'dart:async';
import 'package:flutter/material.dart';
import 'api/countdown.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  int _tab = 0;

  final lateStream = countdown(10);

  int _left = 10;
  late StreamSubscription<int> _sub;

  @override
  void initState() {
    super.initState();
    _sub = countdown(10).listen((i) {
      if (mounted) {
        setState(() => _left = i);
      }
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Countdown'),
        actions: [
          IconButton(
            icon: Icon(_tab == 0 ? Icons.looks_two : Icons.looks_one),
            onPressed: () => setState(() => _tab = _tab == 0 ? 1 : 0),
          ),
        ],
      ),
      body: Center(
        child: _tab == 0
            ? StreamBuilder<int>(
          stream: lateStream,
          builder: (context, snapshot) {
            final val = snapshot.data ?? 10;
            return Text('$val', style: const TextStyle(fontSize: 80));
          },
        )
            : Text('$_left', style: const TextStyle(fontSize: 80)),
      ),
    );
  }
}