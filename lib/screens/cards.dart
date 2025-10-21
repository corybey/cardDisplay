import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart'; // Sqflite.firstIntValue
import '../database/db_helper.dart';

class CardsScreen extends StatefulWidget {
  final int folderId;
  final String folderName;

  const CardsScreen({required this.folderId, required this.folderName});

  @override
  _CardsScreenState createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  List<Map<String, dynamic>> cards = [];

  @override
  void initState() {
    super.initState();
    loadCards();
  }

  Future<void> loadCards() async {
    final db = await DBHelper.database;
    final data = await db.query(
      DBHelper.cardTable,
      where: 'folderId = ?',
      whereArgs: [widget.folderId],
    );
    setState(() {
      cards = data;
    });
  }

  void deleteCard(int id) async {
    await DBHelper.delete(DBHelper.cardTable, id);
    loadCards();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.folderName} Cards')),
      body: cards.isEmpty
          ? const Center(child: Text('No cards found.'))
          : GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: cards.length,
              itemBuilder: (context, index) {
                final card = cards[index];
                return Card(
                  elevation: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (card['imageUrl'] != null && card['imageUrl'] != '')
                        Image.network(
                          card['imageUrl'],
                          height: 60,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.image_not_supported),
                        ),
                      Text(
                        card['name'] ?? 'Unknown Card',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(card['suit'] ?? ''),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteCard(card['id']),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final db = await DBHelper.database;
          final count = Sqflite.firstIntValue(
            await db.rawQuery(
              'SELECT COUNT(*) FROM ${DBHelper.cardTable} WHERE folderId = ?',
              [widget.folderId],
            ),
          );

          // Card limit check (6 max)
          if ((count ?? 0) >= 6) {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Limit Reached'),
                content: const Text('This folder can only hold 6 cards.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
            return;
          }

          // Add new card dialog
          final nameController = TextEditingController();
          final imageUrlController = TextEditingController();

          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Add New Card'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Card Name'),
                  ),
                  TextField(
                    controller: imageUrlController,
                    decoration: const InputDecoration(labelText: 'Image URL'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    await DBHelper.insert(DBHelper.cardTable, {
                      'name': nameController.text,
                      'suit': widget.folderName,
                      'imageUrl': imageUrlController.text,
                      'folderId': widget.folderId,
                    });

                    Navigator.pop(context); // Close dialog
                    loadCards(); // Refresh list
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
