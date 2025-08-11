import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../models/post.dart';

class PostRepository {
  PostRepository._();
  static final PostRepository instance = PostRepository._();

  final ValueNotifier<List<Post>> posts = ValueNotifier<List<Post>>(<Post>[]);

  void addPost(Post post) {
    final List<Post> updated = List<Post>.from(posts.value)..add(post);
    posts.value = updated;
  }

  List<Post> filtered({Set<PostType>? types}) {
    final List<Post> current = posts.value;
    if (types == null || types.isEmpty) return current;
    return current.where((Post p) => types.contains(p.type)).toList();
  }

  String newId() => Random().nextInt(1 << 31).toString();

  void seedDemo({LatLng? center}) {
    final LatLng base = center ?? LatLng(39.9208, 32.8541);
    final List<Post> demo = <Post>[
      Post(
        id: newId(),
        title: 'Mahalle parkı için ışıklandırma',
        description: 'Akşam kullanımını artırmak için aydınlatma talebi.',
        type: PostType.idea,
        category: 'Altyapı',
        location: LatLng(base.latitude + 0.01, base.longitude + 0.01),
      ),
      Post(
        id: newId(),
        title: 'Lise düzeyi matematik kitabı',
        description: 'Kısa süreliğine ödünç arıyorum.',
        type: PostType.need,
        category: 'Kitap',
        location: LatLng(base.latitude - 0.008, base.longitude + 0.006),
      ),
      Post(
        id: newId(),
        title: 'Dizüstü bilgisayar (kiralık)',
        description: '1 hafta için uygun fiyata kiralanabilir.',
        type: PostType.resource,
        category: 'Bilgisayar',
        exchangeMode: ExchangeMode.rent,
        price: 300,
        location: LatLng(base.latitude - 0.006, base.longitude - 0.01),
      ),
    ];
    posts.value = <Post>[...posts.value, ...demo];
  }
}