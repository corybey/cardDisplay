import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import 'cards.dart';

class FoldersScreen extends StatefulWidget {
  @override
  _FoldersScreenState createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  List<Map<String, dynamic>> folders = [];

  @override
  void initState() {
    super.initState();
    loadFolders();
  }

  Future<void> loadFolders() async {
    final data = await DBHelper.getAll(DBHelper.folderTable);
    print('Loaded folders: $data');
    setState(() {
      folders = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Card Folders')),
      body: ListView.builder(
        itemCount: folders.length,
        itemBuilder: (context, index) {
          final folder = folders[index];
          return ListTile(
            title: Text(folder['name']),
            subtitle: Text('Created: ${folder['timestamp']}'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CardsScreen(
                    folderId: folder['id'],
                    folderName: folder['name'],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
