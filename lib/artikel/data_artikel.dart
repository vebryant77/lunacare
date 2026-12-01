import 'package:flutter/material.dart';

// ======================================================
// WARNA
// ======================================================

const Color kPink = Color(0xFFD97E9E);
const Color kPinkDark = Color(0xFFC85F87);
const Color kPinkLight = Color(0xFFFFEAF1);
const Color kBackground = Color(0xFFFFF9FB);
const Color kTextDark = Color(0xFF493A42);
const Color kTextSoft = Color(0xFF8B7B83);
const Color kBorder = Color(0xFFEDE3E7);

// ======================================================
// MODEL DATA ARTIKEL
// ======================================================

class BagianArtikel {
  final String judul;
  final String isi;

  const BagianArtikel({required this.judul, required this.isi});
}

class Artikel {
  final String id;
  final String judul;
  final String kategori;
  final String gambar;
  final String ringkasan;
  final int menitBaca;
  final List<BagianArtikel> bagian;

  const Artikel({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.gambar,
    required this.ringkasan,
    required this.menitBaca,
    required this.bagian,
  });
}

// ======================================================
// DATA ARTIKEL
// ======================================================

const List<Artikel> daftarArtikel = [
  Artikel(
    id: 'siklus',
    judul: 'Memahami Siklus Menstruasi',
    kategori: 'Menstruasi',
    gambar: 'assets/images/artikel/siklus.png',
    ringkasan:
        'Pelajari bagaimana siklus menstruasi berlangsung, '
        'perubahan yang terjadi pada tubuh, dan pentingnya '
        'mencatat menstruasi secara rutin.',
    menitBaca: 5,
    bagian: [
      BagianArtikel(
        judul: 'Apa Itu Siklus Menstruasi?',
        isi:
            'Siklus menstruasi merupakan rangkaian perubahan '
            'alami yang terjadi pada sistem reproduksi. '
            'Perubahan ini dipengaruhi oleh hormon yang '
            'membantu mengatur proses menstruasi.\n\n'
            'Hari pertama keluarnya darah menstruasi dihitung '
            'sebagai hari pertama siklus. Siklus berakhir '
            'sehari sebelum menstruasi berikutnya dimulai.\n\n'
            'Panjang siklus setiap orang dapat berbeda. '
            'Siklus tidak selalu tepat 28 hari, sehingga '
            'penting untuk mengenali pola tubuh sendiri.',
      ),
      BagianArtikel(
        judul: 'Tahapan dalam Siklus Menstruasi',
        isi:
            'Secara umum, siklus menstruasi terdiri dari '
            'beberapa tahapan:\n\n'
            '1. Fase menstruasi: lapisan dinding rahim '
            'meluruh dan keluar sebagai darah menstruasi.\n\n'
            '2. Fase folikular: tubuh mulai mempersiapkan '
            'sel telur dan lapisan dinding rahim kembali '
            'menebal.\n\n'
            '3. Ovulasi: ovarium melepaskan sel telur '
            'yang telah matang.\n\n'
            '4. Fase luteal: hormon membantu mempersiapkan '
            'dinding rahim. Jika tidak terjadi kehamilan, '
            'kadar hormon berubah dan siklus kembali '
            'ke fase menstruasi.',
      ),
      BagianArtikel(
        judul: 'Mengapa Perlu Mencatat Menstruasi?',
        isi:
            'Mencatat tanggal menstruasi membantu pengguna '
            'memahami pola siklus dan perubahan yang terjadi '
            'dari waktu ke waktu.\n\n'
            'Beberapa hal yang dapat dicatat antara lain:\n\n'
            '• Tanggal mulai menstruasi.\n'
            '• Tanggal selesai menstruasi.\n'
            '• Perubahan jumlah perdarahan.\n'
            '• Keluhan seperti kram, sakit kepala, atau '
            'perubahan suasana hati.\n\n'
            'Catatan ini juga dapat membantu saat '
            'berkonsultasi dengan tenaga kesehatan.',
      ),
      BagianArtikel(
        judul: 'Hal yang Perlu Diperhatikan',
        isi:
            'Siklus menstruasi dapat berubah karena berbagai '
            'faktor, termasuk perubahan hormon, stres, '
            'dan kondisi kesehatan.\n\n'
            'Pada masa remaja, siklus juga dapat belum '
            'teratur karena tubuh masih mengalami proses '
            'perkembangan.\n\n'
            'Prediksi tanggal menstruasi dari aplikasi '
            'hanyalah perkiraan, bukan kepastian. Jika '
            'perubahan siklus terasa mengkhawatirkan, '
            'perdarahan sangat banyak, atau nyeri '
            'mengganggu aktivitas, konsultasikan dengan '
            'tenaga kesehatan.',
      ),
    ],
  ),

  Artikel(
    id: 'nyeri',
    judul: 'Tips Mengurangi Nyeri Haid',
    kategori: 'Kesehatan',
    gambar: 'assets/images/artikel/nyeri.png',
    ringkasan:
        'Kenali penyebab nyeri haid dan beberapa cara '
        'sederhana untuk membantu tubuh merasa lebih nyaman '
        'selama menstruasi.',
    menitBaca: 5,
    bagian: [
      BagianArtikel(
        judul: 'Mengapa Nyeri Haid Terjadi?',
        isi:
            'Nyeri haid atau dismenore merupakan rasa tidak '
            'nyaman yang dapat muncul sebelum atau selama '
            'menstruasi.\n\n'
            'Nyeri biasanya berkaitan dengan kontraksi '
            'rahim ketika lapisan dinding rahim meluruh. '
            'Proses ini dapat menimbulkan kram di bagian '
            'bawah perut.\n\n'
            'Pada sebagian orang, rasa nyeri juga dapat '
            'menjalar ke punggung bagian bawah atau paha. '
            'Tingkat nyeri yang dirasakan setiap orang '
            'tidak selalu sama.',
      ),
      BagianArtikel(
        judul: 'Cara Membantu Mengurangi Nyeri',
        isi:
            'Ada beberapa cara sederhana yang dapat '
            'membantu mengurangi rasa tidak nyaman, yaitu:\n\n'
            '1. Kompres hangat: gunakan bantalan hangat '
            'yang dibungkus kain pada bagian perut.\n\n'
            '2. Aktivitas ringan: berjalan santai atau '
            'melakukan peregangan lembut dapat membantu '
            'tubuh lebih rileks.\n\n'
            '3. Istirahat cukup: berikan waktu bagi tubuh '
            'untuk beristirahat ketika merasa lelah.\n\n'
            '4. Mandi air hangat: dapat membantu tubuh '
            'merasa lebih nyaman.\n\n'
            '5. Minum air yang cukup: penuhi kebutuhan '
            'cairan sepanjang hari.',
      ),
      BagianArtikel(
        judul: 'Pentingnya Mengenali Kondisi Tubuh',
        isi:
            'Setiap orang memiliki pengalaman menstruasi '
            'yang berbeda. Ada yang hanya mengalami kram '
            'ringan, sementara yang lain merasakan '
            'ketidaknyamanan lebih besar.\n\n'
            'Mencatat kapan nyeri muncul, berapa lama '
            'berlangsung, dan seberapa besar pengaruhnya '
            'terhadap aktivitas dapat membantu mengenali '
            'pola keluhan.',
      ),
      BagianArtikel(
        judul: 'Kapan Perlu Berkonsultasi?',
        isi:
            'Nyeri haid yang sangat berat, semakin '
            'memburuk, atau sampai mengganggu sekolah '
            'dan kegiatan sehari-hari sebaiknya tidak '
            'diabaikan.\n\n'
            'Periksakan diri kepada tenaga kesehatan '
            'jika nyeri terasa tidak biasa atau tidak '
            'membaik dengan perawatan sederhana.\n\n'
            'Jangan ragu meminta bantuan orang tua, '
            'wali, atau orang dewasa yang dipercaya '
            'untuk mendapatkan pemeriksaan.',
      ),
    ],
  ),

  Artikel(
    id: 'mood',
    judul: 'Menjaga Mood Saat PMS',
    kategori: 'Wellness',
    gambar: 'assets/images/artikel/mood.png',
    ringkasan:
        'Pahami hubungan perubahan hormon dengan suasana '
        'hati dan pelajari kebiasaan sederhana untuk '
        'menjaga kesejahteraan emosional.',
    menitBaca: 5,
    bagian: [
      BagianArtikel(
        judul: 'Apa Itu PMS?',
        isi:
            'Premenstrual syndrome atau PMS merupakan '
            'kumpulan gejala fisik dan emosional yang '
            'dapat muncul sebelum menstruasi.\n\n'
            'Gejala PMS dapat berbeda pada setiap orang '
            'dan bahkan dapat berubah dari satu siklus '
            'ke siklus berikutnya.\n\n'
            'Beberapa gejala yang mungkin muncul adalah '
            'perubahan suasana hati, mudah lelah, '
            'perut kembung, sakit kepala, dan rasa '
            'tidak nyaman pada tubuh.',
      ),
      BagianArtikel(
        judul: 'Mengapa Suasana Hati Bisa Berubah?',
        isi:
            'Perubahan hormon selama siklus menstruasi '
            'dapat berkaitan dengan perubahan suasana '
            'hati dan kondisi fisik.\n\n'
            'Sebagian orang mungkin merasa lebih sensitif, '
            'mudah kesal, cemas, atau membutuhkan waktu '
            'lebih banyak untuk beristirahat.\n\n'
            'Hal tersebut tidak berarti seseorang '
            'kurang mampu mengendalikan emosinya. '
            'Setiap orang memiliki respons tubuh '
            'yang berbeda.',
      ),
      BagianArtikel(
        judul: 'Cara Menjaga Suasana Hati',
        isi:
            'Beberapa kebiasaan yang dapat membantu '
            'menjaga kesejahteraan emosional antara lain:\n\n'
            '1. Tidur cukup agar tubuh memiliki waktu '
            'untuk beristirahat.\n\n'
            '2. Makan secara teratur dengan menu '
            'yang beragam dan seimbang.\n\n'
            '3. Melakukan aktivitas ringan sesuai '
            'kemampuan tubuh.\n\n'
            '4. Meluangkan waktu untuk hobi dan '
            'kegiatan yang menyenangkan.\n\n'
            '5. Berbicara dengan orang yang dipercaya '
            'ketika merasa terbebani.',
      ),
      BagianArtikel(
        judul: 'Manfaat Mencatat Mood',
        isi:
            'Mencatat suasana hati setiap hari dapat '
            'membantu mengenali perubahan emosi dan '
            'kemungkinan hubungannya dengan siklus '
            'menstruasi.\n\n'
            'Pengguna dapat menuliskan suasana hati, '
            'kualitas tidur, aktivitas, dan keluhan '
            'yang dirasakan.\n\n'
            'Jika perubahan suasana hati terasa sangat '
            'berat atau mengganggu kehidupan sehari-hari, '
            'mintalah bantuan orang terpercaya dan '
            'berkonsultasilah dengan tenaga kesehatan.',
      ),
    ],
  ),

  Artikel(
    id: 'kebersihan',
    judul: 'Menjaga Kebersihan Saat Menstruasi',
    kategori: 'Kebersihan',
    gambar: 'assets/images/artikel/kebersihan.png',
    ringkasan:
        'Pelajari kebiasaan menjaga kebersihan selama '
        'menstruasi agar tubuh tetap nyaman dan '
        'terhindar dari iritasi.',
    menitBaca: 5,
    bagian: [
      BagianArtikel(
        judul: 'Mengapa Kebersihan Menstruasi Penting?',
        isi:
            'Menjaga kebersihan selama menstruasi merupakan '
            'bagian penting dari perawatan diri.\n\n'
            'Kebiasaan yang bersih dan tepat dapat membantu '
            'menjaga kenyamanan, mengurangi kelembapan '
            'berlebih, serta mencegah iritasi pada area '
            'genital bagian luar.\n\n'
            'Menstruasi merupakan proses alami, sehingga '
            'tidak perlu merasa malu untuk mempelajari '
            'cara merawat diri dengan benar.',
      ),
      BagianArtikel(
        judul: 'Memilih dan Mengganti Produk Menstruasi',
        isi:
            'Produk menstruasi tersedia dalam beberapa '
            'jenis, seperti pembalut, tampon, menstrual '
            'cup, dan pakaian dalam khusus menstruasi.\n\n'
            'Pilih produk yang sesuai dengan kebutuhan '
            'dan kenyamanan masing-masing.\n\n'
            'Jika menggunakan pembalut, gantilah secara '
            'berkala sesuai jumlah perdarahan dan petunjuk '
            'pada kemasan. Jangan menunggu sampai terasa '
            'penuh atau tidak nyaman.\n\n'
            'Produk yang dapat digunakan kembali harus '
            'dibersihkan dan dirawat sesuai petunjuk '
            'produsennya.',
      ),
      BagianArtikel(
        judul: 'Kebiasaan Bersih yang Dianjurkan',
        isi:
            'Beberapa kebiasaan sederhana yang dapat '
            'diterapkan selama menstruasi:\n\n'
            '1. Cuci tangan sebelum dan sesudah '
            'mengganti produk menstruasi.\n\n'
            '2. Bersihkan area genital bagian luar '
            'dengan lembut menggunakan air bersih.\n\n'
            '3. Hindari penggunaan produk pembersih '
            'berpewangi yang dapat menyebabkan iritasi.\n\n'
            '4. Gunakan pakaian dalam yang bersih '
            'dan nyaman.\n\n'
            '5. Simpan produk menstruasi di tempat '
            'yang bersih dan kering.\n\n'
            '6. Buang produk sekali pakai ke tempat '
            'sampah yang sesuai.',
      ),
      BagianArtikel(
        judul: 'Perhatikan Keluhan pada Tubuh',
        isi:
            'Kenali perubahan yang terasa tidak biasa, '
            'seperti iritasi berulang, rasa gatal, nyeri, '
            'atau keluhan lain yang tidak kunjung membaik.\n\n'
            'Jika mengalami keluhan tersebut, konsultasikan '
            'dengan tenaga kesehatan agar mendapatkan '
            'penjelasan dan penanganan yang sesuai.\n\n'
            'Menjaga kebersihan bukan tentang menggunakan '
            'banyak produk, melainkan menerapkan kebiasaan '
            'yang tepat dan aman.',
      ),
    ],
  ),

  Artikel(
    id: 'nutrisi',
    judul: 'Pola Makan Saat Menstruasi',
    gambar: 'assets/images/artikel/nutrisi.png',
    kategori: 'Nutrisi',
    ringkasan:
        'Kenali pentingnya makanan beragam, zat gizi, '
        'dan kebutuhan cairan untuk mendukung kesehatan '
        'tubuh selama menstruasi.',
    menitBaca: 5,
    bagian: [
      BagianArtikel(
        judul: 'Mengapa Nutrisi Penting?',
        isi:
            'Tubuh membutuhkan energi dan berbagai zat '
            'gizi setiap hari, termasuk selama menstruasi.\n\n'
            'Pola makan yang beragam dan seimbang membantu '
            'memenuhi kebutuhan tubuh untuk menjalankan '
            'aktivitas sehari-hari.\n\n'
            'Tidak ada satu jenis makanan yang dapat '
            'mengatasi seluruh keluhan menstruasi. '
            'Karena itu, penting untuk membiasakan '
            'pola makan yang bervariasi.',
      ),
      BagianArtikel(
        judul: 'Mengenal Zat Gizi yang Dibutuhkan',
        isi:
            'Berbagai zat gizi memiliki peran penting '
            'bagi kesehatan tubuh:\n\n'
            '1. Karbohidrat: menjadi salah satu sumber '
            'energi untuk beraktivitas.\n\n'
            '2. Protein: membantu pertumbuhan dan '
            'perbaikan jaringan tubuh.\n\n'
            '3. Zat besi: membantu pembentukan hemoglobin '
            'yang membawa oksigen dalam darah.\n\n'
            '4. Vitamin dan mineral: mendukung berbagai '
            'fungsi tubuh dan menjaga kesehatan secara '
            'keseluruhan.\n\n'
            '5. Serat: membantu menjaga kesehatan '
            'sistem pencernaan.',
      ),
      BagianArtikel(
        judul: 'Pilihan Makanan Sehari-hari',
        isi:
            'Usahakan mengonsumsi makanan yang beragam '
            'dari beberapa kelompok berikut:\n\n'
            '• Sayuran, seperti bayam, wortel, dan brokoli.\n'
            '• Buah-buahan, seperti pisang, jeruk, dan pepaya.\n'
            '• Sumber protein, seperti telur, ikan, '
            'tempe, dan kacang-kacangan.\n'
            '• Sumber karbohidrat, seperti nasi, '
            'kentang, dan berbagai jenis biji-bijian.\n\n'
            'Makanan sumber zat besi dapat menjadi '
            'bagian dari pola makan seimbang, terutama '
            'karena tubuh kehilangan darah selama '
            'menstruasi.',
      ),
      BagianArtikel(
        judul: 'Penuhi Kebutuhan Cairan',
        isi:
            'Air membantu menjaga fungsi tubuh dan '
            'mendukung proses pencernaan serta '
            'pengaturan suhu tubuh.\n\n'
            'Biasakan minum air secara teratur sepanjang '
            'hari. Kebutuhan cairan dapat berbeda '
            'bergantung pada aktivitas dan kondisi '
            'masing-masing orang.\n\n'
            'Selain itu, usahakan makan secara teratur '
            'dan jangan mengabaikan rasa lapar. '
            'Tubuh membutuhkan asupan yang cukup '
            'untuk menunjang aktivitas sehari-hari.',
      ),
    ],
  ),
];
