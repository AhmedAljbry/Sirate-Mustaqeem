import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/localization/localized_text.dart';
import '../data/tasbih_session_repository.dart';

class TasbihHistoryScreen extends StatefulWidget {
  const TasbihHistoryScreen({required this.database});

  final Database database;

  @override
  State<TasbihHistoryScreen> createState() => _TasbihHistoryScreenState();
}

class _TasbihHistoryScreenState extends State<TasbihHistoryScreen> {
  late Future<TasbihHistoryData> _history;

  @override
  void initState() {
    super.initState();
    _history = TasbihSessionRepository(widget.database).loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Tasbih history')),
      body: SafeArea(
        child: FutureBuilder<TasbihHistoryData>(
          future: _history,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: LocalizedText('Tasbih history could not be loaded.'),
              );
            }
            final data = snapshot.data!;
            if (data.recentSessions.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: LocalizedText('No Tasbih sessions recorded yet.'),
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SummaryCard(title: 'Today', summary: data.today),
                const SizedBox(height: 12),
                _SummaryCard(title: 'This month', summary: data.thisMonth),
                const SizedBox(height: 24),
                const LocalizedText(
                  'Recent sessions',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                for (final session in data.recentSessions)
                  _SessionTile(session: session),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.summary});

  final String title;
  final TasbihSessionSummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LocalizedText(title, style: textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _Metric(label: 'Sessions', value: summary.sessions),
                _Metric(label: 'Repetitions', value: summary.repetitions),
                _Metric(
                  label: 'Completed sessions',
                  value: summary.completedSessions,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LocalizedText(label, style: Theme.of(context).textTheme.bodySmall),
      Text('$value', style: Theme.of(context).textTheme.titleLarge),
    ],
  );
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});

  final Map<String, Object?> session;

  @override
  Widget build(BuildContext context) {
    final start = DateTime.tryParse(session['started_at']?.toString() ?? '');
    final dateText = start == null
        ? session['local_date']?.toString() ?? ''
        : '${MaterialLocalizations.of(context).formatMediumDate(start.toLocal())} · '
              '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(start.toLocal()))}';
    final count = session['count'] ?? 0;
    final target = session['target_count'] ?? 0;
    final status = switch (session['status']) {
      'completed' => 'Target completed',
      'partial' => 'Partial session',
      'reset' => 'Reset session',
      'interrupted' => 'Interrupted session',
      _ => 'In progress',
    };
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      leading: Icon(
        session['status'] == 'completed' ? Icons.check_circle : Icons.history,
        color: Theme.of(context).primaryColor,
      ),
      title: Text(session['tasbih_name']?.toString() ?? ''),
      subtitle: Text('$count / $target · $dateText'),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 116),
        child: LocalizedText(
          status,
          textAlign: TextAlign.end,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}
