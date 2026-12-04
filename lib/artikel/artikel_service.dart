import 'package:cloud_firestore/cloud_firestore.dart';

import 'data_artikel.dart';

class ArtikelService {
  static Stream<List<Artikel>> watchPublished() {
    return FirebaseFirestore.instance
        .collection('articles')
        .where('isPublished', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map((doc) => Artikel.fromMap(doc.id, doc.data()))
              .toList();
          items.sort((a, b) {
            final order = a.urutan.compareTo(b.urutan);
            return order != 0 ? order : a.id.compareTo(b.id);
          });
          return items;
        });
  }
}
