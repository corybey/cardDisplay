import 'package:flutter/material.dart';
import 'screens/folders.dart';
import 'dart:io';
import 'package:sqflite/sqflite.dart';

void main() async {
  // sync main
  WidgetsFlutterBinding.ensureInitialized();

  // Delete old DB
  final dbPath = await getDatabasesPath();
  final path = '$dbPath/cards.db';
  if (await File(path).exists()) {
    await deleteDatabase(path);
    print('🗑️ Old database deleted!');
  }

  runApp(CardManagerApp());
}

class CardManagerApp extends StatelessWidget {
  const CardManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Card Manager',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: FoldersScreen(),
    );
  }
}
