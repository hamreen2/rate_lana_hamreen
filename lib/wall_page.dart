import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';

/// Screen 2: the live results for the projector.
class WallPage extends StatelessWidget {
  const WallPage({super.key});

  @override
  Widget build(BuildContext context) {
    // stream() = SELECT * FROM person_feedback, kept up to date by Realtime.
    final stream = Supabase.instance.client
        .from('person_feedback')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .limit(200);

    // The QR code points to the Rate screen of this same site.
    final sendUrl = Uri.base.replace(fragment: '/').toString();

    return Scaffold(
      backgroundColor: const Color(0xFF14213D),
      body: SafeArea(
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: stream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text('Could not load the results:\n${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 22)),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final rows = snapshot.data!;
            return Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(total: rows.length, sendUrl: sendUrl),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final p in people) ...[
                          Expanded(
                            child: _PersonColumn(
                              person: p,
                              rows: rows
                                  .where((r) => r['person'] == p)
                                  .toList(),
                            ),
                          ),
                          if (p != people.last) const SizedBox(width: 24),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.total, required this.sendUrl});
  final int total;
  final String sendUrl;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text('Rate Lana and Hamreen',
            style: TextStyle(
                color: Colors.white, fontSize: 48, fontWeight: FontWeight.w700)),
        const SizedBox(width: 28),
        _Pill(text: total == 1 ? '1 vote' : '$total votes'),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: QrImageView(data: sendUrl, size: 130),
        ),
        const SizedBox(width: 16),
        const Text('Scan to\nvote',
            style: TextStyle(color: Colors.white70, fontSize: 24)),
      ],
    );
  }
}

class _PersonColumn extends StatelessWidget {
  const _PersonColumn({required this.person, required this.rows});
  final String person;
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    // AVG(rating) and COUNT(*) ... WHERE person = ...
    final average = rows.isEmpty
        ? 0.0
        : rows.map((r) => r['rating'] as int).reduce((a, b) => a + b) /
            rows.length;
    final withComment = rows
        .where((r) => ((r['comment'] as String?) ?? '').trim().isNotEmpty)
        .toList();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
          color: const Color(0xFF1B2A4E),
          borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(person,
              style: const TextStyle(
                  color: Color(0xFF5FD4BE),
                  fontSize: 40,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(rows.isEmpty ? '–' : average.toStringAsFixed(1),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 72,
                      fontWeight: FontWeight.w700)),
              const SizedBox(width: 10),
              const Text('/ 5',
                  style: TextStyle(color: Colors.white54, fontSize: 28)),
              const SizedBox(width: 20),
              Expanded(
                child: Wrap(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      Icon(
                          i <= average.round() && rows.isNotEmpty
                              ? Icons.star
                              : Icons.star_border,
                          color: const Color(0xFFF2A33A),
                          size: 34),
                  ],
                ),
              ),
            ],
          ),
          Text(rows.length == 1 ? '1 vote' : '${rows.length} votes',
              style: const TextStyle(color: Colors.white70, fontSize: 24)),
          const SizedBox(height: 14),
          Expanded(
            child: withComment.isEmpty
                ? const Align(
                    alignment: Alignment.topLeft,
                    child: Text('No comments yet.',
                        style: TextStyle(color: Colors.white54, fontSize: 24)),
                  )
                : ListView.separated(
                    itemCount: withComment.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _CommentCard(row: withComment[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      decoration: BoxDecoration(
          color: const Color(0xFFF2A33A),
          borderRadius: BorderRadius.circular(999)),
      child: Text(text,
          style: const TextStyle(
              color: Color(0xFF14213D),
              fontSize: 26,
              fontWeight: FontWeight.w700)),
    );
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({required this.row});
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final name = (row['name'] as String?)?.trim();
    final rating = (row['rating'] as int?) ?? 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: const Color(0xFF22345C),
          borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  (name == null || name.isEmpty) ? 'Anonymous' : name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Color(0xFF5FD4BE),
                      fontSize: 22,
                      fontWeight: FontWeight.w700),
                ),
              ),
              for (var i = 1; i <= 5; i++)
                Icon(i <= rating ? Icons.star : Icons.star_border,
                    color: const Color(0xFFF2A33A), size: 20),
            ],
          ),
          const SizedBox(height: 6),
          Text(row['comment'] as String,
              style: const TextStyle(color: Colors.white, fontSize: 22)),
        ],
      ),
    );
  }
}
