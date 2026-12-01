import 'package:flutter/material.dart';

import 'data_artikel.dart';

// ======================================================
// HALAMAN DETAIL ARTIKEL
// ======================================================

class DetailArtikelPage extends StatelessWidget {
  final Artikel artikel;

  const DetailArtikelPage({super.key, required this.artikel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,

      appBar: AppBar(
        backgroundColor: kBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Baca Artikel',
          style: TextStyle(
            color: kTextDark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GAMBAR DETAIL SESUAI ARTIKEL
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                artikel.gambar,
                width: double.infinity,
                height: 220,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: 220,
                    color: kPinkLight,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: kPinkDark,
                      size: 45,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            Text(
              artikel.kategori.toUpperCase(),
              style: const TextStyle(
                color: kPinkDark,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              artikel.judul,
              style: const TextStyle(
                color: kTextDark,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(
                  Icons.menu_book_outlined,
                  color: kTextSoft,
                  size: 16,
                ),

                const SizedBox(width: 6),

                Text(
                  'LunaCare • ${artikel.menitBaca} menit baca',
                  style: const TextStyle(color: kTextSoft, fontSize: 11),
                ),
              ],
            ),

            const SizedBox(height: 18),

            const Divider(color: kBorder),

            const SizedBox(height: 18),

            Text(
              artikel.ringkasan,
              style: const TextStyle(
                color: kTextDark,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.7,
              ),
            ),

            // ISI ARTIKEL
            ...artikel.bagian.map(
              (bagian) => Padding(
                padding: const EdgeInsets.only(top: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bagian.judul,
                      style: const TextStyle(
                        color: kTextDark,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      bagian.isi,
                      style: const TextStyle(
                        color: kTextDark,
                        fontSize: 13,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kPinkLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: kPinkDark, size: 20),

                  SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      'Informasi pada artikel ini bersifat '
                      'edukasi umum dan bukan pengganti '
                      'konsultasi dengan tenaga kesehatan.',
                      style: TextStyle(
                        color: kTextDark,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
