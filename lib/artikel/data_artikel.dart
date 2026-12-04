// Model artikel Firestore. Data awal berada di artikel_seed.json.
class BagianArtikel {
  final String judul;
  final String isi;

  const BagianArtikel({required this.judul, required this.isi});

  factory BagianArtikel.fromMap(Map<String, dynamic> data) {
    return BagianArtikel(
      judul: data['judul'] as String,
      isi: data['isi'] as String,
    );
  }

  Map<String, dynamic> toMap() => {'judul': judul, 'isi': isi};
}

class Artikel {
  final String id;
  final String judul;
  final String kategori;
  final String gambar;
  final String ringkasan;
  final int menitBaca;
  final List<BagianArtikel> bagian;
  final int urutan;
  final String sumber;

  const Artikel({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.gambar,
    required this.ringkasan,
    required this.menitBaca,
    required this.bagian,
    this.urutan = 9999,
    this.sumber = '',
  });

  factory Artikel.fromMap(String id, Map<String, dynamic> data) {
    return Artikel(
      id: id,
      judul: data['judul'] as String,
      kategori: data['kategori'] as String,
      gambar: data['gambar'] as String? ?? '',
      ringkasan: data['ringkasan'] as String,
      menitBaca: (data['menitBaca'] as num).toInt(),
      urutan: (data['urutan'] as num?)?.toInt() ?? 9999,
      sumber: data['sumber'] as String? ?? '',
      bagian: (data['bagian'] as List)
          .map(
            (item) =>
                BagianArtikel.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
    'judul': judul,
    'kategori': kategori,
    'gambar': gambar,
    'ringkasan': ringkasan,
    'menitBaca': menitBaca,
    'bagian': bagian.map((item) => item.toMap()).toList(),
    'urutan': urutan,
    'sumber': sumber,
  };
}
