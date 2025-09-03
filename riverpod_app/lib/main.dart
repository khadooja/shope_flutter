import 'package:flutter/material.dart';
import 'package:riverpod_app/widget/grocery_list.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter app',
      theme: ThemeData.dark().copyWith(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            surface: const Color.fromARGB(255, 65, 65, 63),
            ),
          scaffoldBackgroundColor: const Color.fromARGB(255, 43, 43, 42),
          useMaterial3: true,
      ),
      home: const GroceryList(),
    );
  }
}
  // Extend ConsumerWidget instead of StatelessWidget, which is exposed by Riverpodc