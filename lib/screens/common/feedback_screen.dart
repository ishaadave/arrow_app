import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

typedef _Data = Map<String, dynamic>;

// ==========================================
// CUSTOMER FEEDBACK SCREEN
// ==========================================

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  // Comment controller

  final comment = TextEditingController();

  // Current Firebase user

  final user = FirebaseAuth.instance.currentUser;

  // Feedback document

  late final doc = FirebaseFirestore.instance
      .collection('feedback')
      .doc(user!.uid);

  // State variables

  String topic = 'Products';

  int rating = 3;

  bool exists = false;

  bool busy = false;

  late Future<void> loading = load();

  // ==========================================
  // LOAD EXISTING FEEDBACK
  // ==========================================

  Future<void> load() async {
    if (user == null) {
      throw StateError('Sign in first');
    }

    final data = (await doc.get(
      const GetOptions(source: Source.server),
    )).data();

    if (!mounted || data == null) {
      return;
    }

    exists = true;

    topic = data['topic'];

    rating = data['rating'];

    comment.text = data['comment'];
  }

  @override
  void dispose() {
    comment.dispose();

    super.dispose();
  }

  // ==========================================
  // SAVE, UPDATE AND DELETE FEEDBACK
  // ==========================================

  Future<void> save({bool remove = false}) async {
    if (busy) return;

    // Delete confirmation

    if (remove) {
      final yes = await showDialog<bool>(
        context: context,

        builder: (ctx) => AlertDialog(
          title: const Text('Delete your feedback?'),

          content: const Text('Your rating and comment will be removed.'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx, false);
              },

              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(ctx, true);
              },

              child: const Text('Delete'),
            ),
          ],
        ),
      );

      if (!mounted || yes != true) {
        return;
      }
    }

    setState(() {
      busy = true;
    });

    try {
      // Delete feedback

      if (remove) {
        await doc.delete();
      }
      // Create or update feedback
      else {
        await doc.set({
          'topic': topic,
          'rating': rating,
          'comment': comment.text.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      // Success message

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            remove ? 'Feedback deleted.' : 'Thank you for your feedback!',
          ),
        ),
      );

      Navigator.pop(context);
    }
    // Firebase error handling
    on FirebaseException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not save changes (${e.code}). '
            'Please retry.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  // ==========================================
  // CUSTOMER FEEDBACK UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My feedback')),

      body: FutureBuilder<void>(
        future: loading,

        builder: (context, snap) {
          // Error handling

          if (snap.hasError) {
            return Center(
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    loading = load();
                  });
                },

                child: const Text('Could not load feedback. Retry'),
              ),
            );
          }

          // Loading indicator

          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),

              child: ListView(
                padding: const EdgeInsets.all(22),

                children: [
                  // Heading
                  Text(
                    'How was your experience?',

                    style: Theme.of(context).textTheme.headlineSmall,
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Choose one topic. You can update '
                    'your rating at any time.',
                  ),

                  // ==================================
                  // RADIO BUTTONS
                  // ==================================
                  RadioGroup<String>(
                    groupValue: topic,

                    onChanged: (value) {
                      if (!busy && value != null) {
                        setState(() {
                          topic = value;
                        });
                      }
                    },

                    child: Wrap(
                      children: [
                        for (final item in ['Products', 'Service', 'App'])
                          Row(
                            mainAxisSize: MainAxisSize.min,

                            children: [
                              Radio<String>(value: item),

                              Text(item),
                            ],
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Rating value
                  Center(
                    child: Text(
                      '$rating out of 5',

                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),

                  // ==================================
                  // CLICKABLE STAR RATING
                  // ==================================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      for (final i in const [1, 2, 3, 4, 5])
                        IconButton(
                          tooltip: 'Rate $i out of 5',

                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 48,
                          ),

                          icon: Icon(
                            i <= rating ? Icons.star : Icons.star_border,

                            color: Colors.amber.shade800,
                          ),

                          onPressed: busy
                              ? null
                              : () {
                                  setState(() {
                                    rating = i;
                                  });
                                },
                        ),
                    ],
                  ),

                  // ==================================
                  // RATING SLIDER
                  // ==================================
                  Slider(
                    min: 1,

                    max: 5,

                    divisions: 4,

                    value: rating.toDouble(),

                    label: '$rating',

                    onChanged: busy
                        ? null
                        : (v) {
                            setState(() {
                              rating = v.round();
                            });
                          },
                  ),

                  const SizedBox(height: 16),

                  // ==================================
                  // FEEDBACK COMMENT
                  // ==================================
                  TextField(
                    controller: comment,

                    enabled: !busy,

                    maxLength: 500,

                    maxLines: 4,

                    decoration: const InputDecoration(
                      labelText: 'Comment (optional)',

                      hintText:
                          'What worked well? '
                          'What could we improve?',
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ==================================
                  // SUBMIT AND UPDATE BUTTONS
                  // ==================================
                  if (busy)
                    const LinearProgressIndicator()
                  else ...[
                    ElevatedButton(
                      onPressed: () => save(),

                      child: Text(
                        exists ? 'Update feedback' : 'Submit feedback',
                      ),
                    ),

                    // Delete button for existing feedback
                    if (exists)
                      TextButton(
                        onPressed: () {
                          save(remove: true);
                        },

                        child: const Text('Delete feedback'),
                      ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// OWNER FEEDBACK SCREEN
// ==========================================

class OwnerFeedbackScreen extends StatefulWidget {
  const OwnerFeedbackScreen({super.key});

  @override
  State<OwnerFeedbackScreen> createState() => _OwnerFeedbackScreenState();
}

class _OwnerFeedbackScreenState extends State<OwnerFeedbackScreen> {
  // Real-time feedback stream

  final feed = FirebaseFirestore.instance
      .collection('feedback')
      .orderBy('updatedAt', descending: true)
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customer feedback')),

      body: StreamBuilder<QuerySnapshot<_Data>>(
        stream: feed,

        builder: (context, snap) {
          // Error handling

          if (snap.hasError) {
            return const Center(
              child: Text(
                'Unable to load feedback. '
                'Check owner access.',
              ),
            );
          }

          // Loading indicator

          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data!.docs;

          // Empty screen

          if (docs.isEmpty) {
            return const Center(child: Text('No feedback yet.'));
          }

          // ==================================
          // CALCULATE AVERAGE RATING
          // ==================================

          final total = docs.fold<int>(
            0,
            (points, d) => points + (d['rating'] as int),
          );

          final average = (total / docs.length).toStringAsFixed(1);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),

              child: ListView.builder(
                padding: const EdgeInsets.all(16),

                itemCount: docs.length + 1,

                itemBuilder: (context, i) {
                  // Average rating card

                  if (i == 0) {
                    return Card(
                      color: const Color(0xFF405619),

                      child: ListTile(
                        leading: const Icon(Icons.star, color: Colors.amber),

                        title: Text(
                          'Average rating: $average / 5',

                          style: const TextStyle(color: Colors.white),
                        ),

                        subtitle: Text(
                          'Responses: ${docs.length}',

                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  }

                  // Individual feedback

                  final d = docs[i - 1].data();

                  final text = d['comment'] as String;

                  final date = (d['updatedAt'] as Timestamp).toDate().toLocal();

                  return Card(
                    color: Colors.white,

                    child: ListTile(
                      // Category and rating
                      title: Text(
                        "${d['topic']} • "
                        "${d['rating']} / 5",
                      ),

                      // Date and comment
                      subtitle: Text(
                        '${MaterialLocalizations.of(context).formatMediumDate(date)}\n'
                        '${text.isEmpty ? "No comment" : text}',
                      ),

                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
