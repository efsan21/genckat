import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/post.dart';
import '../services/post_repository.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  static const LatLng _ankaraCenter = LatLng(39.9208, 32.8541);
  final MapController _mapController = MapController();

  final Set<PostType> _activeFilters = <PostType>{PostType.idea, PostType.need, PostType.resource};

  @override
  void initState() {
    super.initState();
    // Seed with a few demo posts for first run
    if (PostRepository.instance.posts.value.isEmpty) {
      PostRepository.instance.seedDemo(center: _ankaraCenter);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mahalle Haritası'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
            tooltip: 'Profil',
          )
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _ankaraCenter,
                initialZoom: 13,
                onLongPress: (tapPos, latLng) => _openCreatePostSheet(latLng),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c'],
                  userAgentPackageName: 'com.genckat.app',
                  retinaMode: MediaQuery.of(context).devicePixelRatio > 1.5,
                ),
                _buildMarkersLayer(),
                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution(
                      'Map data © OpenStreetMap contributors',
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
          _buildHintBar(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPickLocationHint(),
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Gönderi Ekle'),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Wrap(
        spacing: 8,
        children: [
          _buildFilterChip(PostType.idea, 'Fikir', Colors.indigo),
          _buildFilterChip(PostType.need, 'İhtiyaç', Colors.orange),
          _buildFilterChip(PostType.resource, 'Kaynak', Colors.teal),
        ],
      ),
    );
  }

  Widget _buildHintBar() {
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: const Text(
        'Uzun basarak konum seçin ve gönderi oluşturun. Filtrelerle katmanı daraltın.',
        style: TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _buildFilterChip(PostType type, String label, Color color) {
    final bool selected = _activeFilters.contains(type);
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (bool value) {
        setState(() {
          if (value) {
            _activeFilters.add(type);
          } else {
            _activeFilters.remove(type);
          }
        });
      },
      avatar: CircleAvatar(radius: 6, backgroundColor: color),
    );
  }

  Widget _buildMarkersLayer() {
    return ValueListenableBuilder<List<Post>>(
      valueListenable: PostRepository.instance.posts,
      builder: (context, posts, _) {
        final List<Post> visible = PostRepository.instance.filtered(types: _activeFilters);
        return MarkerLayer(
          markers: visible
              .map(
                (Post p) => Marker(
                  width: 46,
                  height: 46,
                  point: p.location,
                  child: _PostMarker(post: p),
                ),
              )
              .toList(),
        );
      },
    );
  }

  void _showPickLocationHint() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Haritada gönderi oluşturmak için konuma uzun basın.')),
    );
  }

  Future<void> _openCreatePostSheet(LatLng point) async {
    final Post? created = await showModalBottomSheet<Post>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _CreatePostSheet(initialLocation: point),
    );
    if (!mounted) return;
    if (created != null) {
      PostRepository.instance.addPost(created);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gönderi oluşturuldu')),
      );
    }
  }
}

class _PostMarker extends StatelessWidget {
  const _PostMarker({required this.post});
  final Post post;

  Color _colorFor(PostType type) {
    switch (type) {
      case PostType.idea:
        return Colors.indigo;
      case PostType.need:
        return Colors.orange;
      case PostType.resource:
        return Colors.teal;
    }
  }

  IconData _iconFor(PostType type) {
    switch (type) {
      case PostType.idea:
        return Icons.lightbulb;
      case PostType.need:
        return Icons.volunteer_activism;
      case PostType.resource:
        return Icons.inventory_2;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          showDragHandle: true,
          builder: (_) => _PostDetail(post: post),
        );
      },
      child: Tooltip(
        message: post.title,
        child: Container(
          decoration: BoxDecoration(
            color: _colorFor(post.type).withValues(alpha: 0.9),
            shape: BoxShape.circle,
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
          ),
          alignment: Alignment.center,
          child: Icon(_iconFor(post.type), color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _PostDetail extends StatelessWidget {
  const _PostDetail({required this.post});
  final Post post;

  String _typeLabel(PostType t) => switch (t) {
        PostType.idea => 'Fikir',
        PostType.need => 'İhtiyaç',
        PostType.resource => 'Kaynak',
      };

  String _modeLabel(ExchangeMode? m) => switch (m) {
        ExchangeMode.trade => 'Takas',
        ExchangeMode.rent => 'Kiralama',
        ExchangeMode.free => 'Ücretsiz',
        ExchangeMode.donate => 'Bağış',
        _ => '—',
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(post.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Row(
            children: [
              Chip(label: Text(_typeLabel(post.type))),
              const SizedBox(width: 8),
              Chip(label: Text(post.category)),
              if (post.type == PostType.resource && post.exchangeMode != null) ...[
                const SizedBox(width: 8),
                Chip(label: Text(_modeLabel(post.exchangeMode))),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(post.description),
          if (post.price != null) ...[
            const SizedBox(height: 8),
            Text('Ücret: ${post.price!.toStringAsFixed(0)} ₺'),
          ],
          const SizedBox(height: 8),
          Text('Konum: ${post.location.latitude.toStringAsFixed(5)}, ${post.location.longitude.toStringAsFixed(5)}',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _CreatePostSheet extends StatefulWidget {
  const _CreatePostSheet({required this.initialLocation});
  final LatLng initialLocation;

  @override
  State<_CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<_CreatePostSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  PostType _type = PostType.idea;
  String _category = 'Kitap';
  ExchangeMode? _mode;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Text('Yeni Gönderi', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text('Konum: ${widget.initialLocation.latitude.toStringAsFixed(5)}, ${widget.initialLocation.longitude.toStringAsFixed(5)}',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              DropdownButtonFormField<PostType>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Tür'),
                items: const [
                  DropdownMenuItem(value: PostType.idea, child: Text('Fikir')),
                  DropdownMenuItem(value: PostType.need, child: Text('İhtiyaç')),
                  DropdownMenuItem(value: PostType.resource, child: Text('Kaynak')),
                ],
                onChanged: (v) => setState(() => _type = v ?? _type),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: const [
                  DropdownMenuItem(value: 'Kitap', child: Text('Kitap')),
                  DropdownMenuItem(value: 'Bilgisayar', child: Text('Bilgisayar')),
                  DropdownMenuItem(value: 'Ekipman', child: Text('Ekipman')),
                  DropdownMenuItem(value: 'Eğitim Materyali', child: Text('Eğitim Materyali')),
                  DropdownMenuItem(value: 'Diğer', child: Text('Diğer')),
                ],
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              if (_type == PostType.resource) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<ExchangeMode>(
                  value: _mode,
                  decoration: const InputDecoration(labelText: 'Paylaşım Biçimi'),
                  items: const [
                    DropdownMenuItem(value: ExchangeMode.trade, child: Text('Takas')),
                    DropdownMenuItem(value: ExchangeMode.rent, child: Text('Kiralama')),
                    DropdownMenuItem(value: ExchangeMode.free, child: Text('Ücretsiz')),
                    DropdownMenuItem(value: ExchangeMode.donate, child: Text('Bağış')),
                  ],
                  onChanged: (v) => setState(() => _mode = v),
                ),
              ],
              if (_type == PostType.resource && _mode == ExchangeMode.rent) ...[
                const SizedBox(height: 8),
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Ücret (₺)'),
                ),
              ],
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Başlık'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Başlık gerekli' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Açıklama'),
                maxLines: 4,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Açıklama gerekli' : null,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.check),
                  label: const Text('Oluştur'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final double? price = double.tryParse(_priceController.text.trim());
    final Post post = Post(
      id: PostRepository.instance.newId(),
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      type: _type,
      category: _category,
      exchangeMode: _type == PostType.resource ? _mode : null,
      price: _type == PostType.resource && _mode == ExchangeMode.rent ? price : null,
      location: widget.initialLocation,
    );
    Navigator.of(context).pop<Post>(post);
  }
}