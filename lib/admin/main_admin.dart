import 'package:flutter/material.dart';

void main() => runApp(const LunaCareAdmin());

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
    home: const AdminHome(),
  );
}

class AdminArticle {
  final String title, category, summary, content;
  final bool published;
  const AdminArticle(this.title, this.category, this.summary, this.content, this.published);
}

class DemoUser {
  final String name, email, status;
  const DemoUser(this.name, this.email, this.status);
}

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  bool signedIn = false;
  int page = 0;
  String articleQuery = '', userQuery = '';
  final articles = <AdminArticle>[
    const AdminArticle('Mengenal Menstruasi Lebih Dekat', 'Menstruasi', 'Contoh ringkasan artikel.', 'Contoh isi artikel edukasi.', true),
    const AdminArticle('Menjaga Suasana Hati Saat PMS', 'Kesehatan', 'Contoh ringkasan artikel.', 'Contoh isi artikel edukasi.', true),
    const AdminArticle('Perawatan Diri Sehari-hari', 'Perawatan Diri', 'Contoh ringkasan artikel.', 'Contoh isi artikel edukasi.', false),
  ];
  final users = const <DemoUser>[
    DemoUser('Pengguna Contoh 01', 'user01@example.com', 'Aktif'),
    DemoUser('Pengguna Contoh 02', 'user02@example.com', 'Aktif'),
    DemoUser('Pengguna Contoh 03', 'user03@example.com', 'Nonaktif'),
  ];
  final categories = <String>['Menstruasi', 'Kesehatan', 'Perawatan Diri', 'Kebersihan', 'Nutrisi'];
  static const labels = ['Dasbor', 'Pengguna', 'Artikel', 'Kategori', 'Pasangan', 'Pengaturan'];
  static const icons = [Icons.dashboard_outlined, Icons.people_outline, Icons.article_outlined, Icons.category_outlined, Icons.favorite_border, Icons.settings_outlined];

  void notify(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  void logout() => setState(() { signedIn = false; page = 0; articleQuery = ''; userQuery = ''; });
  void selectPage(int value, {bool closeDrawer = false}) {
    if (closeDrawer) Navigator.of(context).pop();
    setState(() {
      if (page != value) { articleQuery = ''; userQuery = ''; }
      page = value;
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

  Widget demoNotice() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: pinkLight, borderRadius: BorderRadius.circular(12)),
    child: const Row(children: [Icon(Icons.info_outline, color: pinkDark), SizedBox(width: 10), Expanded(child: Text('Mode demonstrasi: data fiktif, belum terhubung ke Firebase. Perubahan hilang saat halaman dimuat ulang.'))]),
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
  Widget build(BuildContext context) {
    if (!signedIn) return DemoLogin(onEnter: () => setState(() => signedIn = true));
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
              const SizedBox(width: 10), const Text('Admin Demo'),
            ])),
            Expanded(child: ListView(key: ValueKey(page), padding: const EdgeInsets.all(20), children: [
              demoNotice(), const SizedBox(height: 20),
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

  Widget stat(String label, int count, IconData icon) => panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
        SizedBox(width: width, child: stat('Total pengguna', users.length, Icons.people_outline)),
        SizedBox(width: width, child: stat('Total artikel', articles.length, Icons.article_outlined)),
        SizedBox(width: width, child: stat('Artikel terbit', articles.where((a) => a.published).length, Icons.check_circle_outline)),
        SizedBox(width: width, child: stat('Kategori', categories.length, Icons.category_outlined)),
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
      for (final a in articles.reversed.take(5)) ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.article_outlined, color: pinkDark), title: Text(a.title), subtitle: Text(a.category), trailing: Text(a.published ? 'Terbit' : 'Draf')),
    ])),
  ]);

  Widget usersPage() {
    final filtered = users.where((u) => '${u.name} ${u.email}'.toLowerCase().contains(userQuery.toLowerCase()));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      heading('Manajemen Pengguna', 'Daftar akun contoh. Data kesehatan pribadi tidak ditampilkan.'),
      panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Cari pengguna'), onChanged: (v) => setState(() => userQuery = v)),
        const SizedBox(height: 14),
        if (filtered.isEmpty) const Text('Pengguna tidak ditemukan.'),
        for (final u in filtered) ListTile(contentPadding: EdgeInsets.zero, leading: const CircleAvatar(backgroundColor: pinkLight, child: Icon(Icons.person, color: pinkDark)), title: Text(u.name), subtitle: Text(u.email), trailing: Text(u.status)),
      ])),
    ]);
  }

  Widget articlesPage() {
    final filtered = articles.where((a) => '${a.title} ${a.category}'.toLowerCase().contains(articleQuery.toLowerCase()));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      heading('Manajemen Artikel', 'Tambah, ubah, terbitkan, atau hapus artikel contoh.'),
      FilledButton.icon(onPressed: () => editArticle(), icon: const Icon(Icons.add), label: const Text('Tambah Artikel')),
      const SizedBox(height: 16),
      panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Cari artikel atau kategori'), onChanged: (v) => setState(() => articleQuery = v)),
        const SizedBox(height: 14),
        if (filtered.isEmpty) const Text('Artikel tidak ditemukan.'),
        for (final a in filtered) ...[
          ListTile(contentPadding: EdgeInsets.zero, title: Text(a.title), subtitle: Text('${a.category} • ${a.published ? 'Terbit' : 'Draf'}'), trailing: PopupMenuButton<String>(onSelected: (action) {
            if (action == 'edit') { editArticle(a); } else if (action == 'delete') { deleteArticle(a); } else { setState(() => articles[articles.indexOf(a)] = AdminArticle(a.title, a.category, a.summary, a.content, !a.published)); notify('Status artikel diperbarui.'); }
          }, itemBuilder: (_) => [const PopupMenuItem(value: 'edit', child: Text('Ubah artikel')), PopupMenuItem(value: 'publish', child: Text(a.published ? 'Jadikan draf' : 'Terbitkan')), const PopupMenuItem(value: 'delete', child: Text('Hapus artikel'))])),
          const Divider(color: line),
        ],
      ])),
    ]);
  }

  Future<void> editArticle([AdminArticle? old]) async {
    final result = await showDialog<AdminArticle>(context: context, builder: (_) => ArticleEditor(categories: categories, initial: old));
    if (!mounted || result == null) return;
    setState(() { if (old == null) { articles.add(result); } else { articles[articles.indexOf(old)] = result; } });
    notify('Artikel berhasil disimpan dalam simulasi.');
  }
  Future<void> deleteArticle(AdminArticle article) async {
    final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Hapus artikel?'), content: Text('Hapus “${article.title}” dari daftar?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus'))]));
    if (!mounted || yes != true) return;
    setState(() => articles.remove(article)); notify('Artikel dihapus.');
  }

  Widget categoriesPage() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    heading('Kategori Artikel', 'Kelola pengelompokan konten edukasi.'),
    FilledButton.icon(onPressed: addCategory, icon: const Icon(Icons.add), label: const Text('Tambah Kategori')), const SizedBox(height: 16),
    panel(Column(children: [for (final c in categories) ListTile(title: Text(c), subtitle: Text('${articles.where((a) => a.category == c).length} artikel'), leading: const Icon(Icons.label_outline, color: pinkDark), trailing: IconButton(tooltip: 'Hapus kategori', icon: const Icon(Icons.delete_outline), onPressed: () {
      if (categories.length == 1 || articles.any((a) => a.category == c)) { notify('Kategori masih digunakan atau merupakan kategori terakhir.'); return; }
      setState(() => categories.remove(c));
    }))])),
  ]);
  Future<void> addCategory() async {
    final name = await showDialog<String>(context: context, builder: (_) => CategoryEditor(existing: categories));
    if (!mounted || name == null) return;
    setState(() => categories.add(name)); notify('Kategori ditambahkan.');
  }
  Widget partnerPage() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    heading('Manajemen Pasangan', 'Pemantauan layanan koneksi pasangan tanpa membuka informasi kesehatan pribadi.'),
    panel(const ListTile(leading: Icon(Icons.lock_outline, color: pinkDark), title: Text('Belum terhubung ke Firebase'), subtitle: Text('Data koneksi dan laporan penyalahgunaan belum tersedia. Halaman ini tidak menampilkan identitas pasangan atau riwayat kesehatan.'))),
  ]);
  Widget settingsPage() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    heading('Pengaturan', 'Informasi lingkungan pengembangan.'),
    panel(Column(children: const [
      ListTile(leading: Icon(Icons.language), title: Text('Bahasa'), subtitle: Text('Indonesia')),
      ListTile(leading: Icon(Icons.storage_outlined), title: Text('Penyimpanan'), subtitle: Text('Memori sementara (data simulasi)')),
      ListTile(leading: Icon(Icons.security), title: Text('Autentikasi'), subtitle: Text('Belum terintegrasi; akses demo bukan login aman.')),
    ])), const SizedBox(height: 16), OutlinedButton.icon(onPressed: logout, icon: const Icon(Icons.logout), label: const Text('Keluar dari Demo')),
  ]);
}

class DemoLogin extends StatelessWidget {
  final VoidCallback onEnter;
  const DemoLogin({super.key, required this.onEnter});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const CircleAvatar(radius: 36, backgroundColor: pinkLight, child: Icon(Icons.spa_rounded, size: 42, color: pinkDark)), const SizedBox(height: 20),
    const Text('LunaCare Admin', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: ink)), const SizedBox(height: 8),
    const Text('Panel pengelolaan aplikasi', style: TextStyle(color: muted)), const SizedBox(height: 24),
    const Text('Halaman demonstrasi publik. Tidak memerlukan akun atau kata sandi dan tidak berisi data pengguna asli.', textAlign: TextAlign.center), const SizedBox(height: 24),
    SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: onEnter, icon: const Icon(Icons.login), label: const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Masuk Mode Demo')))),
  ])))))));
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
  late final TextEditingController title, summary, content;
  late String category;
  late bool published;
  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.initial?.title ?? '');
    summary = TextEditingController(text: widget.initial?.summary ?? '');
    content = TextEditingController(text: widget.initial?.content ?? '');
    category = widget.initial?.category ?? widget.categories.first;
    published = widget.initial?.published ?? false;
  }
  @override
  void dispose() { title.dispose(); summary.dispose(); content.dispose(); super.dispose(); }
  Widget field(TextEditingController c, String label, {int lines = 1}) => Padding(padding: const EdgeInsets.only(bottom: 14), child: TextFormField(controller: c, maxLines: lines, decoration: InputDecoration(labelText: label, alignLabelWithHint: lines > 1), validator: (v) => v == null || v.trim().isEmpty ? '$label wajib diisi.' : null));
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.initial == null ? 'Tambah Artikel' : 'Ubah Artikel'),
    content: SizedBox(width: 520, child: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
      field(title, 'Judul'),
      DropdownButtonFormField<String>(initialValue: category, isExpanded: true, decoration: const InputDecoration(labelText: 'Kategori'), items: widget.categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) { if (v != null) setState(() => category = v); }),
      const SizedBox(height: 14), field(summary, 'Ringkasan', lines: 2), field(content, 'Isi artikel', lines: 5),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Terbitkan artikel'), value: published, onChanged: (v) => setState(() => published = v)),
    ])))),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')), FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(context, AdminArticle(title.text.trim(), category, summary.text.trim(), content.text.trim(), published)); }, child: const Text('Simpan'))],
  );
}

class CategoryEditor extends StatefulWidget {
  final List<String> existing;
  const CategoryEditor({super.key, required this.existing});
  @override
  State<CategoryEditor> createState() => _CategoryEditorState();
}
class _CategoryEditorState extends State<CategoryEditor> {
  final controller = TextEditingController();
  final form = GlobalKey<FormState>();
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(title: const Text('Tambah Kategori'), content: Form(key: form, child: TextFormField(controller: controller, decoration: const InputDecoration(labelText: 'Nama kategori'), validator: (v) {
    final name = v?.trim() ?? '';
    if (name.isEmpty) return 'Nama kategori wajib diisi.';
    if (widget.existing.any((c) => c.toLowerCase() == name.toLowerCase())) return 'Kategori sudah tersedia.';
    return null;
  })), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')), FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(context, controller.text.trim()); }, child: const Text('Simpan'))]);
}
