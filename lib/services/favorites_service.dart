import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/photo_item.dart';

typedef DocMap = Map<String, dynamic>;

class FavoritesService extends ChangeNotifier {
  StreamSubscription? _favSub;
  StreamSubscription? _colSub;

  CollectionReference? _favCol;
  CollectionReference? _collectionsCol;

  List<PhotoItem> items = [];
  Map<String, List<PhotoItem>> collections = {};

  bool isFavorite(int id) => items.any((photo) => photo.id == id);

 PhotoItem _parsePhoto(DocMap data) {
  return PhotoItem.fromPexelsJson(data);
}

  void start(String userId) {
    stop();
    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
    _favCol = userDoc.collection('favorites');
    _collectionsCol = userDoc.collection('collections');

    _favSub = _favCol!.snapshots().listen((snapshot) {
      items = snapshot.docs
          .map((doc) => _parsePhoto(DocMap.from(doc.data() as Map)))
          .toList();
      notifyListeners();
    });

    _colSub = _collectionsCol!.snapshots().listen((snapshot) {
      final map = <String, List<PhotoItem>>{};
      for (final doc in snapshot.docs) {
        final data = DocMap.from(doc.data() as Map);
        final rawPhotos = (data['photos'] as List? ?? const []);
        map[doc.id] = rawPhotos
            .map((e) => _parsePhoto(DocMap.from(e as Map)))
            .toList();
      }
      collections = map;
      notifyListeners();
    });
  }

  void stop() {
    _favSub?.cancel();
    _colSub?.cancel();
    _favSub = null;
    _colSub = null;
    _favCol = null;
    _collectionsCol = null;
    items = [];
    collections = {};
    notifyListeners();
  }

  Future<void> toggleFavorite(PhotoItem photo) async {
    final doc = _favCol?.doc('${photo.id}');
    if (doc == null) return;
    if (isFavorite(photo.id)) {
      await doc.delete();
    } else {
      await doc.set(photo.toMap());
    }
  }

  Future<void> createCollection(String name) async {
    final clean = name.trim();
    if (clean.isEmpty || _collectionsCol == null) return;
    await _collectionsCol!.doc(clean).set(
      {'name': clean, 'photos': []},
      SetOptions(merge: true),
    );
  }

  Future<void> addPhotoToCollection(
    String collectionName,
    PhotoItem photo,
  ) async {
    final doc = _collectionsCol?.doc(collectionName);
    if (doc == null) return;
    final current = List<PhotoItem>.from(
      collections[collectionName] ?? const [],
    );
    if (current.any((p) => p.id == photo.id)) return;
    current.add(photo);
    await doc.set({
      'name': collectionName,
      'photos': current.map((p) => p.toMap()).toList(),
    }, SetOptions(merge: true));
  }
}

final favoritesService = FavoritesService();