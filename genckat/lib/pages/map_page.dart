import 'package:flutter/material.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  String _selectedNeighborhood = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mahallem'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButtonFormField<String>(
              value:
                  _selectedNeighborhood.isEmpty ? null : _selectedNeighborhood,
              hint: const Text('Mahallenizi seçin'),
              items: const [
                DropdownMenuItem(value: 'Çankaya', child: Text('Çankaya')),
                DropdownMenuItem(value: 'Kızılay', child: Text('Kızılay')),
                DropdownMenuItem(
                    value: 'Yenimahalle', child: Text('Yenimahalle')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedNeighborhood = value!;
                });
              },
            ),
          ),
          Expanded(
            child: Center(
              child: _selectedNeighborhood.isEmpty
                  ? const Text('Lütfen mahallenizi seçin')
                  : Text(
                      '$_selectedNeighborhood Mahallesi için anketler yükleniyor...',
                      style: const TextStyle(fontSize: 18),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
