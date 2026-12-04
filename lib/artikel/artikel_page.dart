import 'package:flutter/material.dart';

import 'data_artikel.dart';
import 'artikel_feed.dart';
import 'gambar_artikel.dart';
import 'detail_artikel_page.dart';

export 'data_artikel.dart';
export 'detail_artikel_page.dart';
export 'artikel_feed.dart';
export 'gambar_artikel.dart';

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

  List<Artikel> hasilArtikel(List<Artikel> daftar) {
    final keyword = searchController.text.trim().toLowerCase();

    return daftar.where((artikel) {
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Artikel',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: scheme.onSurface,
          ),
        ),
      ),

      body: ArtikelFeed(
        builder: (context, daftar) {
          final hasil = hasilArtikel(daftar);
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Artikel Kesehatan',
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Informasi seputar menstruasi, kesehatan, '
                  'dan kondisi tubuh.',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                    height: 1.5,
                  ),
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
                    hintStyle: TextStyle(color: scheme.onSurfaceVariant),
                    prefixIcon: Icon(
                      Icons.search,
                      color: scheme.onSurfaceVariant,
                    ),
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
                    fillColor: scheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: scheme.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: scheme.outlineVariant),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: scheme.primary),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'Kategori',
                  style: TextStyle(
                    color: scheme.onSurface,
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
                          backgroundColor: scheme.surface,
                          selectedColor: scheme.secondaryContainer,
                          side: BorderSide(
                            color: aktif
                                ? scheme.primary
                                : scheme.outlineVariant,
                          ),
                          labelStyle: TextStyle(
                            color: aktif
                                ? scheme.onSecondaryContainer
                                : scheme.onSurface,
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
                    Text(
                      'Daftar Artikel',
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${hasil.length} artikel',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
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
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off,
                          color: scheme.onSurfaceVariant,
                          size: 32,
                        ),
                        SizedBox(height: 10),
                        Text(
                          daftar.isEmpty
                              ? 'Belum ada artikel terbit'
                              : 'Artikel tidak ditemukan',
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          daftar.isEmpty
                              ? 'Artikel akan muncul setelah dipublikasikan.'
                              : 'Coba kata kunci atau kategori lain.',
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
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
          );
        },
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.outlineVariant),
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
                child: GambarArtikel(gambar: artikel.gambar, height: 155),
              ),

              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artikel.kategori,
                      style: TextStyle(color: scheme.primary, fontSize: 11),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      artikel.judul,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      artikel.ringkasan,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Icon(
                          Icons.access_time_outlined,
                          size: 15,
                          color: scheme.onSurfaceVariant,
                        ),

                        const SizedBox(width: 5),

                        Text(
                          '${artikel.menitBaca} menit baca',
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),

                        const Spacer(),

                        Text(
                          'Baca Artikel',
                          style: TextStyle(
                            color: scheme.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(width: 4),

                        Icon(
                          Icons.chevron_right,
                          color: scheme.primary,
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
