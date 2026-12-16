import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../data/study_db.dart';
import '../l10n/app_localizations.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  List<Map<String, Object?>> _cards = [];
  int _i = 0;
  bool _show = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cards = await StudyDb.dueCards();
    if (!mounted) return;
    setState(() {
      _cards = cards;
      _loading = false;
    });
  }

  Future<void> _rate(int quality) async {
    final c = _cards[_i];
    await StudyDb.review(c['id'] as int, c['interval_days'] as int, quality);
    if (!mounted) return;
    setState(() {
      _show = false;
      _i++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_i >= _cards.length) {
      return Center(child: Text(l.reviewDone, textAlign: TextAlign.center));
    }

    final c = _cards[_i];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        Expanded(
          child: ListView(children: [
            Text(c['question'] as String,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SvgPicture.string(c['svg'] as String),
            if (_show) ...[
              const Divider(height: 32),
              Text(c['answer'] as String, style: const TextStyle(fontSize: 18)),
            ],
          ]),
        ),
        if (!_show)
          FilledButton(
            onPressed: () => setState(() => _show = true),
            child: Text(l.showAnswer),
          )
        else
          Row(children: [
            Expanded(
                child: OutlinedButton(
                    onPressed: () => _rate(0), child: Text(l.hard))),
            const SizedBox(width: 8),
            Expanded(
                child: OutlinedButton(
                    onPressed: () => _rate(1), child: Text(l.good))),
            const SizedBox(width: 8),
            Expanded(
                child: FilledButton(
                    onPressed: () => _rate(2), child: Text(l.easy))),
          ]),
      ]),
    );
  }
}
