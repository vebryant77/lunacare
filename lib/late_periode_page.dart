import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LatePeriodPage extends StatefulWidget {
  // Keep the previous constructor compatible with main.dart.
  // History is not automatically used for this personal assessment.
  final DateTime? initialPeriodStart;
  final int? initialCycleLength;

  const LatePeriodPage({
    super.key,
    this.initialPeriodStart,
    this.initialCycleLength,
  });

  @override
  State<LatePeriodPage> createState() => _LatePeriodPageState();
}

class _LatePeriodPageState extends State<LatePeriodPage> {
  static const pink = Color(0xFFC85F87);
  static const pinkLight = Color(0xFFFFEAF1);
  static const background = Color(0xFFFFF9FB);
  static const textDark = Color(0xFF493A42);
  static const symptoms = <String>[
    'Mual atau muntah', 'Payudara terasa nyeri atau sensitif',
    'Mudah lelah', 'Lebih sering buang air kecil',
    'Lebih sensitif terhadap aroma', 'Perubahan selera makan',
    'Kram ringan pada perut', 'Bercak darah ringan',
  ];
  static const factors = <String>[
    'Stres atau kecemasan', 'Perubahan berat badan',
    'Aktivitas fisik berlebihan', 'Sedang menyusui',
    'Penggunaan atau perubahan kontrasepsi hormonal',
    'Perubahan pola tidur', 'Kondisi kesehatan atau pengobatan lain',
  ];
  static const emergency = <String>[
    'Nyeri perut atau panggul hebat atau mendadak',
    'Pingsan atau pusing berat', 'Perdarahan vagina yang banyak',
  ];
  static const urgent = <String>[
    'Nyeri perut bagian bawah pada satu sisi',
    'Nyeri di ujung bahu', 'Perdarahan vagina yang tidak biasa',
  ];
  final _formKey = GlobalKey<FormState>();
  final _cycle = TextEditingController();
  final _notes = TextEditingController();
  final _scroll = ScrollController();
  final _resultKey = GlobalKey();
  DateTime? _lastPeriod;
  bool _unknownDate = false;
  bool _unknownCycle = false;
  String? _regularity;
  String? _exposure;
  String? _contraception;
  String? _test;
  final Set<String> _symptoms = {};
  final Set<String> _factors = {};
  final Set<String> _redFlags = {};
  bool _symptomsAnswered = false;
  bool _factorsAnswered = false;
  bool _flagsAnswered = false;
  bool _noSymptoms = false;
  bool _noFactors = false;
  bool _noFlags = false;
  bool _showResult = false;
  DateTime? _expected;
  int? _difference;
  String? _error;

  @override
  void dispose() {
    _cycle.dispose();
    _notes.dispose();
    _scroll.dispose();
    super.dispose();
  }

  DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  String _format(DateTime d) {
    const months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  void _change(VoidCallback action) {
    setState(() {
      action();
      _showResult = false;
      _expected = null;
      _difference = null;
      _error = null;
    });
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _lastPeriod ?? today,
      firstDate: DateTime(today.year - 10),
      lastDate: today,
      helpText: 'Pilih hari pertama menstruasi terakhir',
      cancelText: 'Batal', confirmText: 'Pilih',
      fieldLabelText: 'Tanggal menstruasi terakhir',
      errorFormatText: 'Format tanggal tidak valid.',
      errorInvalidText: 'Tanggal berada di luar rentang.',
    );
    if (selected == null || !mounted) return;
    _change(() { _lastPeriod = selected; _unknownDate = false; });
  }

  bool get _hasEmergency => _redFlags.any(emergency.contains);
  bool get _hasUrgent => _redFlags.any(urgent.contains);
  bool get _pregnancyPossible => _exposure != 'no' || _test == 'positive' || _contraception == 'uncertain';

  void _calculate() {
    FocusScope.of(context).unfocus();
    // Urgent advice is displayed immediately, even with incomplete answers.
    if (_hasEmergency || _hasUrgent) {
      setState(() { _showResult = true; _expected = null; _difference = null; });
      _scrollToResult();
      return;
    }
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || (!_unknownDate && _lastPeriod == null) ||
        _regularity == null || _exposure == null || _contraception == null ||
        _test == null || !_symptomsAnswered || !_factorsAnswered || !_flagsAnswered) {
      setState(() {
        _error = 'Lengkapi pertanyaan terlebih dahulu. Kamu dapat memilih '
            'Tidak tahu atau Tidak ingin menjawab jika tersedia.';
      });
      return;
    }
    final date = _lastPeriod;
    final length = int.tryParse(_cycle.text.trim());
    final expected = !_unknownDate && !_unknownCycle && date != null && length != null
        ? _day(date).add(Duration(days: length)) : null;
    setState(() {
      _expected = expected;
      _difference = expected == null ? null : _day(DateTime.now()).difference(expected).inDays;
      _showResult = true;
      _error = null;
    });
    _scrollToResult();
  }

  void _scrollToResult() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final context = _resultKey.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(context, duration: const Duration(milliseconds: 350), alignment: 0.05);
      }
    });
  }

  void _reset() {
    _formKey.currentState?.reset();
    _cycle.clear();
    _notes.clear();
    _change(() {
      _lastPeriod = null;
      _unknownDate = false; _unknownCycle = false;
      _regularity = null; _exposure = null; _contraception = null; _test = null;
      _symptoms.clear(); _factors.clear(); _redFlags.clear();
      _symptomsAnswered = false; _factorsAnswered = false; _flagsAnswered = false;
      _noSymptoms = false; _noFactors = false; _noFlags = false;
    });
    if (_scroll.hasClients) _scroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  Widget _panel(String title, List<Widget> children) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFEDE3E7))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: textDark)),
      const SizedBox(height: 12), ...children,
    ]),
  );

  Widget _choices(Map<String, String> options, String? selected, ValueChanged<String> onChanged) =>
    Wrap(spacing: 8, runSpacing: 8, children: [
      for (final entry in options.entries)
        ChoiceChip(label: Text(entry.value), selected: selected == entry.key,
          selectedColor: pinkLight, onSelected: (_) => _change(() => onChanged(entry.key))),
    ]);

  Widget _checks(List<String> options, Set<String> selected, bool none,
      VoidCallback onNone, ValueChanged<String> onToggle) => Column(children: [
    for (final item in options)
      CheckboxListTile(contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading,
        activeColor: pink, title: Text(item), value: selected.contains(item),
        onChanged: (_) => _change(() => onToggle(item))),
    CheckboxListTile(contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading,
      activeColor: pink, title: const Text('Tidak ada dari pilihan di atas'), value: none,
      onChanged: (_) => _change(onNone)),
  ]);

  Widget _notice(String title, String message, {bool danger = false}) => Container(
    width: double.infinity, padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: danger ? const Color(0xFFFFE9E7) : pinkLight,
      borderRadius: BorderRadius.circular(12)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(danger ? Icons.warning_amber_rounded : Icons.info_outline,
        color: danger ? Colors.red.shade800 : pink), const SizedBox(width: 8),
        Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)))]),
      const SizedBox(height: 8), Text(message),
    ]),
  );

  Widget _safetyAdvice() {
    if (_hasEmergency) {
      return _notice('Segera ke IGD', 'Gejala yang kamu pilih memerlukan pemeriksaan darurat. '
          'Jangan menunggu hasil survei atau test pack. Minta bantuan untuk menuju IGD terdekat.', danger: true);
    }
    return _notice('Periksa hari ini', 'Hubungi dokter atau fasilitas kesehatan hari ini. '
        'Bila ada kemungkinan hamil, gejala ini perlu diperiksa untuk menyingkirkan komplikasi, '
        'termasuk kehamilan ektopik, meskipun test pack belum positif. '
        'Jika nyeri hebat, pingsan atau perdarahan banyak, segera ke IGD.', danger: true);
  }

  String get _calendarResult {
    final d = _difference;
    if (d == null) return 'Tanggal perkiraan belum dapat dihitung';
    if (d > 0) return 'Lewat perkiraan $d hari';
    if (d == 0) return 'Hari perkiraan menstruasi';
    return '${-d} hari menuju perkiraan menstruasi';
  }

  String get _recommendation {
    if (_test == 'positive') {
      return 'Hasil test pack positif biasanya menunjukkan kehamilan. '
          'Buat janji dengan dokter atau bidan untuk pemeriksaan dan tindak lanjut.';
    }
    if (_test == 'negative') {
      return 'Hasil negatif belum selalu menyingkirkan kehamilan, terutama jika tes dilakukan terlalu dini. '
          'Jika ada kemungkinan hamil dan menstruasi belum datang, ulangi test pack beberapa hari kemudian. '
          'Jika tes kedua negatif dan menstruasi masih belum datang, konsultasikan dengan dokter.';
    }
    if (_test == 'unclear') {
      return 'Ulangi test pack dengan alat baru sesuai petunjuk kemasan. '
          'Jika hasil masih tidak jelas, konsultasikan dengan dokter atau bidan.';
    }
    if (_pregnancyPossible) {
      return 'Jika ada kemungkinan hamil, lakukan test pack mulai hari pertama menstruasi terlambat. '
          'Jika jadwal menstruasi tidak diketahui atau tidak teratur, lakukan tes setidaknya 21 hari '
          'setelah hubungan seksual tanpa perlindungan terakhir. Ikuti petunjuk alat.';
    }
    return 'Pantau siklus menstruasimu dan konsultasikan jika perubahan berulang, '
        'ada keluhan yang mengganggu, atau menstruasi tidak datang tiga kali berturut-turut. '
        'Jika ternyata ada kemungkinan hamil, lakukan test pack.';
  }

  String get _pregnancyStatus {
    if (_test == 'positive') return 'Test pack positif';
    if (_test == 'negative') return 'Test pack negatif';
    if (_test == 'unclear') return 'Hasil tes belum jelas';
    if (_pregnancyPossible) return 'Perlu konfirmasi';
    return 'Belum terkonfirmasi';
  }

  // Descriptive percentage only: not a clinical pregnancy probability.
  int get _symptomPercent => (_symptoms.length * 100 / symptoms.length).round();

  Widget _pregnancyHighlight() {
    final percent = _symptomPercent;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFA94B70), pink],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(children: [
          const Text('RINGKASAN GEJALA',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 13,
              fontWeight: FontWeight.w600, letterSpacing: 1)),
          const SizedBox(height: 18),
          Semantics(
            label: '$percent persen gejala dalam daftar dilaporkan, bukan peluang hamil',
            excludeSemantics: true,
            child: SizedBox(
              width: 148,
              height: 148,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(child: CircularProgressIndicator(
                  value: percent / 100,
                  strokeWidth: 7,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                )),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    FittedBox(fit: BoxFit.scaleDown,
                      child: Text('$percent%', style: const TextStyle(
                        color: Colors.white, fontSize: 44,
                        fontWeight: FontWeight.bold, height: 1.1))),
                    const SizedBox(height: 4),
                    const Text('Gejala dialami', textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 12)),
                  ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Text('${_symptoms.length} dari ${symptoms.length} gejala dalam daftar',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 17,
              fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Pastikan lagi dengan cek ke dokter atau melalui Testpack',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.5)),
        ]),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: pinkLight,
          borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Kemungkinan Kehamilan', style: TextStyle(
            fontSize: 15, fontWeight: FontWeight.w600, color: textDark)),
          const SizedBox(height: 8),
          Text(_pregnancyStatus, style: const TextStyle(
            color: pink, fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Gejala saja tidak dapat menentukan peluang hamil. '
            'Konfirmasi dengan test pack fisik atau pemeriksaan dokter.',
            style: TextStyle(color: textDark, height: 1.5)),
        ]),
      ),
    ]);
  }

  Widget _cycleHighlight() {
    final difference = _difference;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: pinkLight,
        borderRadius: BorderRadius.circular(16)),
      child: Column(children: [
        const Icon(Icons.calendar_month_outlined, color: pink, size: 30),
        const SizedBox(height: 8),
        if (difference != null) ...[
          Text('${difference.abs()}', style: const TextStyle(
            fontSize: 42, height: 1.1, fontWeight: FontWeight.bold, color: pink)),
          Text(difference > 0 ? 'hari lewat perkiraan menstruasi' :
            difference == 0 ? 'hari — jadwal perkiraan hari ini' :
            'hari menuju perkiraan menstruasi', textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600, color: textDark)),
        ] else Text(_calendarResult, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: textDark)),
        if (_expected != null) ...[
          const SizedBox(height: 8),
          Text('Perkiraan: ${_format(_expected!)}', textAlign: TextAlign.center),
        ],
        if (_regularity != 'regular') ...[
          const SizedBox(height: 6),
          const Text('Siklus yang tidak teratur atau belum diketahui dapat membuat perkiraan kurang tepat.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
        ],
      ]),
    );
  }

  Widget _adviceTile(IconData icon, String title, String message) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(color: pinkLight,
          borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: pink, size: 23)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 15,
          fontWeight: FontWeight.bold, color: textDark)),
        const SizedBox(height: 5),
        Text(message, style: const TextStyle(height: 1.45)),
      ])),
    ]),
  );

  Widget _result() => Container(key: _resultKey,
    child: _panel('Hasil Pemeriksaan Awal', [
      if (_hasEmergency || _hasUrgent) ...[
        _safetyAdvice(),
        const SizedBox(height: 12),
        const Text('Keselamatanmu lebih penting daripada melengkapi kuesioner.'),
      ] else ...[
        _pregnancyHighlight(),
        const SizedBox(height: 14),
        _cycleHighlight(),
        const SizedBox(height: 20),
        const Text('Rekomendasi Untukmu', style: TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold, color: textDark)),
        const SizedBox(height: 8),
        _adviceTile(Icons.fact_check_outlined,
          _test == 'positive' ? 'Tindak lanjut hasil tes' : 'Langkah pemeriksaan',
          _recommendation),
        const Divider(height: 20),
        _adviceTile(Icons.medical_services_outlined, 'Konsultasi dengan dokter atau bidan',
          'Periksakan kondisi jika hasil tes meragukan, menstruasi tetap belum datang '
          'setelah tes ulang, atau keluhan mengganggu. Jika hasil positif, atur pemeriksaan lanjutan.'),
        const Divider(height: 28),
        const Text('Gejala yang Kamu Alami', style: TextStyle(
          fontSize: 17, fontWeight: FontWeight.bold, color: textDark)),
        const SizedBox(height: 10),
        if (_symptoms.isEmpty)
          const Text('Tidak ada gejala dari daftar yang dilaporkan.')
        else Wrap(spacing: 7, runSpacing: 7, children: [
          for (final symptom in _symptoms)
            Chip(label: Text(symptom), backgroundColor: pinkLight,
              side: BorderSide.none),
        ]),
        const SizedBox(height: 8),
        const Text('Gejala ini juga dapat muncul pada PMS atau kondisi lain.',
          style: TextStyle(fontSize: 12)),
        if (_factors.isNotEmpty) ...[
          const Divider(height: 28),
          const Text('Kondisi Lain yang Dilaporkan', style: TextStyle(
            fontSize: 17, fontWeight: FontWeight.bold, color: textDark)),
          const SizedBox(height: 8), Text(_factors.join(' • ')),
          const SizedBox(height: 6),
          const Text('Kondisi ini dapat dipertimbangkan saat pemeriksaan, '
            'tetapi tidak memastikan penyebab keterlambatan.'),
        ],
        if (_notes.text.trim().isNotEmpty) ...[
          const Divider(height: 28),
          const Text('Catatan Keluhan', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6), Text(_notes.text.trim()),
        ],
        const SizedBox(height: 16),
        _notice('Kapan perlu mencari bantuan?',
          'Jika menstruasi tidak datang tiga kali berturut-turut, konsultasikan '
          'dengan dokter. Nyeri hebat, pingsan atau perdarahan banyak memerlukan pertolongan darurat.'),
      ],
      const SizedBox(height: 12),
      const Text('Hasil ini merupakan pemeriksaan awal, bukan diagnosis. '
        'Konfirmasi kehamilan memerlukan test pack fisik atau pemeriksaan tenaga kesehatan.',
        style: TextStyle(fontSize: 12, color: Colors.grey)),
      const SizedBox(height: 8),
      const Text('Sumber edukasi: NHS — Doing a pregnancy test; Missed or late periods; '
        'Signs and symptoms of pregnancy; Ectopic pregnancy.',
        style: TextStyle(fontSize: 11, color: Colors.grey)),
    ]));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: background,
    appBar: AppBar(title: const Text('Tes Keterlambatan'), backgroundColor: Colors.white,
      foregroundColor: pink, elevation: 0),
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: SingleChildScrollView(controller: _scroll, padding: const EdgeInsets.all(20),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(padding: const EdgeInsets.all(24), margin: const EdgeInsets.only(bottom: 18),
            decoration: BoxDecoration(color: pinkLight, borderRadius: BorderRadius.circular(22)),
            child: const Column(children: [
              Icon(Icons.favorite_border_rounded, size: 48, color: pink), SizedBox(height: 12),
              Text('Kenali Kondisi Tubuhmu', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 23, color: textDark, fontWeight: FontWeight.bold)),
              SizedBox(height: 8), Text('Jawab beberapa pertanyaan tentang siklus, gejala, dan kondisi yang kamu alami. '
                'LunaCare akan membantu merangkum keluhan dan menentukan langkah pemeriksaan selanjutnya.', textAlign: TextAlign.center),
            ])),
          _panel('1. Kapan hari pertama menstruasi terakhirmu?', [
            OutlinedButton.icon(onPressed: _unknownDate ? null : _pickDate,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(_lastPeriod == null ? 'Pilih tanggal' : _format(_lastPeriod!))),
            CheckboxListTile(contentPadding: EdgeInsets.zero, title: const Text('Tidak tahu atau tidak ingat'),
              value: _unknownDate, activeColor: pink, onChanged: (v) => _change(() {
                _unknownDate = v ?? false; if (_unknownDate) _lastPeriod = null;
              })),
          ]),
          _panel('2. Berapa rata-rata panjang siklus menstruasimu?', [
            const Text('Hitung dari hari pertama menstruasi sampai hari pertama menstruasi berikutnya.'),
            const SizedBox(height: 8),
            TextFormField(controller: _cycle, enabled: !_unknownCycle, keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Contoh: 28', suffixText: 'hari'),
              onChanged: (_) => _change(() {}), validator: (v) {
                if (_unknownCycle) return null;
                final n = int.tryParse(v ?? '');
                return n == null || n < 1 || n > 365 ? 'Masukkan 1–365 hari atau pilih Tidak tahu.' : null;
              }),
            CheckboxListTile(contentPadding: EdgeInsets.zero, title: const Text('Tidak tahu'), activeColor: pink,
              value: _unknownCycle, onChanged: (v) => _change(() { _unknownCycle = v ?? false; if (_unknownCycle) _cycle.clear(); })),
          ]),
          _panel('3. Apakah siklusmu biasanya teratur?', [
            _choices(const {'regular': 'Teratur', 'irregular': 'Tidak teratur', 'unknown': 'Tidak tahu'}, _regularity, (v) => _regularity = v),
          ]),
          _panel('4. Apakah ada aktivitas seksual yang memungkinkan kehamilan sejak menstruasi terakhir?', [
            const Text('Kamu tidak perlu memberikan rincian pribadi.'), const SizedBox(height: 8),
            _choices(const {'yes': 'Ya', 'no': 'Tidak', 'unsure': 'Tidak yakin', 'skip': 'Tidak ingin menjawab'}, _exposure, (v) => _exposure = v),
          ]),
          _panel('5. Apakah kamu menggunakan kontrasepsi?', [
            _choices(const {'consistent': 'Ya, digunakan sesuai petunjuk', 'uncertain': 'Ya, tetapi mungkin ada kegagalan', 'no': 'Tidak', 'na': 'Tidak berlaku', 'skip': 'Tidak ingin menjawab'}, _contraception, (v) => _contraception = v),
          ]),
          _panel('6. Gejala apa saja yang kamu alami akhir-akhir ini?', [
            const Text('Pilih semua yang sesuai dengan kondisimu.'),
            _checks(symptoms, _symptoms, _noSymptoms,
              () { _symptoms.clear(); _noSymptoms = !_noSymptoms; _symptomsAnswered = _noSymptoms; },
              (v) { _noSymptoms = false; if (!_symptoms.add(v)) _symptoms.remove(v); _symptomsAnswered = _symptoms.isNotEmpty; }),
          ]),
          _panel('7. Apakah ada perubahan kondisi atau kebiasaan akhir-akhir ini?', [
            _checks(factors, _factors, _noFactors,
              () { _factors.clear(); _noFactors = !_noFactors; _factorsAnswered = _noFactors; },
              (v) { _noFactors = false; if (!_factors.add(v)) _factors.remove(v); _factorsAnswered = _factors.isNotEmpty; }),
          ]),
          _panel('8. Apakah kamu sudah melakukan test pack?', [
            _choices(const {'not_yet': 'Belum', 'positive': 'Sudah, positif', 'negative': 'Sudah, negatif', 'unclear': 'Hasil tidak jelas atau tidak valid', 'skip': 'Tidak ingin menjawab'}, _test, (v) => _test = v),
          ]),
          _panel('9. Apakah kamu mengalami keluhan berikut saat ini?', [
            _checks([...emergency, ...urgent], _redFlags, _noFlags,
              () { _redFlags.clear(); _noFlags = !_noFlags; _flagsAnswered = _noFlags; },
              (v) { _noFlags = false; if (!_redFlags.add(v)) _redFlags.remove(v); _flagsAnswered = _redFlags.isNotEmpty; }),
            if (_hasEmergency || _hasUrgent) _safetyAdvice(),
          ]),
          _panel('10. Apakah ada keluhan lainnya? (Opsional)', [
            TextField(controller: _notes, maxLines: 3, maxLength: 500,
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Ceritakan keluhan yang kamu alami'),
              onChanged: (_) => _change(() {})),
          ]),
          const Text('Jawaban digunakan di halaman ini saja, tidak disimpan ke database atau dibagikan kepada pasangan.',
            style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 14),
          if (_error != null) ...[Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)), const SizedBox(height: 8)],
          FilledButton.icon(onPressed: _calculate, icon: const Icon(Icons.fact_check_outlined),
            style: FilledButton.styleFrom(backgroundColor: pink, foregroundColor: Colors.white, padding: const EdgeInsets.all(16)),
            label: const Text('Lihat Hasil Pemeriksaan')),
          if (_showResult) ...[const SizedBox(height: 18), _result()],
          TextButton(onPressed: _reset, child: const Text('Isi Ulang Kuesioner')),
        ])),
      ),
    ))),
  );
}
