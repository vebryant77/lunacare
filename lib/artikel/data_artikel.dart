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
    id: 'menstruasi',
    judul: 'Mengenal Menstruasi Lebih Dekat',
    kategori: 'Menstruasi',
    gambar: 'assets/images/artikel/menstruasi.png',
    ringkasan: 'Kenali apa itu menstruasi, bagaimana prosesnya, perubahan yang terjadi pada tubuh, dan cara menjaga diri selama menstruasi.',
    menitBaca: 7,
    bagian: [
      BagianArtikel(
        judul: 'Apa Itu Menstruasi?',
        isi:
            'Menstruasi adalah proses alami yang dialami banyak perempuan ketika lapisan dinding rahim meluruh dan keluar melalui vagina dalam bentuk darah. Proses ini merupakan bagian dari siklus reproduksi tubuh.\n\n'
            'Menstruasi biasanya mulai terjadi pada masa pubertas, tetapi waktu pertama kali setiap orang mengalaminya bisa berbeda. Menstruasi bukan penyakit dan bukan sesuatu yang perlu membuat seseorang merasa malu.\n\n'
            'Darah menstruasi berasal dari lapisan dinding rahim yang meluruh. Warnanya dapat berbeda-beda, mulai dari merah terang hingga merah tua atau kecokelatan.',
      ),
      BagianArtikel(
        judul: 'Bagaimana Prosesnya?',
        isi:
            'Tubuh mengalami perubahan hormon sepanjang siklus menstruasi. Hormon membantu mengatur perubahan pada ovarium dan dinding rahim.\n\n'
            'Pada awal siklus, lapisan dinding rahim mulai menebal sebagai persiapan jika terjadi kehamilan. Ovarium juga mengalami proses pematangan sel telur.\n\n'
            'Jika tidak terjadi kehamilan, lapisan dinding rahim yang telah menebal akan meluruh. Lapisan tersebut keluar melalui vagina sebagai darah menstruasi. Setelah menstruasi selesai, tubuh kembali menjalani tahapan siklus berikutnya.\n\n'
            'Proses ini terjadi secara alami dan merupakan salah satu tanda bahwa tubuh sedang mengalami perubahan selama masa pubertas.',
      ),
      BagianArtikel(
        judul: 'Apakah Siklus Setiap Orang Sama?',
        isi:
            'Tidak selalu. Panjang siklus dan lama menstruasi dapat berbeda pada setiap orang. Siklus dihitung dari hari pertama menstruasi hingga sehari sebelum menstruasi berikutnya dimulai.\n\n'
            'Pada masa remaja, siklus menstruasi bisa belum teratur karena tubuh masih mengalami penyesuaian. Menstruasi juga dapat berlangsung dengan jumlah darah dan lama waktu yang berbeda-beda.\n\n'
            'Mencatat tanggal mulai dan selesai menstruasi dapat membantu mengenali pola tubuh sendiri. Catatan tersebut juga bisa berguna jika suatu saat ingin bertanya kepada tenaga kesehatan.\n\n'
            'Tidak perlu membandingkan siklus dengan teman, karena pengalaman menstruasi setiap orang bisa berbeda.',
      ),
      BagianArtikel(
        judul: 'Perubahan yang Mungkin Dirasakan',
        isi:
            'Selama menstruasi, sebagian orang mungkin merasakan kram pada perut bagian bawah, nyeri punggung, mudah lelah, atau perubahan suasana hati. Ada juga yang hanya mengalami sedikit keluhan.\n\n'
            'Setiap tubuh memiliki respons yang berbeda. Keluhan ringan dapat terjadi, tetapi rasa sakit yang sangat berat atau sampai mengganggu kegiatan sehari-hari tidak sebaiknya diabaikan.\n\n'
            'Istirahat yang cukup, makan secara teratur, minum air putih, dan melakukan aktivitas ringan sesuai kenyamanan dapat membantu menjaga tubuh tetap nyaman.',
      ),
      BagianArtikel(
        judul: 'Cara Menjaga Diri Saat Menstruasi',
        isi:
            'Menjaga kebersihan selama menstruasi merupakan bagian dari perawatan diri. Gunakan produk menstruasi yang bersih dan sesuai kebutuhan, serta ganti secara teratur mengikuti petunjuk pemakaiannya.\n\n'
            'Biasakan mencuci tangan sebelum dan sesudah mengganti produk menstruasi. Bersihkan area genital bagian luar dengan lembut menggunakan air bersih, lalu gunakan pakaian dalam yang bersih dan nyaman.\n\n'
            'Menstruasi tidak menghalangi seseorang untuk mandi, belajar, atau melakukan kegiatan sehari-hari jika tubuh terasa nyaman. Berikan waktu untuk beristirahat jika merasa lelah.',
      ),
      BagianArtikel(
        judul: 'Kapan Perlu Meminta Bantuan?',
        isi:
            'Jika menstruasi terasa sangat mengganggu aktivitas, perdarahan sangat banyak, atau muncul keluhan yang membuat khawatir, ceritakan kepada orang dewasa tepercaya dan konsultasikan dengan tenaga kesehatan.\n\n'
            'Meminta bantuan bukan berarti berlebihan. Orang tua, wali, guru, atau tenaga kesehatan dapat membantu memberikan informasi dan dukungan yang tepat.\n\n'
            'Mengenali tubuh sendiri dan bertanya ketika ada hal yang belum dipahami merupakan bagian penting dari menjaga kesehatan.',
      ),
    ],
  ),
  Artikel(
    id: 'kebersihan_diri',
    judul: 'Cara Menjaga Kebersihan Diri',
    kategori: 'Kebersihan',
    gambar: 'assets/images/artikel/kebersihan_diri.png',
    ringkasan: 'Pelajari kebiasaan sederhana untuk menjaga kebersihan tubuh, terutama saat menstruasi.',
    menitBaca: 5,
    bagian: [
      BagianArtikel(
        judul: 'Pentingnya Kebersihan Diri',
        isi:
            'Menjaga kebersihan diri membantu tubuh tetap nyaman dan mendukung kesehatan. Kebiasaan sederhana yang dilakukan setiap hari dapat memberikan manfaat bagi tubuh.\n\n'
            'Kebersihan diri mencakup kebiasaan seperti mandi, mencuci tangan, memakai pakaian bersih, dan merawat tubuh dengan cara yang tepat. Kebiasaan ini juga membantu kita merasa lebih segar saat belajar dan melakukan kegiatan sehari-hari.\n\n'
            'Saat menstruasi, menjaga kebersihan tetap penting. Menstruasi merupakan proses alami, sehingga tidak perlu merasa malu untuk mempelajari cara merawat diri.',
      ),
      BagianArtikel(
        judul: 'Menjaga Kebersihan Saat Menstruasi',
        isi:
            'Saat menstruasi, gunakan produk menstruasi yang bersih dan sesuai kebutuhan. Jika menggunakan pembalut, gantilah secara teratur sesuai jumlah perdarahan dan petunjuk pada kemasan. Jangan menunggu sampai terasa penuh atau tidak nyaman.\n\n'
            'Cuci tangan sebelum dan sesudah mengganti pembalut. Bersihkan area genital bagian luar dengan lembut menggunakan air bersih. Membasuh dari arah depan ke belakang dapat membantu menjaga kebersihan.\n\n'
            'Setelah dibersihkan, keringkan dengan lembut dan gunakan pakaian dalam yang bersih serta nyaman. Hindari penggunaan produk berpewangi pada area genital karena dapat menyebabkan iritasi.',
      ),
      BagianArtikel(
        judul: 'Memilih Produk yang Nyaman',
        isi:
            'Produk menstruasi tersedia dalam beberapa jenis, termasuk pembalut dan produk lain yang dirancang untuk menampung darah menstruasi. Pilih produk yang sesuai dengan kebutuhan dan terasa nyaman digunakan.\n\n'
            'Perhatikan petunjuk penggunaan pada kemasan. Pastikan produk masih bersih, belum melewati masa penggunaannya jika tercantum, dan disimpan di tempat yang bersih serta kering.\n\n'
            'Jika menggunakan produk yang dapat dipakai kembali, bersihkan dan rawat sesuai petunjuk produsennya. Jika belum yakin cara menggunakannya, mintalah penjelasan dari orang dewasa tepercaya atau tenaga kesehatan.',
      ),
      BagianArtikel(
        judul: 'Kebiasaan Sehari-hari',
        isi:
            'Kebersihan diri tidak hanya perlu diperhatikan saat menstruasi. Biasakan mandi secara teratur, mencuci tangan dengan sabun, memakai pakaian bersih, dan mengganti pakaian dalam setiap hari.\n\n'
            'Setelah beraktivitas atau berkeringat, ganti pakaian jika terasa lembap. Keringkan tubuh dengan baik setelah mandi dan simpan pakaian bersih di tempat yang tidak lembap.\n\n'
            'Membawa perlengkapan pribadi seperti pembalut cadangan, pakaian dalam, dan kantong untuk menyimpan barang yang diperlukan dapat membantu saat menstruasi datang ketika sedang beraktivitas di luar rumah.',
      ),
      BagianArtikel(
        judul: 'Mengelola Perlengkapan Menstruasi',
        isi:
            'Simpan perlengkapan menstruasi di tempat yang bersih dan mudah dijangkau. Periksa persediaan secara berkala agar tidak kehabisan saat dibutuhkan.\n\n'
            'Produk sekali pakai sebaiknya dibungkus sebelum dibuang ke tempat sampah. Jangan membuang pembalut atau produk menstruasi ke dalam toilet karena dapat menyumbat saluran air.\n\n'
            'Jika sedang berada di sekolah atau tempat umum dan membutuhkan bantuan, kamu bisa meminta bantuan kepada orang dewasa yang dipercaya.',
      ),
      BagianArtikel(
        judul: 'Kapan Perlu Meminta Bantuan?',
        isi:
            'Perhatikan keluhan yang terasa tidak biasa, seperti iritasi berulang, rasa gatal, nyeri, atau keluhan lain yang tidak kunjung membaik.\n\n'
            'Jika mengalami keluhan tersebut, ceritakan kepada orang dewasa tepercaya dan konsultasikan dengan tenaga kesehatan agar mendapatkan penjelasan yang sesuai.\n\n'
            'Menjaga kebersihan bukan berarti harus menggunakan banyak produk. Yang terpenting adalah menerapkan kebiasaan yang tepat, bersih, dan nyaman bagi tubuh.',
      ),
    ],
  ),

  Artikel(
    id: 'makanan_bergizi',
    judul: 'Makanan Bergizi untuk Tubuh',
    kategori: 'Nutrisi',
    gambar: 'assets/images/artikel/makanan_bergizi.png',
    ringkasan: 'Kenali pilihan makanan bergizi yang membantu menjaga energi dan kesehatan tubuh.',
    menitBaca: 5,
    bagian: [
      BagianArtikel(
        judul: 'Mengapa Nutrisi Penting?',
        isi:
            'Tubuh membutuhkan berbagai zat gizi untuk menjalankan fungsinya. Makanan bergizi membantu menjaga energi, mendukung pertumbuhan, dan memelihara kesehatan.\n\n'
            'Tidak ada satu jenis makanan yang dapat memenuhi semua kebutuhan tubuh. Karena itu, penting untuk mengonsumsi makanan yang beragam setiap hari.\n\n'
            'Kebutuhan gizi dapat berbeda sesuai usia, aktivitas, dan kondisi tubuh. Makan secara teratur dan memilih makanan yang bervariasi merupakan kebiasaan baik untuk mendukung kesehatan.',
      ),
      BagianArtikel(
        judul: 'Mengenal Zat Gizi yang Dibutuhkan',
        isi:
            'Tubuh membutuhkan beberapa jenis zat gizi dengan fungsi yang berbeda:\n\n'
            '1. Karbohidrat: menjadi salah satu sumber energi untuk belajar, bermain, dan melakukan aktivitas sehari-hari.\n\n'
            '2. Protein: membantu pertumbuhan serta perbaikan jaringan tubuh. Protein dapat diperoleh dari telur, ikan, daging, tempe, tahu, dan kacang-kacangan.\n\n'
            '3. Lemak: membantu tubuh menyimpan energi dan mendukung beberapa fungsi tubuh. Pilih sumber lemak yang beragam, seperti ikan, kacang-kacangan, dan minyak dari tumbuhan.\n\n'
            '4. Vitamin dan mineral: mendukung berbagai fungsi tubuh. Buah dan sayuran merupakan sumber beragam vitamin dan mineral.\n\n'
            '5. Serat: membantu menjaga kesehatan sistem pencernaan. Serat dapat ditemukan pada sayuran, buah, kacang-kacangan, dan biji-bijian.',
      ),
      BagianArtikel(
        judul: 'Sumber Zat Besi',
        isi:
            'Zat besi dibutuhkan tubuh untuk membantu pembentukan hemoglobin, yaitu bagian dari sel darah merah yang membawa oksigen ke seluruh tubuh.\n\n'
            'Zat besi dapat diperoleh dari berbagai makanan, seperti daging, ikan, telur, kacang-kacangan, dan sayuran hijau. Mengonsumsi makanan yang beragam membantu tubuh memperoleh zat gizi yang dibutuhkan.\n\n'
            'Saat menstruasi, tubuh kehilangan darah. Karena itu, makanan yang mengandung zat besi dapat menjadi bagian dari pola makan seimbang. Jika sering merasa sangat lelah atau khawatir tentang kesehatan, bicarakan dengan orang dewasa tepercaya atau tenaga kesehatan.',
      ),
      BagianArtikel(
        judul: 'Pilihan Makanan Sehari-hari',
        isi:
            'Usahakan mengonsumsi makanan yang beragam dari beberapa kelompok berikut:\n\n'
            '• Sayuran, seperti bayam, wortel, brokoli, dan kangkung.\n'
            '• Buah-buahan, seperti pisang, jeruk, pepaya, dan apel.\n'
            '• Sumber protein, seperti telur, ikan, ayam, tempe, tahu, dan kacang-kacangan.\n'
            '• Sumber karbohidrat, seperti nasi, kentang, jagung, dan berbagai jenis biji-bijian.\n'
            '• Sumber lemak, seperti ikan, kacang-kacangan, dan minyak dari tumbuhan.\n\n'
            'Kamu tidak harus selalu makan menu yang sama. Memilih makanan yang bervariasi dapat membantu memenuhi kebutuhan zat gizi. Sesuaikan pilihan makanan dengan kebutuhan, kebiasaan, dan ketersediaan makanan di rumah.',
      ),
      BagianArtikel(
        judul: 'Jangan Lupakan Air Putih',
        isi:
            'Air membantu menjaga fungsi tubuh, mendukung proses pencernaan, dan membantu mengatur suhu tubuh.\n\n'
            'Biasakan minum air secara teratur sepanjang hari, termasuk saat beraktivitas dan ketika merasa haus. Membawa botol minum sendiri dapat membantu mengingatkan untuk minum.\n\n'
            'Kebutuhan cairan setiap orang dapat berbeda, bergantung pada aktivitas dan kondisi masing-masing. Air putih bisa menjadi pilihan utama untuk memenuhi kebutuhan cairan.',
      ),
      BagianArtikel(
        judul: 'Membangun Kebiasaan Makan Seimbang',
        isi:
            'Makan seimbang bukan berarti harus memilih makanan yang mahal atau mengikuti aturan yang rumit. Mulailah dengan membiasakan makanan yang beragam dan makan secara teratur.\n\n'
            'Usahakan ada sumber makanan pokok, protein, serta sayur atau buah dalam pilihan makan sehari-hari. Jika memungkinkan, variasikan jenis makanan dari hari ke hari.\n\n'
            'Tidak perlu merasa bersalah karena sesekali memilih makanan yang berbeda. Yang penting adalah kebiasaan makan secara keseluruhan dan memenuhi kebutuhan tubuh dengan cukup.',
      ),
    ],
  ),

  Artikel(
    id: 'mitos_fakta',
    judul: 'Mitos dan Fakta Seputar Menstruasi',
    kategori: 'Menstruasi',
    gambar: 'assets/images/artikel/mitos_fakta.png',
    ringkasan: 'Cari tahu berbagai informasi seputar menstruasi agar tidak mudah percaya pada mitos.',
    menitBaca: 5,
    bagian: [
      BagianArtikel(
        judul: 'Mitos: Menstruasi Harus Selalu Teratur',
        isi:
            'Faktanya, siklus menstruasi dapat berbeda pada setiap orang. Pada masa remaja, siklus juga bisa belum teratur karena tubuh masih mengalami penyesuaian.\n\n'
            'Panjang siklus dan lama menstruasi tidak selalu sama setiap bulan. Mencatat tanggal menstruasi dapat membantu mengenali pola tubuh sendiri.\n\n'
            'Jika perubahan siklus terasa mengkhawatirkan atau disertai keluhan yang mengganggu, ceritakan kepada orang dewasa tepercaya dan konsultasikan dengan tenaga kesehatan.',
      ),
      BagianArtikel(
        judul: 'Mitos: Saat Menstruasi Tidak Boleh Mandi',
        isi:
            'Faktanya, mandi tetap boleh dilakukan saat menstruasi. Menjaga kebersihan tubuh dapat membantu memberikan rasa nyaman dan segar.\n\n'
            'Gunakan air bersih dan bersihkan tubuh dengan cara yang biasa dilakukan. Tidak ada keharusan untuk menghindari mandi hanya karena sedang menstruasi.\n\n'
            'Jika tubuh terasa lelah atau kurang nyaman, kamu bisa memilih waktu mandi yang sesuai dan beristirahat setelahnya.',
      ),
      BagianArtikel(
        judul: 'Mitos: Menstruasi Membuat Tubuh Kotor',
        isi:
            'Faktanya, menstruasi adalah proses biologis yang alami. Menstruasi bukan sesuatu yang memalukan dan tidak membuat seseorang menjadi kotor.\n\n'
            'Darah menstruasi merupakan bagian dari proses tubuh. Menjaga kebersihan dengan mengganti produk menstruasi secara teratur dan mencuci tangan dapat membantu tubuh tetap nyaman.\n\n'
            'Kita perlu saling menghormati dan tidak mengejek orang lain karena mengalami menstruasi.',
      ),
      BagianArtikel(
        judul: 'Mitos: Semua Orang Mengalami Menstruasi dengan Cara Sama',
        isi:
            'Faktanya, pengalaman menstruasi setiap orang bisa berbeda. Ada yang mengalami kram ringan, ada yang merasa lelah, dan ada juga yang hanya mengalami sedikit keluhan.\n\n'
            'Lama menstruasi, jumlah darah, dan perubahan suasana hati juga dapat berbeda. Karena itu, pengalaman seseorang tidak bisa dijadikan patokan untuk semua orang.\n\n'
            'Mengenali pola tubuh sendiri lebih bermanfaat daripada membandingkan diri dengan teman.',
      ),
      BagianArtikel(
        judul: 'Mitos: Menstruasi Harus Disembunyikan',
        isi:
            'Faktanya, menstruasi adalah hal alami dan bukan sesuatu yang perlu membuat seseorang merasa malu. Membicarakan menstruasi dengan sopan dapat membantu kita memperoleh informasi yang benar.\n\n'
            'Jika membutuhkan pembalut, merasa kurang nyaman, atau memiliki pertanyaan, kamu boleh meminta bantuan kepada orang dewasa tepercaya.\n\n'
            'Saling mendukung dan menjaga privasi orang lain merupakan sikap yang baik.',
      ),
      BagianArtikel(
        judul: 'Pentingnya Informasi yang Benar',
        isi:
            'Informasi tentang menstruasi dapat diperoleh dari banyak tempat, tetapi tidak semuanya benar. Jangan langsung percaya pada kabar yang belum jelas sumbernya.\n\n'
            'Carilah informasi dari sumber kesehatan tepercaya, seperti tenaga kesehatan atau materi edukasi yang dapat dipertanggungjawabkan. Jika ada hal yang belum dipahami, tanyakan kepada orang dewasa tepercaya.\n\n'
            'Memahami fakta tentang menstruasi membantu kita merawat diri, mengurangi rasa khawatir, dan menghormati pengalaman orang lain.',
      ),
    ],
  ),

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
