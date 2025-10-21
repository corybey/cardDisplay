class Folder {
  final int? id;
  final String name;
  final String timestamp;

  Folder({this.id, required this.name, required this.timestamp});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'timestamp': timestamp};
  }
}
