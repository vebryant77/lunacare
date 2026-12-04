import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'services/period_repository.dart' show dateKey;

// ======================================================
// MODEL DATA MOOD
// ======================================================

class MoodRecord {
  final DateTime date;
  final String mood;
  final String note;

  const MoodRecord({
    required this.date,
    required this.mood,
    required this.note,
  });
}

// ======================================================
// PENYIMPANAN MOOD FIRESTORE (TANPA CACHE GLOBAL)
// users/{uid}/moods/{YYYY-MM-DD}
// ======================================================

class MoodJournal {
  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  String requireSession(String? uid) {
    if (uid == null || currentUserId != uid) {
      throw StateError('Silakan masuk kembali ke akun LunaCare.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _collection(String uid) {
    return FirebaseFirestore.instance.collection('users').doc(uid)
        .collection('moods');
  }

  MoodRecord _decode(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final date = DateTime.parse(data['date'] as String);
    return MoodRecord(
      date: DateUtils.dateOnly(date),
      mood: data['mood'] as String,
      note: data['note'] as String? ?? '',
    );
  }

  Future<List<MoodRecord>> getRecords(String? uid) async {
    final owner = requireSession(uid);
    final snapshot = await _collection(owner)
        .orderBy('date', descending: true)
        .get(const GetOptions(source: Source.server));
    requireSession(owner);
    return snapshot.docs.map(_decode).toList();
  }

  Future<MoodRecord?> findByDate(DateTime date, {required String? uid}) async {
    final owner = requireSession(uid);
    final doc = await _collection(owner).doc(dateKey(date))
        .get(const GetOptions(source: Source.server));
    requireSession(owner);
    return doc.exists ? _decode(doc) : null;
  }

  // Satu dokumen per tanggal; simpan ulang memperbarui catatan.
  Future<void> save(MoodRecord record, {required String? uid}) async {
    final owner = requireSession(uid);
    final day = dateKey(record.date);
    if (!moodOptions.any((option) => option.name == record.mood)) {
      throw StateError('Pilihan mood tidak valid.');
    }
    final ref = _collection(owner).doc(day);
    await FirebaseFirestore.instance.runTransaction<void>((transaction) async {
      requireSession(owner);
      final old = await transaction.get(ref);
      requireSession(owner);
      transaction.set(ref, {
        'date': day,
        'mood': record.mood,
        'note': record.note.trim(),
        'createdAt': old.data()?['createdAt'] ?? FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    requireSession(owner);
  }

  Future<void> delete(DateTime date, {required String? uid}) async {
    final owner = requireSession(uid);
    await FirebaseFirestore.instance.runTransaction<void>((transaction) async {
      requireSession(owner);
      transaction.delete(_collection(owner).doc(dateKey(date)));
    });
    requireSession(owner);
  }
}

// Service bersama, tanpa menyimpan catatan akun dalam memori global.
final MoodJournal moodJournal = MoodJournal();

// ======================================================
// PILIHAN MOOD
// ======================================================

class MoodOption {
  final String name;
  final String emoji;

  const MoodOption(this.name, this.emoji);
}

const List<MoodOption> moodOptions = [
  MoodOption('Senang', '😊'),
  MoodOption('Tenang', '😌'),
  MoodOption('Biasa', '😐'),
  MoodOption('Sedih', '😢'),
  MoodOption('Lelah', '😴'),
  MoodOption('Cemas', '😟'),
  MoodOption('Mudah Marah', '😠'),
];

// ======================================================
// MODEL REKOMENDASI
// ======================================================

class MoodRecommendation {
  final String message;
  final List<String> foods;
  final List<String> activities;

  const MoodRecommendation({
    required this.message,
    required this.foods,
    required this.activities,
  });
}

// ======================================================
// DATA REKOMENDASI BERDASARKAN MOOD
// ======================================================

const Map<String, MoodRecommendation> moodRecommendations = {
  'Senang': MoodRecommendation(
    message:
        'Senang mendengar suasana hatimu sedang baik! '
        'Pertahankan kebiasaan yang membuatmu nyaman.',
    foods: [
      'Makanan seimbang dengan sayur dan protein.',
      'Buah segar seperti pisang, apel, atau jeruk.',
      'Minum air yang cukup sepanjang hari.',
    ],
    activities: [
      'Luangkan waktu untuk hobi yang kamu sukai.',
      'Jalan santai atau olahraga ringan.',
      'Tuliskan hal menyenangkan yang terjadi hari ini.',
    ],
  ),

  'Tenang': MoodRecommendation(
    message:
        'Suasana hati yang tenang bisa menjadi '
        'kesempatan untuk merawat diri.',
    foods: [
      'Oatmeal atau roti gandum dengan buah.',
      'Makanan utama yang mengandung protein dan sayur.',
      'Air putih sesuai kebutuhan tubuh.',
    ],
    activities: [
      'Membaca buku atau mendengarkan musik.',
      'Melakukan peregangan ringan.',
      'Mempertahankan rutinitas tidur yang teratur.',
    ],
  ),

  'Biasa': MoodRecommendation(
    message:
        'Tidak masalah jika hari ini terasa biasa saja. '
        'Tetap perhatikan kebutuhan tubuhmu, ya.',
    foods: [
      'Nasi, sayur, dan lauk berprotein.',
      'Buah atau kacang sebagai camilan.',
      'Minum air putih yang cukup.',
    ],
    activities: [
      'Berjalan santai selama 10–15 menit.',
      'Melakukan aktivitas sesuai kemampuan.',
      'Memberikan waktu untuk beristirahat.',
    ],
  ),

  'Sedih': MoodRecommendation(
    message:
        'Kalau hari ini terasa berat, berikan waktu '
        'untuk dirimu sendiri. Kamu boleh beristirahat '
        'dan mencari dukungan.',
    foods: [
      'Usahakan tetap makan secara teratur.',
      'Pilih makanan seimbang seperti nasi, telur, '
          'sayur, dan buah.',
      'Penuhi kebutuhan cairan tubuh.',
    ],
    activities: [
      'Ceritakan perasaanmu kepada orang tepercaya.',
      'Coba jalan santai jika kamu merasa nyaman.',
      'Dengarkan musik atau lakukan hobi yang menenangkan.',
    ],
  ),

  'Lelah': MoodRecommendation(
    message:
        'Tubuhmu mungkin membutuhkan istirahat. '
        'Tidak perlu memaksakan diri menyelesaikan '
        'semuanya sekaligus.',
    foods: [
      'Makanan utama seperti nasi, ikan atau telur, '
          'dan sayuran.',
      'Buah sebagai camilan praktis.',
      'Air putih untuk memenuhi kebutuhan cairan.',
    ],
    activities: [
      'Beristirahat dari aktivitas berat.',
      'Melakukan peregangan ringan bila nyaman.',
      'Mengusahakan tidur yang cukup dan teratur.',
    ],
  ),

  'Cemas': MoodRecommendation(
    message:
        'Ketika merasa cemas, coba fokus pada '
        'satu hal kecil yang bisa dilakukan sekarang.',
    foods: [
      'Usahakan makan teratur, misalnya oatmeal '
          'dengan buah.',
      'Camilan seperti yogurt atau kacang jika cocok.',
      'Perhatikan apakah kafein memperburuk kecemasan.',
    ],
    activities: [
      'Melakukan latihan pernapasan perlahan.',
      'Menuliskan hal yang membuatmu khawatir.',
      'Berjalan santai atau berbicara dengan '
          'orang yang dipercaya.',
    ],
  ),

  'Mudah Marah': MoodRecommendation(
    message:
        'Kalau emosi terasa lebih sensitif, '
        'ambil jeda sebelum melanjutkan aktivitas.',
    foods: [
      'Makan secara teratur.',
      'Buah, roti gandum, atau kacang sebagai camilan.',
      'Minum air yang cukup.',
    ],
    activities: [
      'Mengambil jeda dari situasi yang membuat kesal.',
      'Melakukan pernapasan perlahan.',
      'Berjalan santai atau mendengarkan musik.',
    ],
  ),
};

// ======================================================
// FORMAT TANGGAL
// ======================================================

String formatMoodDate(DateTime date) {
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  return '${date.day} '
      '${months[date.month - 1]} '
      '${date.year}';
}

// ======================================================
// MOOD PAGE
// ======================================================

class MoodPage extends StatefulWidget {
  const MoodPage({super.key});

  @override
  State<MoodPage> createState() => _MoodPageState();
}

class _MoodPageState extends State<MoodPage> {
  // Warna selalu mengikuti tema aktif dari MaterialApp.
  ColorScheme get _scheme => Theme.of(context).colorScheme;
  Color get _background => Theme.of(context).scaffoldBackgroundColor;

  String? selectedMood;

  final TextEditingController noteController =
      TextEditingController();

  bool hasSaved = false;
  bool loading = true;
  bool saving = false;
  bool loadFailed = false;
  late final String? _uid;
  late DateTime _formDate;


  // ====================================================
  // TANGGAL OTOMATIS DARI HP
  // ====================================================

  DateTime get today {
    return DateUtils.dateOnly(DateTime.now());
  }

  @override
  void initState() {
    super.initState();
    _uid = moodJournal.currentUserId;
    _formDate = today;
    loadSavedMood();
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  // ====================================================
  // MEMUAT MOOD HARI INI
  // ====================================================

  Future<void> loadSavedMood() async {
    if (saving || !mounted) return;
    setState(() {
      loading = true;
      loadFailed = false;
      hasSaved = false;
    });
    try {
      final day = today;
      final existing = await moodJournal.findByDate(day, uid: _uid);
      if (!mounted) return;
      setState(() {
        _formDate = day;
        selectedMood = moodRecommendations.containsKey(existing?.mood)
            ? existing?.mood : null;
        noteController.text = existing?.note ?? '';
        hasSaved = existing != null && selectedMood != null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        selectedMood = null;
        noteController.clear();
        loadFailed = true;
      });
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> saveMood() async {
    if (saving || loading || loadFailed) return;
    if (selectedMood == null) {
      _message('Pilih suasana hati terlebih dahulu.');
      return;
    }
    // Jangan memindahkan catatan kemarin ke hari baru tanpa konfirmasi.
    if (!DateUtils.isSameDay(_formDate, today)) {
      _message('Tanggal sudah berganti. Silakan muat kembali catatan hari ini.');
      await loadSavedMood();
      return;
    }
    FocusScope.of(context).unfocus();
    final record = MoodRecord(date: _formDate, mood: selectedMood!,
        note: noteController.text.trim());
    setState(() { saving = true; hasSaved = false; });
    try {
      await moodJournal.save(record, uid: _uid);
      if (!mounted) return;
      setState(() => hasSaved = true);
      _message('Mood berhasil dicatat pada ${formatMoodDate(record.date)}.');
    } catch (_) {
      _message('Gagal menyimpan mood. Periksa koneksi dan sesi login, lalu coba lagi.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> resetForm() async {
    await loadSavedMood();
    if (mounted && !loadFailed) {
      _message('Form dikembalikan ke catatan terakhir.');
    }
  }

  // ====================================================
  // CARD UMUM
  // ====================================================

  Widget sectionCard({
    required String title,
    required Widget child,
    String? subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: _scheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          if (subtitle != null) ...[
            const SizedBox(height: 5),

            Text(
              subtitle,
              style: TextStyle(
                color: _scheme.onSurfaceVariant,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],

          const SizedBox(height: 15),

          child,
        ],
      ),
    );
  }

  // ====================================================
  // ITEM REKOMENDASI
  // ====================================================

  Widget adviceItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline,
            color: _scheme.primary,
            size: 18,
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: _scheme.onSurface,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // SARAN OTOMATIS BERDASARKAN MOOD
  // ====================================================

  Widget recommendationSection() {
    if (selectedMood == null) {
      return const SizedBox.shrink();
    }

    final recommendation = moodRecommendations[selectedMood];
    if (recommendation == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saran untuk Hari Ini',
          style: TextStyle(
            color: _scheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 7),

        Text(
          'Saran sederhana berdasarkan '
          'suasana hati yang kamu pilih.',
          style: TextStyle(
            color: _scheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 15),

        // ==========================================
        // PESAN MOOD
        // ==========================================

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.favorite_border,
                color: _scheme.primary,
                size: 23,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mood: $selectedMood',
                      style: TextStyle(
                        color: _scheme.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      recommendation.message,
                      style: TextStyle(
                        color: _scheme.onSurface,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 13),

        // ==========================================
        // SARAN MAKANAN
        // ==========================================

        sectionCard(
          title: 'Saran Makanan',
          subtitle:
              'Pilihan makanan untuk mendukung '
              'pola makan seimbang.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: recommendation.foods
                .map(adviceItem)
                .toList(),
          ),
        ),

        const SizedBox(height: 13),

        // ==========================================
        // SARAN AKTIVITAS
        // ==========================================

        sectionCard(
          title: 'Saran Aktivitas',
          subtitle:
              'Pilih kegiatan yang terasa nyaman '
              'untuk dilakukan.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: recommendation.activities
                .map(adviceItem)
                .toList(),
          ),
        ),

        const SizedBox(height: 15),

        Text(
          'Saran ini bersifat edukasi umum, bukan '
          'diagnosis atau pengobatan. Jika perubahan '
          'mood sangat berat, berlangsung lama, '
          'atau mengganggu aktivitas, konsultasikan '
          'dengan tenaga kesehatan.',
          style: TextStyle(
            color: _scheme.onSurfaceVariant,
            fontSize: 11,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ====================================================
  // BUILD HALAMAN
  // ====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,

      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Catat Mood',
          style: TextStyle(
            color: _scheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : loadFailed || _uid == null || moodJournal.currentUserId != _uid
              ? Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_uid == null || moodJournal.currentUserId != _uid
                        ? 'Masuk ke akun untuk mencatat mood.'
                        : 'Gagal memuat mood. Periksa koneksi internet.',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    if (_uid != null && moodJournal.currentUserId == _uid)
                      FilledButton(onPressed: loadSavedMood,
                          child: const Text('Coba lagi')),
                  ]),
                ))
              : SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          20,
          14,
          20,
          35,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==========================================
            // HEADER
            // ==========================================

            Text(
              'Bagaimana perasaanmu hari ini?',
              style: TextStyle(
                color: _scheme.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Pilih mood untuk mendapatkan '
              'saran makanan dan aktivitas '
              'yang sesuai.',
              style: TextStyle(
                color: _scheme.onSurfaceVariant,
                fontSize: 12,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 23),

            // ==========================================
            // PILIH MOOD
            // ==========================================

            sectionCard(
              title: 'Pilih Mood',
              subtitle:
                  'Pilih satu suasana hati '
                  'yang paling sesuai.',
              child: GridView.builder(
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(),
                itemCount: moodOptions.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.2,
                ),
                itemBuilder: (context, index) {
                  final mood = moodOptions[index];

                  final selected =
                      selectedMood == mood.name;

                  return InkWell(
                    onTap: saving ? null : () {
                      setState(() {
                        selectedMood = mood.name;
                        hasSaved = false;
                      });
                    },
                    borderRadius:
                        BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected
                            ? _scheme.secondaryContainer
                            : _scheme.surface,
                        borderRadius:
                            BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? _scheme.primary
                              : _scheme.outlineVariant,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Text(
                            mood.emoji,
                            style: const TextStyle(
                              fontSize: 27,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            mood.name,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: selected
                                  ? _scheme.primary
                                  : _scheme.onSurface,
                              fontSize: 11,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 15),

            // ==========================================
            // CATATAN TAMBAHAN
            // ==========================================

            sectionCard(
              title: 'Catatan Tambahan',
              subtitle:
                  'Opsional, ceritakan apa '
                  'yang kamu rasakan hari ini.',
              child: TextField(
                controller: noteController,
                enabled: !saving,
                style: TextStyle(color: _scheme.onSurface),
                maxLines: 3,
                onChanged: (_) {
                  if (hasSaved) {
                    setState(() {
                      hasSaved = false;
                    });
                  }
                },
                decoration: InputDecoration(
                  hintText:
                      'Contoh: Hari ini merasa lelah '
                      'setelah banyak aktivitas...',
                  hintStyle: TextStyle(
                    color: _scheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                  filled: true,
                  fillColor: _background,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(10),
                    borderSide:
                        BorderSide(color: _scheme.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(10),
                    borderSide:
                        BorderSide(color: _scheme.outlineVariant),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ==========================================
            // TOMBOL SIMPAN
            // ==========================================

            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: saving ? null : saveMood,
                icon: const Icon(
                  Icons.save_outlined,
                ),
                label: Text(
                  saving ? 'Menyimpan...' : 'Simpan Mood',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: _scheme.primary,
                  foregroundColor: _scheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(11),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 6),

            Center(
              child: TextButton(
                onPressed: saving ? null : resetForm,
                child: Text(
                  'Batalkan Perubahan',
                  style: TextStyle(
                    color: _scheme.primary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

            // ==========================================
            // KONFIRMASI SIMPAN
            // ==========================================

            if (hasSaved) ...[
              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: _scheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _scheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: _scheme.primary,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'Mood $selectedMood berhasil '
                        'dicatat pada '
                        '${formatMoodDate(_formDate)}.',
                        style: TextStyle(
                          color: _scheme.onSurface,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ==========================================
            // SARAN SESUAI MOOD
            // ==========================================

            if (selectedMood != null) ...[
              const SizedBox(height: 27),
              recommendationSection(),
            ],
          ],
        ),
      ),
    );
  }
}
