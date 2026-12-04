import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'partner_sharing_service.dart';

class PartnerSharingPage extends StatefulWidget {
  const PartnerSharingPage({super.key, required this.service});
  final PartnerSharingService service;

  @override
  State<PartnerSharingPage> createState() => _PartnerSharingPageState();
}

class _PartnerSharingPageState extends State<PartnerSharingPage> {
  Map<String, dynamic>? _draft;
  Map<String, dynamic>? _previous;
  final Set<String> _selected = {};
  bool _loading = true;
  bool _busy = false;
  bool _sessionChanged = false;
  String? _error;
  StreamSubscription<User?>? _auth;
  PartnerSharingService get _service => widget.service;

  @override
  void initState() {
    super.initState();
    _auth = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted || user?.uid == _service.uid) return;
      setState(() {
        _sessionChanged = true;
        _draft = null;
        _previous = null;
        _selected.clear();
        _loading = false;
        _error = 'Sesi akun berubah. Buka kembali halaman pasangan.';
      });
    });
    _load();
  }

  @override
  void dispose() {
    _auth?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (_sessionChanged || _busy) return;
    setState(() {
      _loading = true;
      _draft = null;
      _previous = null;
      _selected.clear();
      _error = null;
    });
    try {
      final previous = await _service.readOwn();
      final draft = await _service.loadDraft();
      if (!mounted || _sessionChanged) return;
      setState(() {
        _previous = previous;
        _draft = draft;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || _sessionChanged) return;
      setState(() {
        _loading = false;
        _error = 'Tidak dapat memuat ringkasan. Periksa koneksi atau status pasangan.';
      });
    }
  }

  Future<void> _act({required bool revoke}) async {
    if (_busy || _sessionChanged || (!revoke && (_draft == null || _selected.isEmpty))) return;
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(revoke ? 'Cabut semua izin?' : 'Bagikan ringkasan ini?'),
      content: Text(revoke
          ? 'Pasangan tidak dapat mengambil ringkasan ini lagi dari server. Data yang sudah dilihat tidak dapat ditarik kembali.'
          : 'Hanya kategori yang dicentang akan dibagikan. Ringkasan sebelumnya diganti dan akses berlaku 24 jam.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(revoke ? 'Cabut izin' : 'Bagikan')),
      ],
    ));
    if (confirmed != true || !mounted || _sessionChanged || _busy) return;
    setState(() => _busy = true);
    try {
      if (revoke) {
        await _service.revoke();
      } else {
        await _service.publish(Map<String, dynamic>.from(_draft!), Set<String>.from(_selected));
      }
      if (!mounted || _sessionChanged) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(revoke ? 'Izin berbagi dicabut.' : 'Ringkasan berhasil dibagikan.')));
      Navigator.pop(context);
    } catch (_) {
      if (!mounted || _sessionChanged) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perubahan belum terkonfirmasi. Periksa internet dan muat ulang.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _choice(String key, String title, String? preview) => CheckboxListTile(
    title: Text(title), subtitle: Text(preview ?? 'Data belum tersedia'),
    value: _selected.contains(key),
    onChanged: preview == null || _busy ? null : (value) => setState(() {
      if (value == true) {
        _selected.add(key);
      } else {
        _selected.remove(key);
      }
    }),
  );

  @override
  Widget build(BuildContext context) {
    final d = _draft;
    final previous = _previous;
    final updated = previous?['updatedAt'];
    final active = updated is Timestamp && DateTime.now().isBefore(updated.toDate().add(const Duration(hours: 24)));
    return Scaffold(
      appBar: AppBar(title: const Text('Privasi & Kontrol'), actions: [
        IconButton(onPressed: _loading || _busy || _sessionChanged ? null : _load, icon: const Icon(Icons.refresh), tooltip: 'Muat ulang'),
      ]),
      body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Tubuh Anda. Data Anda. Pilihan Anda.', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Pilih ringkasan yang ingin dibagikan. Tidak ada kategori yang dipilih otomatis. Ringkasan berlaku 24 jam dan tidak diperbarui otomatis.'),
          const SizedBox(height: 12),
          if (_loading) const Center(child: CircularProgressIndicator()),
          if (_error != null) Text(_error!),
          if (d != null) ...[
            Text(active ? 'Ringkasan sebelumnya masih aktif.' : 'Tidak ada ringkasan aktif berdasarkan pembacaan terakhir.'),
            if (active) Text('Kategori terakhir: ${_categories(previous!)}'),
            const SizedBox(height: 12),
            Card(child: Column(children: [
              _choice('name', 'Bagikan nama', d['displayName'] as String?),
              _choice('cycle', 'Bagikan informasi siklus', d['cycleStart'] == null ? null :
                  'Mulai terakhir: ${d['cycleStart']}\nRata-rata: ${d['cycleLength'] ?? 'belum cukup data'}${d['cycleLength'] == null ? '' : ' hari'}'),
              _choice('prediction', 'Bagikan prediksi menstruasi', d['predictedDate'] == null ? null : 'Perkiraan: ${d['predictedDate']} (bukan kepastian)'),
              _choice('mood', 'Bagikan mood hari ini', d['mood'] == null ? null : '${d['mood']} • ${d['moodDate']}'),
            ])),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: _busy || _selected.isEmpty ? null : () => _act(revoke: false),
                icon: const Icon(Icons.share_outlined), label: Text(_busy ? 'Memproses...' : 'Bagikan / Perbarui Ringkasan')),
          ],
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: _busy || _sessionChanged || _loading ? null : () => _act(revoke: true),
              icon: const Icon(Icons.lock_outline), label: const Text('Cabut Semua Izin')),
          const SizedBox(height: 16),
          const Text('Catatan mood, riwayat lengkap, email, kesehatan seksual, dan hasil tes tidak termasuk ringkasan. Jika data berubah atau dihapus, perbarui atau cabut ringkasan lama.'),
        ]),
      ))),
    );
  }

  String _categories(Map<String, dynamic> d) => [
    if (d['displayName'] != null) 'Nama',
    if (d['cycleStart'] != null) 'Siklus',
    if (d['predictedDate'] != null) 'Prediksi',
    if (d['mood'] != null) 'Mood',
  ].join(', ');
}

class PartnerSharedPage extends StatefulWidget {
  const PartnerSharedPage({super.key, required this.service, this.profileOnly = false});
  final PartnerSharingService service;
  final bool profileOnly;

  @override
  State<PartnerSharedPage> createState() => _PartnerSharedPageState();
}

class _PartnerSharedPageState extends State<PartnerSharedPage> with WidgetsBindingObserver {
  Map<String, dynamic>? _data;
  bool _loading = true;
  bool _sessionChanged = false;
  String? _message;
  StreamSubscription<User?>? _auth;
  Timer? _expiryTimer;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _auth = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted || user?.uid == widget.service.uid) return;
      _generation++;
      _expiryTimer?.cancel();
      setState(() {
        _sessionChanged = true;
        _loading = false;
        _data = null;
        _message = 'Sesi akun berubah. Buka kembali halaman pasangan.';
      });
    });
    _load();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _load();
    } else {
      _generation++;
      _expiryTimer?.cancel();
      if (mounted) setState(() { _data = null; _loading = false; });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _auth?.cancel();
    _expiryTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted || _sessionChanged) return;
    final generation = ++_generation;
    _expiryTimer?.cancel();
    setState(() { _loading = true; _data = null; _message = null; });
    try {
      final data = await widget.service.readPeer();
      if (!mounted || _sessionChanged || generation != _generation) return;
      final updated = data?['updatedAt'];
      final remaining = updated is Timestamp
          ? updated.toDate().add(const Duration(hours: 24)).difference(DateTime.now()) : Duration.zero;
      if (data == null || remaining <= Duration.zero) {
        setState(() { _loading = false; _message = 'Belum ada ringkasan aktif yang dibagikan.'; });
        return;
      }
      setState(() { _loading = false; _data = data; });
      // Revalidate periodically while this page is open; no offline display.
      _expiryTimer = Timer(remaining < const Duration(seconds: 30) ? remaining : const Duration(seconds: 30), _load);
    } catch (_) {
      if (!mounted || _sessionChanged || generation != _generation) return;
      setState(() {
        _loading = false;
        _data = null;
        _message = 'Ringkasan belum dibagikan, kedaluwarsa, izin dicabut, atau koneksi tidak tersedia.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    final updated = d?['updatedAt'];
    final scheme = Theme.of(context).colorScheme;
    final expiry = updated is Timestamp ? updated.toDate().add(const Duration(hours: 24)) : null;
    return Scaffold(
      appBar: AppBar(title: Text(widget.profileOnly ? 'Profil Pasangan' : 'Informasi Siklus'), actions: [
        IconButton(onPressed: _loading || _sessionChanged ? null : _load, icon: const Icon(Icons.refresh), tooltip: 'Muat ulang'),
      ]),
      body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          if (_loading) const Center(child: CircularProgressIndicator()),
          if (_message != null) Text(_message!),
          if (d != null) ...[
            Card(color: scheme.secondaryContainer, child: ListTile(
              leading: Icon(Icons.person_outline, color: scheme.primary),
              title: Text(d['displayName'] as String? ?? 'Nama belum dibagikan'),
              subtitle: const Text('Ringkasan yang dibagikan pasangan'),
            )),
            if (!widget.profileOnly) ...[
              if (d['cycleStart'] != null) Card(child: ListTile(
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Mulai menstruasi terakhir saat dibagikan'), subtitle: Text('${d['cycleStart']}'),
              )),
              if (d['cycleLength'] != null) Card(child: ListTile(
                leading: const Icon(Icons.autorenew), title: const Text('Rata-rata siklus'), subtitle: Text('${d['cycleLength']} hari'),
              )),
              if (d['predictedDate'] != null) Card(child: ListTile(
                leading: const Icon(Icons.event_outlined), title: const Text('Perkiraan tanggal menstruasi'), subtitle: Text('${d['predictedDate']} • bukan kepastian'),
              )),
              if (d['mood'] != null) Card(child: ListTile(
                leading: const Icon(Icons.mood_outlined), title: const Text('Mood saat dibagikan'), subtitle: Text('${d['mood']} • ${d['moodDate']}'),
              )),
              if (d['cycleStart'] == null && d['predictedDate'] == null && d['mood'] == null)
                const Text('Belum ada informasi siklus atau mood yang dibagikan.'),
            ],
            const SizedBox(height: 12),
            if (expiry != null) Text('Berlaku sampai: ${expiry.toLocal().toString().substring(0, 16)} (waktu perangkat).'),
            const Text('Data merupakan ringkasan saat terakhir dibagikan, bukan pemantauan langsung. Hormati pilihan privasi pasangan.'),
          ],
        ]),
      ))),
    );
  }
}
