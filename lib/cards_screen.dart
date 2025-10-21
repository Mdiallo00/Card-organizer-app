import 'package:flutter/material.dart';
import 'db_helper.dart';

class CardsScreen extends StatefulWidget {
  final int folderId;
  final String folderName;

  const CardsScreen({super.key, required this.folderId, required this.folderName});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  final db = DBHelper();
  List<Map<String, dynamic>> cards = [];

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    final data = await db.getCards(widget.folderId);
    setState(() => cards = data);
  }

  Future<void> _addCard() async {
    if (cards.length >= 6) {
      _showDialog('Limit Reached', 'This folder can only hold 6 cards.');
      return;
    }
    await db.insertCard({
      'name': 'New Card',
      'suit': widget.folderName,
      'imageUrl': 'https://example.com/sample.png',
      'folderId': widget.folderId,
    });
    _loadCards();
  }

  Future<void> _deleteCard(int id) async {
    await db.deleteCard(id);
    _loadCards();
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(title: Text(title), content: Text(message), actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.folderName)),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCard,
        child: const Icon(Icons.add),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
        itemCount: cards.length,
        itemBuilder: (context, index) {
  final card = cards[index];
  return Card(
    child: Column(
      children: [
        Expanded(
          child: Image.network(
            card['imageUrl'],
            fit: BoxFit.cover,
            errorBuilder: (context, _, __) => const Icon(Icons.image_not_supported),
          ),
        ),
        Text(card['name']),
        IconButton(
          icon: const Icon(Icons.delete),
          onPressed: () => _deleteCard(card['id']),
        ),
      ],
    ),
  );
}

        
      ),
    );
  }
}
