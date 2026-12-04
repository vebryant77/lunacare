import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';
import '../artikel/data_artikel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const LunaCareAdmin());
}

const pink = Color(0xFFD97E9E);
const pinkDark = Color(0xFFC85F87);
const pinkLight = Color(0xFFFFEAF1);
const background = Color(0xFFFFF9FB);
const ink = Color(0xFF493A42);
const muted = Color(0xFF76636D);
const line = Color(0xFFEDE3E7);

class LunaCareAdmin extends StatelessWidget {
  const LunaCareAdmin({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'LunaCare Admin',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: pink, primary: pinkDark),
      scaffoldBackgroundColor: background,
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    ),
    home: const AdminAuthGate(),
  );
}

class AdminAuthGate extends StatefulWidget {
  const AdminAuthGate({super.key});
  @override
  State<AdminAuthGate> createState() => _AdminAuthGateState();
}
class _AdminAuthGateState extends State<AdminAuthGate> {
  late final Stream<User?> auth = FirebaseAuth.instance.authStateChanges();
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: auth,
    builder: (context, snapshot) {
      if (snapshot.hasError) return const AccessNotice(message: 'Autentikasi gagal.');
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final user = snapshot.data;
      if (user == null) return const AdminLogin();
      return AdminRoleGate(key: ValueKey(user.uid), user: user);
    },
  );
}

class AccessNotice extends StatelessWidget {
  final String message;
  const AccessNotice({super.key, required this.message});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Padding(
    padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.lock_outline, size: 48, color: pinkDark),
      const SizedBox(height: 16), Text(message, textAlign: TextAlign.center),
      const SizedBox(height: 16), FilledButton(onPressed: () async {
        try { await FirebaseAuth.instance.signOut(); }
        catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal keluar. Coba lagi.'))); }
      }, child: const Text('Keluar')),
    ]),
  )));
}

class AdminRoleGate extends StatefulWidget {
  final User user;
  const AdminRoleGate({super.key, required this.user});
  @override
  State<AdminRoleGate> createState() => _AdminRoleGateState();
}
class _AdminRoleGateState extends State<AdminRoleGate> {
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> role = FirebaseFirestore.instance
      .collection('admins').doc(widget.user.uid).snapshots(includeMetadataChanges: true);
  @override
  Widget build(BuildContext context) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
    stream: role, builder: (context, snapshot) {
      if (snapshot.hasError) return const AccessNotice(message: 'Hak akses admin tidak dapat diverifikasi. Periksa Rules dan koneksi.');
      if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      final doc = snapshot.data!;
      if (doc.metadata.isFromCache || doc.metadata.hasPendingWrites) {
        return const AccessNotice(message: 'Verifikasi admin memerlukan koneksi ke server.');
      }
      if (!doc.exists || doc.data()?['active'] != true) {
        return const AccessNotice(message: 'Akun ini tidak memiliki hak akses administrator.');
      }
      return AdminHome(key: ValueKey(widget.user.uid), user: widget.user);
    },
  );
}

class AdminLogin extends StatefulWidget {
  const AdminLogin({super.key});
  @override
  State<AdminLogin> createState() => _AdminLoginState();
}
class _AdminLoginState extends State<AdminLogin> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;
  String? error;
  @override
  void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  Future<void> login() async {
    if (busy) return;
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      setState(() => error = 'Email dan kata sandi wajib diisi.'); return;
    }
    setState(() { busy = true; error = null; });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.text.trim(), password: password.text);
    } catch (_) {
      if (mounted) setState(() => error = 'Login gagal. Periksa email, kata sandi dan koneksi.');
    } finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: SingleChildScrollView(
    padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
      child: Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const CircleAvatar(radius: 36, backgroundColor: pinkLight, child: Icon(Icons.spa_rounded, size: 42, color: pinkDark)),
        const SizedBox(height: 20), const Text('LunaCare Admin', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: ink)),
        const SizedBox(height: 8), const Text('Panel pengelolaan aplikasi', style: TextStyle(color: muted)),
        const SizedBox(height: 24), TextField(controller: email, enabled: !busy, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email admin', prefixIcon: Icon(Icons.email_outlined))),
        const SizedBox(height: 14), TextField(controller: password, enabled: !busy, obscureText: true, onSubmitted: (_) => login(), decoration: const InputDecoration(labelText: 'Kata sandi', prefixIcon: Icon(Icons.lock_outline))),
        if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
        const SizedBox(height: 24), SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: busy ? null : login, icon: const Icon(Icons.login), label: Text(busy ? 'Memeriksa...' : 'Masuk'))),
        const SizedBox(height: 12), const Text('Khusus akun administrator yang ditunjuk.', textAlign: TextAlign.center),
      ]))),
    ),
  )));
}

class AdminArticle {
  final Artikel data;
  final bool published;
  final Timestamp? updatedAt;
  const AdminArticle(this.data, this.published, this.updatedAt);
  String get title => data.judul;
  String get category => data.kategori;
  factory AdminArticle.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data();
    return AdminArticle(Artikel.fromMap(doc.id, map), map['isPublished'] == true, map['updatedAt'] as Timestamp?);
  }
}

class AdminHome extends StatefulWidget {
  final User user;
  const AdminHome({super.key, required this.user});
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int page = 0;
  String articleQuery = '';
  bool busy = false;
  List<AdminArticle> articles = [];
  final collection = FirebaseFirestore.instance.collection('articles');
  late Stream<QuerySnapshot<Map<String, dynamic>>> articleStream = collection.snapshots(includeMetadataChanges: true);
  static const categories = <String>['Menstruasi', 'Kesehatan', 'Wellness', 'Kebersihan', 'Nutrisi'];
  List<String> get allCategories => {...categories, ...articles.map((a) => a.category)}.toList();
  static const labels = ['Dasbor', 'Pengguna', 'Artikel', 'Kategori', 'Pasangan', 'Pengaturan'];
  static const icons = [Icons.dashboard_outlined, Icons.people_outline, Icons.article_outlined, Icons.category_outlined, Icons.favorite_border, Icons.settings_outlined];

  void checkSession() {
    if (!mounted || FirebaseAuth.instance.currentUser?.uid != widget.user.uid) {
      throw StateError('Sesi admin berubah.');
    }
  }
  void notify(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
  Future<void> logout() async {
    try { await FirebaseAuth.instance.signOut(); } catch (_) { notify('Gagal keluar. Coba lagi.'); }
  }
  void selectPage(int value, {bool closeDrawer = false}) {
    if (closeDrawer) Navigator.of(context).pop();
    setState(() { if (page != value) articleQuery = ''; page = value; });
  }
  Future<void> perform(Future<void> Function() operation, String success) async {
    if (busy || !mounted) return;
    setState(() => busy = true);
    try { checkSession(); await operation(); checkSession(); notify(success); }
    catch (e) { notify(e is StateError ? e.message.toString() : 'Operasi gagal. Periksa hak admin dan koneksi, lalu muat ulang.'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  Future<void> updateExisting(AdminArticle old, Map<String, dynamic>? data) async {
    await FirebaseFirestore.instance.runTransaction((tx) async {
      checkSession();
      final ref = collection.doc(old.data.id);
      final snap = await tx.get(ref);
      if (!snap.exists || snap.data()?['updatedAt'] != old.updatedAt) {
        throw StateError('Artikel telah berubah atau dihapus. Buka ulang sebelum mengedit.');
      }
      checkSession();
      if (data == null) { tx.delete(ref); }
      else { tx.update(ref, {...data, 'updatedAt': FieldValue.serverTimestamp()}); }
    });
  }

  Widget brand() => const Row(children: [
    CircleAvatar(backgroundColor: pinkLight, child: Icon(Icons.spa_rounded, color: pinkDark)),
    SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('LunaCare', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ink)),
      Text('Panel Administrator', style: TextStyle(fontSize: 12, color: muted)),
    ])),
  ]);

  Widget panel(Widget child) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: line), borderRadius: BorderRadius.circular(18)),
    child: child,
  );

  Widget sidebar({bool drawer = false}) => ColoredBox(
    color: Colors.white,
    child: SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.all(22), child: brand()),
      const Divider(color: line),
      Expanded(child: ListView(padding: const EdgeInsets.all(12), children: [
        for (int i = 0; i < labels.length; i++)
          Padding(padding: const EdgeInsets.only(bottom: 5), child: ListTile(
            selected: page == i, selectedTileColor: pinkLight, selectedColor: pinkDark,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: Icon(icons[i]), title: Text(labels[i]), onTap: () => selectPage(i, closeDrawer: drawer),
          )),
      ])),
      const Divider(color: line),
      ListTile(leading: const Icon(Icons.logout), title: const Text('Keluar'), onTap: () { if (drawer) Navigator.of(context).pop(); logout(); }),
      const SizedBox(height: 12),
    ])),
  );

  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: articleStream, builder: (context, snapshot) {
      if (snapshot.hasError || !snapshot.hasData || snapshot.data!.metadata.isFromCache || snapshot.data!.metadata.hasPendingWrites) {
        return Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (!snapshot.hasError && !snapshot.hasData) const CircularProgressIndicator(),
          const SizedBox(height: 12), Text(snapshot.hasError ? 'Gagal membaca artikel. Periksa Rules dan akses admin.' : 'Menunggu data artikel dari server.'),
          TextButton(onPressed: () => setState(() => articleStream = collection.snapshots(includeMetadataChanges: true)), child: const Text('Muat ulang')),
          TextButton(onPressed: logout, child: const Text('Keluar')),
        ]))));
      }
      try {
        articles = snapshot.data!.docs.map(AdminArticle.fromDoc).toList()
          ..sort((a,b) { final x = a.updatedAt; final y = b.updatedAt; if (x == null) return y == null ? a.data.id.compareTo(b.data.id) : 1; if (y == null) return -1; return y.compareTo(x); });
      } catch (_) {
        return Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Text('Format dokumen artikel tidak valid. Periksa Firestore.'), TextButton(onPressed: logout, child: const Text('Keluar'))])));
      }
      return dashboardLayout(context);
    });

  Widget dashboardLayout(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final desktop = constraints.maxWidth >= 900;
      return Scaffold(
        appBar: desktop ? null : AppBar(title: Text(labels[page]), backgroundColor: Colors.white),
        drawer: desktop ? null : Drawer(child: sidebar(drawer: true)),
        body: Row(children: [
          if (desktop) SizedBox(width: 250, child: sidebar()),
          if (desktop) const VerticalDivider(width: 1, color: line),
          Expanded(child: SafeArea(child: Column(children: [
            if (desktop) Container(color: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18), child: Row(children: [
              Text(labels[page], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ink)),
              const Spacer(), const CircleAvatar(backgroundColor: pinkLight, child: Icon(Icons.person_outline, color: pinkDark)),
              const SizedBox(width: 10), Flexible(child: Text(widget.user.email ?? 'Admin', overflow: TextOverflow.ellipsis)),
            ])),
            Expanded(child: ListView(key: ValueKey(page), padding: const EdgeInsets.all(20), children: [
              if (busy) const LinearProgressIndicator(),
              if (busy) const SizedBox(height: 12),
              switch (page) { 0 => dashboard(), 1 => usersPage(), 2 => articlesPage(), 3 => categoriesPage(), 4 => partnerPage(), _ => settingsPage() },
            ])),
          ]))),
        ]),
      );
    });
  }

  Widget heading(String title, String subtitle) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: ink)),
    const SizedBox(height: 5), Text(subtitle, style: const TextStyle(color: muted)), const SizedBox(height: 20),
  ]);

  Widget stat(String label, Object count, IconData icon) => panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: pinkDark, size: 29), const SizedBox(height: 12),
    Text('$count', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: ink)),
    Text(label, style: const TextStyle(color: muted)),
  ]));

  Widget dashboard() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    heading('Selamat datang, Admin!', 'Ringkasan pengelolaan LunaCare.'),
    LayoutBuilder(builder: (context, c) {
      final columns = c.maxWidth >= 1000 ? 4 : c.maxWidth >= 520 ? 2 : 1;
      final width = (c.maxWidth - (columns - 1) * 12) / columns;
      return Wrap(spacing: 12, runSpacing: 12, children: [
        SizedBox(width: width, child: stat('Total pengguna (belum tersedia)', '—', Icons.people_outline)),
        SizedBox(width: width, child: stat('Total artikel', articles.length, Icons.article_outlined)),
        SizedBox(width: width, child: stat('Artikel terbit', articles.where((a) => a.published).length, Icons.check_circle_outline)),
        SizedBox(width: width, child: stat('Kategori', allCategories.length, Icons.category_outlined)),
      ]);
    }),
    const SizedBox(height: 20),
    panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Status artikel', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 16),
      Text('Terbit: ${articles.where((a) => a.published).length} dari ${articles.length}'), const SizedBox(height: 8),
      LinearProgressIndicator(value: articles.isEmpty ? 0.0 : articles.where((a) => a.published).length / articles.length, color: pinkDark, backgroundColor: pinkLight),
      const SizedBox(height: 12), Text('Draf: ${articles.where((a) => !a.published).length}'),
    ])),
    const SizedBox(height: 20),
    panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, children: [const Text('Artikel terbaru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), TextButton(onPressed: () => selectPage(2), child: const Text('Kelola artikel'))]),
      if (articles.isEmpty) const Text('Belum ada artikel.'),
      for (final a in articles.take(5)) ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.article_outlined, color: pinkDark), title: Text(a.title), subtitle: Text(a.category), trailing: Text(a.published ? 'Terbit' : 'Draf')),
    ])),
  ]);

  Widget usersPage() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    heading('Manajemen Pengguna', 'Akses akun pengguna belum diaktifkan.'),
    panel(const ListTile(leading: Icon(Icons.lock_outline, color: pinkDark), title: Text('Data pribadi dilindungi'), subtitle: Text('Jumlah agregat pengguna membutuhkan backend khusus. Panel artikel tidak memiliki izin membaca profil atau riwayat kesehatan pengguna lain.'))),
  ]);
  Widget articlesPage() {
    final filtered = articles.where((a) => '${a.title} ${a.category}'.toLowerCase().contains(articleQuery.toLowerCase()));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      heading('Manajemen Artikel', 'Tambah, ubah, terbitkan, atau hapus artikel dari Firestore.'),
      FilledButton.icon(onPressed: busy ? null : () => editArticle(), icon: const Icon(Icons.add), label: const Text('Tambah Artikel')),
      const SizedBox(height: 16),
      panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Cari artikel atau kategori'), onChanged: (v) => setState(() => articleQuery = v)),
        const SizedBox(height: 14),
        if (filtered.isEmpty) const Text('Artikel tidak ditemukan.'),
        for (final a in filtered) ...[
          ListTile(contentPadding: EdgeInsets.zero, title: Text(a.title), subtitle: Text('${a.category} • ${a.published ? 'Terbit' : 'Draf'}'), trailing: PopupMenuButton<String>(enabled: !busy, onSelected: (action) {
            if (action == 'edit') { editArticle(a); } else if (action == 'delete') { deleteArticle(a); } else { toggleArticle(a); }
          }, itemBuilder: (_) => [const PopupMenuItem(value: 'edit', child: Text('Ubah artikel')), PopupMenuItem(value: 'publish', child: Text(a.published ? 'Jadikan draf' : 'Terbitkan')), const PopupMenuItem(value: 'delete', child: Text('Hapus artikel'))])),
          const Divider(color: line),
        ],
      ])),
    ]);
  }

  Future<void> editArticle([AdminArticle? old]) async {
    final result = await showDialog<AdminArticle>(context: context, builder: (_) => ArticleEditor(categories: allCategories, initial: old));
    if (!mounted || result == null) return;
    await perform(() async {
      final fields = {...result.data.toMap(), 'isPublished': result.published};
      if (old == null) {
        final ref = collection.doc();
        await FirebaseFirestore.instance.runTransaction<void>((tx) async {
          checkSession();
          final existing = await tx.get(ref);
          if (existing.exists) throw StateError('ID artikel sudah ada. Coba lagi.');
          checkSession();
          tx.set(ref, {...fields, 'createdAt': FieldValue.serverTimestamp(), 'updatedAt': FieldValue.serverTimestamp()});
        });
      } else { await updateExisting(old, fields); }
    }, 'Artikel berhasil disimpan.');
  }
  Future<void> toggleArticle(AdminArticle article) async {
    if (!article.published && article.data.sumber.trim().isEmpty) {
      notify('Lengkapi sumber kesehatan melalui Ubah artikel sebelum menerbitkan.'); return;
    }
    await perform(() => updateExisting(article, {'isPublished': !article.published}), 'Status artikel diperbarui.');
  }
  Future<void> deleteArticle(AdminArticle article) async {
    final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Hapus artikel?'), content: Text('Hapus “${article.title}” secara permanen? Gunakan draf jika hanya ingin menyembunyikannya.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus'))]));
    if (!mounted || yes != true) return;
    await perform(() => updateExisting(article, null), 'Artikel dihapus.');
  }
  Widget categoriesPage() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    heading('Kategori Artikel', 'Kategori mengikuti filter aplikasi mobile. Pilih kategori saat mengedit artikel.'),
    panel(Column(children: [for (final c in allCategories) ListTile(title: Text(c), subtitle: Text('${articles.where((a) => a.category == c).length} artikel'), leading: const Icon(Icons.label_outline, color: pinkDark))])),
  ]);
  Widget partnerPage() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    heading('Manajemen Pasangan', 'Privasi koneksi pasangan tetap dilindungi.'),
    panel(const ListTile(leading: Icon(Icons.lock_outline, color: pinkDark), title: Text('Statistik agregat belum tersedia'), subtitle: Text('Panel artikel tidak membaca identitas pasangan, kode undangan atau ringkasan kesehatan.'))),
  ]);
  Widget settingsPage() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    heading('Pengaturan', 'Informasi akun dan lingkungan aplikasi.'),
    panel(Column(children: [
      ListTile(leading: const Icon(Icons.person_outline), title: const Text('Akun admin'), subtitle: Text(widget.user.email ?? 'Admin')),
      const ListTile(leading: Icon(Icons.language), title: Text('Bahasa'), subtitle: Text('Indonesia')),
      const ListTile(leading: Icon(Icons.storage_outlined), title: Text('Penyimpanan'), subtitle: Text('Cloud Firestore')),
      const ListTile(leading: Icon(Icons.security), title: Text('Autentikasi'), subtitle: Text('Firebase Authentication dan hak akses admin')),
    ])), const SizedBox(height: 16), OutlinedButton.icon(onPressed: busy ? null : logout, icon: const Icon(Icons.logout), label: const Text('Keluar')),
  ]);
}

class ArticleEditor extends StatefulWidget {
  final List<String> categories;
  final AdminArticle? initial;
  const ArticleEditor({super.key, required this.categories, this.initial});
  @override
  State<ArticleEditor> createState() => _ArticleEditorState();
}
class _ArticleEditorState extends State<ArticleEditor> {
  final form = GlobalKey<FormState>();
  late final TextEditingController title, summary, image, source, minutes;
  final sections = <(TextEditingController, TextEditingController)>[];
  final retired = <(TextEditingController, TextEditingController)>[];
  late String category;
  late bool published;
  @override
  void initState() {
    super.initState();
    final a = widget.initial?.data;
    title = TextEditingController(text: a?.judul ?? '');
    summary = TextEditingController(text: a?.ringkasan ?? '');
    image = TextEditingController(text: a?.gambar ?? '');
    source = TextEditingController(text: a?.sumber ?? '');
    minutes = TextEditingController(text: '${a?.menitBaca ?? 5}');
    category = a?.kategori ?? widget.categories.first;
    published = widget.initial?.published ?? false;
    for (final b in a?.bagian ?? <BagianArtikel>[]) {
      sections.add((TextEditingController(text: b.judul), TextEditingController(text: b.isi)));
    }
    if (sections.isEmpty) addSection();
  }
  void addSection() => sections.add((TextEditingController(), TextEditingController()));
  @override
  void dispose() {
    for (final c in [title, summary, image, source, minutes]) { c.dispose(); }
    for (final pair in [...sections, ...retired]) { pair.$1.dispose(); pair.$2.dispose(); }
    super.dispose();
  }
  Widget field(TextEditingController c, String label, {int lines = 1, int max = 200, bool mandatory = true, String? Function(String?)? validator}) => Padding(
    padding: const EdgeInsets.only(bottom: 12), child: TextFormField(controller: c, maxLines: lines, maxLength: max,
      decoration: InputDecoration(labelText: label, alignLabelWithHint: lines > 1),
      validator: validator ?? ((v) => mandatory && (v == null || v.trim().isEmpty) ? '$label wajib diisi.' : null)),
  );
  void save() {
    if (!form.currentState!.validate()) return;
    final data = Artikel(id: widget.initial?.data.id ?? '', judul: title.text.trim(), kategori: category,
      gambar: image.text.trim(), ringkasan: summary.text.trim(), menitBaca: int.parse(minutes.text.trim()),
      sumber: source.text.trim(), urutan: widget.initial?.data.urutan ?? 9999,
      bagian: sections.map((p) => BagianArtikel(judul: p.$1.text.trim(), isi: p.$2.text.trim())).toList());
    Navigator.pop(context, AdminArticle(data, published, widget.initial?.updatedAt));
  }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.initial == null ? 'Tambah Artikel' : 'Ubah Artikel'),
    content: SizedBox(width: 620, child: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      field(title, 'Judul'),
      DropdownButtonFormField<String>(initialValue: category, isExpanded: true, decoration: const InputDecoration(labelText: 'Kategori'), items: widget.categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) { if (v != null) setState(() => category = v); }),
      const SizedBox(height: 12), field(summary, 'Ringkasan', lines: 3, max: 1500),
      field(image, 'Gambar (URL HTTPS atau assets/images/artikel/...)', max: 2048, mandatory: false, validator: (v) {
        final text = v?.trim() ?? ''; final uri = Uri.tryParse(text);
        if (text.isEmpty || text.startsWith('assets/images/artikel/') || (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty)) return null;
        return 'Gunakan URL HTTPS atau path aset artikel.';
      }),
      field(minutes, 'Menit baca (1–120)', max: 3, validator: (v) { final n = int.tryParse(v?.trim() ?? ''); return n == null || n < 1 || n > 120 ? 'Masukkan angka 1–120.' : null; }),
      field(source, 'Sumber kesehatan / referensi', max: 2000, lines: 2, mandatory: published),
      const Text('Isi artikel (per bagian)', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      for (final pair in sections) Column(key: ObjectKey(pair.$1), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [Expanded(child: Text('Bagian ${sections.indexOf(pair) + 1}')), IconButton(onPressed: sections.length <= 1 ? null : () => setState(() { sections.remove(pair); retired.add(pair); }), icon: const Icon(Icons.delete_outline), tooltip: 'Hapus bagian')]),
        field(pair.$1, 'Judul bagian'), field(pair.$2, 'Isi bagian', lines: 6, max: 10000), const Divider(),
      ]),
      OutlinedButton.icon(onPressed: sections.length >= 12 ? null : () => setState(addSection), icon: const Icon(Icons.add), label: const Text('Tambah bagian')),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Terbitkan artikel'), subtitle: const Text('Periksa akurasi dan sumber kesehatan sebelum publikasi.'), value: published, onChanged: (v) => setState(() => published = v)),
    ])))),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')), FilledButton(onPressed: save, child: const Text('Simpan'))],
  );
}
