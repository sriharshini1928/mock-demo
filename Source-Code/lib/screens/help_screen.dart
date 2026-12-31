import 'package:material_ui/material_ui.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const List<({String q, String a})> _faqs = [
    (
      q: 'How do I post a service request?',
      a: 'Open the Create tab, choose one of the 9 categories, fill in title, description, location, priority, and tap Post request.',
    ),
    (
      q: 'Why can’t I join my own request?',
      a: 'Servixa enforces a no-self-join rule so participation counts reflect real volunteers and providers.',
    ),
    (
      q: 'What does the status lifecycle mean?',
      a: 'Requests follow Open → In Progress → Resolved (or Cancelled). Resolved and Cancelled requests are permanently locked with an audit timeline.',
    ),
    (
      q: 'Does Servixa work offline?',
      a: 'Yes. All accounts, password hashes (salted SHA-256), requests, comments, and notifications are persisted locally on your device.',
    ),
    (
      q: 'How do I report inappropriate or misleading posts?',
      a: 'Open any request detail screen and tap the flag icon in the top bar to submit a report for moderator review.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Help & FAQ')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Need quick help?',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Browse common answers about posting, volunteering, status tracking, and offline safety.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ..._faqs.map(
            (faq) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ExpansionTile(
                  title: Text(
                    faq.q,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        faq.a,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Card(
            child: ListTile(
              leading: Icon(Icons.support_agent_outlined),
              title: Text('Community desk'),
              subtitle: Text('support@servixa.local · Offline demo help channel'),
            ),
          ),
        ],
      ),
    );
  }
}
