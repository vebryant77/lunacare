import 'package:flutter/material.dart';

import 'data_artikel.dart';
import 'detail_artikel_page.dart';

export 'data_artikel.dart';
export 'detail_artikel_page.dart';

// ======================================================
// HALAMAN SEMUA ARTIKEL
// ======================================================

class ArtikelPage extends StatefulWidget {
  const ArtikelPage({super.key});

  @override
  State<ArtikelPage> createState() => _ArtikelPageState();
}

class _ArtikelPageState extends State<ArtikelPage> {
  final TextEditingController searchController = TextEditingController();

  String kategoriDipilih = 'Semua';

  final List<String> kategori = [
    'Semua',
    'Menstruasi',
    'Kesehatan',
    'Wellness',
    'Kebersihan',
    'Nutrisi',
  ];

  // ====================================================
  // FILTER ARTIKEL
  // ====================================================

  List<Artikel> get hasilArtikel {
    final keyword = searchController.text.trim().toLowerCase();

    return daftarArtikel.where((artikel) {
      final cocokKategori =
          kategoriDipilih == 'Semua' || artikel.kategori == kategoriDipilih;

      final cocokPencarian =
          keyword.isEmpty ||
          artikel.judul.toLowerCase().contains(keyword) ||
          artikel.kategori.toLowerCase().contains(keyword) ||
          artikel.ringkasan.toLowerCase().contains(keyword);

      return cocokKategori && cocokPencarian;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ====================================================
  // BUKA DETAIL
  // ====================================================

  void bukaArtikel(Artikel artikel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailArtikelPage(artikel: artikel),
      ),
    );
  }

  // ====================================================
  // BUILD
  // ====================================================

  @override
  Widget build(BuildContext context) {
    final hasil = hasilArtikel;

    return Scaffold(
      backgroundColor: kBackground,

      appBar: AppBar(
        backgroundColor: kBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Artikel',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: kTextDark,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Artikel Kesehatan',
              style: TextStyle(
                color: kTextDark,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Informasi seputar menstruasi, kesehatan, '
              'dan kondisi tubuh.',
              style: TextStyle(color: kTextSoft, fontSize: 12, height: 1.5),
            ),

            const SizedBox(height: 22),

            // ==========================================
            // PENCARIAN
            // ==========================================
            TextField(
              controller: searchController,
              onChanged: (_) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Cari artikel...',
                prefixIcon: const Icon(Icons.search, color: kTextSoft),
                suffixIcon: searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          searchController.clear();
                          setState(() {});
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: kBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: kBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: kPink),
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Kategori',
              style: TextStyle(
                color: kTextDark,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // ==========================================
            // FILTER KATEGORI
            // ==========================================
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: kategori.map((item) {
                  final aktif = item == kategoriDipilih;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item),
                      selected: aktif,
                      showCheckmark: false,
                      backgroundColor: Colors.white,
                      selectedColor: kPinkLight,
                      side: BorderSide(color: aktif ? kPink : kBorder),
                      labelStyle: TextStyle(
                        color: aktif ? kPinkDark : kTextDark,
                        fontSize: 12,
                      ),
                      onSelected: (_) {
                        setState(() {
                          kategoriDipilih = item;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 26),

            Row(
              children: [
                const Text(
                  'Daftar Artikel',
                  style: TextStyle(
                    color: kTextDark,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${hasil.length} artikel',
                  style: const TextStyle(color: kTextSoft, fontSize: 11),
                ),
              ],
            ),

            const SizedBox(height: 13),

            // ==========================================
            // HASIL PENCARIAN
            // ==========================================
            if (hasil.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kBorder),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.search_off, color: kTextSoft, size: 32),
                    SizedBox(height: 10),
                    Text(
                      'Artikel tidak ditemukan',
                      style: TextStyle(
                        color: kTextDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Coba kata kunci atau kategori lain.',
                      style: TextStyle(color: kTextSoft, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              ...hasil.map(
                (artikel) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: KartuArtikel(
                    artikel: artikel,
                    onTap: () => bukaArtikel(artikel),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// KARTU ARTIKEL
// ======================================================

class KartuArtikel extends StatelessWidget {
  final Artikel artikel;
  final VoidCallback onTap;

  const KartuArtikel({super.key, required this.artikel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // GAMBAR SESUAI ARTIKEL
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                child: Image.asset(
                  artikel.gambar,
                  width: double.infinity,
                  height: 155,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: 155,
                      color: kPinkLight,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: kPinkDark,
                        size: 40,
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artikel.kategori,
                      style: const TextStyle(color: kPinkDark, fontSize: 11),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      artikel.judul,
                      style: const TextStyle(
                        color: kTextDark,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      artikel.ringkasan,
                      style: const TextStyle(
                        color: kTextSoft,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_outlined,
                          size: 15,
                          color: kTextSoft,
                        ),

                        const SizedBox(width: 5),

                        Text(
                          '${artikel.menitBaca} menit baca',
                          style: const TextStyle(
                            color: kTextSoft,
                            fontSize: 11,
                          ),
                        ),

                        const Spacer(),

                        const Text(
                          'Baca Artikel',
                          style: TextStyle(
                            color: kPinkDark,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(width: 4),

                        const Icon(
                          Icons.chevron_right,
                          color: kPinkDark,
                          size: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
