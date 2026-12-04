import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'artikel_service.dart';
import 'data_artikel.dart';

class ArtikelFeed extends StatefulWidget {
  final Widget Function(BuildContext, List<Artikel>) builder;
  const ArtikelFeed({super.key, required this.builder});

  @override
  State<ArtikelFeed> createState() => _ArtikelFeedState();
}

class _ArtikelFeedState extends State<ArtikelFeed> {
  late final Stream<User?> _auth = FirebaseAuth.instance.authStateChanges();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _auth,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _FeedMessage('Tidak dapat memeriksa sesi.');
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _FeedLoading();
        }
        final user = snapshot.data;
        if (user == null) {
          return const _FeedMessage('Silakan masuk untuk membaca artikel.');
        }
        return _PublishedFeed(key: ValueKey(user.uid), builder: widget.builder);
      },
    );
  }
}

class _PublishedFeed extends StatefulWidget {
  final Widget Function(BuildContext, List<Artikel>) builder;
  const _PublishedFeed({super.key, required this.builder});

  @override
  State<_PublishedFeed> createState() => _PublishedFeedState();
}

class _PublishedFeedState extends State<_PublishedFeed> {
  late Stream<List<Artikel>> _stream = ArtikelService.watchPublished();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Artikel>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Artikel gagal dimuat. Periksa koneksi, izin Firestore, atau format artikel.',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _stream = ArtikelService.watchPublished();
                  }),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }
        if (!snapshot.hasData) return const _FeedLoading();
        return widget.builder(context, snapshot.data!);
      },
    );
  }
}

class _FeedLoading extends StatelessWidget {
  const _FeedLoading();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: CircularProgressIndicator(),
    ),
  );
}

class _FeedMessage extends StatelessWidget {
  final String message;
  const _FeedMessage(this.message);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Text(message, textAlign: TextAlign.center),
  );
}
