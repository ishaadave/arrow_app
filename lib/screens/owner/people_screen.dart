import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/firestore_service.dart';
import '../common/enquiries_screen.dart';

typedef _Doc = QueryDocumentSnapshot<Map<String, dynamic>>;

// ==========================================
// DISPLAY OWNER NAME
// ==========================================

class OwnerName extends StatelessWidget {
  final TextStyle? style;

  const OwnerName({super.key, this.style});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirestoreService().watchProfile(),

      builder: (context, snap) {
        return Text(
          snap.data?.name ?? 'Arrow Owner',

          style: style,

          maxLines: 1,

          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}

// ==========================================
// CUSTOMER AND RETAILER MANAGEMENT
// ==========================================

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  final db = FirebaseFirestore.instance;

  final me = FirebaseAuth.instance.currentUser!;

  // Firestore Streams
  late final users = db.collection('users').snapshots();

  late final staff = db.collection('staff').snapshots();

  String search = '';

  bool busy = false;

  // Display Messages
  void notify(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  // ==========================================
  // NAME INPUT DIALOG
  // ==========================================

  Future<String?> ask(String title, String initial, String help) {
    var value = initial;

    final key = GlobalKey<FormState>();

    return showDialog<String>(
      context: context,

      builder: (ctx) => AlertDialog(
        title: Text(title),

        content: SingleChildScrollView(
          child: Form(
            key: key,

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Text(help),

                const SizedBox(height: 16),

                TextFormField(
                  initialValue: initial,

                  maxLength: 100,

                  decoration: const InputDecoration(labelText: 'Display name'),

                  onChanged: (v) {
                    value = v;
                  },

                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) {
                      return 'Enter a name';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
            },

            child: const Text('Cancel'),
          ),

          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                Navigator.pop(ctx, value.trim());
              }
            },

            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DATABASE OPERATION HANDLER
  // ==========================================

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;

    setState(() {
      busy = true;
    });

    try {
      await action();
    } on FirebaseException catch (e) {
      notify(
        'Firestore: ${e.code}. '
        'Check your permissions and connection.',
      );
    } catch (e) {
      notify(
        'The account changed. '
        'Reopen this screen and try again.',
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
  // EDIT OWNER NAME
  // ==========================================

  Future<void> renameOwner(_Doc? profile) async {
    final name = await ask(
      'My owner name',

      profile?.data()['name'] ?? 'Arrow Owner',

      me.email ?? me.uid,
    );

    if (name == null || !mounted) return;

    if (FirebaseAuth.instance.currentUser?.uid != me.uid) {
      return;
    }

    // Create profile if owner does not have one
    if (profile == null) {
      final created = await FirestoreService().createProfile(
        name: name,
        phone: '',
      );

      if (!created) {
        throw StateError('Profile already exists');
      }
    } else {
      await profile.reference.update({'name': name});
    }

    notify('Owner name saved.');
  }

  // ==========================================
  // GRANT RETAILER ACCESS OR EDIT LABEL
  // ==========================================

  Future<void> retailer(
    String uid,
    String label,
    String identity,
    bool grant,
  ) async {
    final name = await ask(
      grant ? 'Grant retailer access?' : 'Rename retailer label',

      label,

      '$identity\nUID: $uid\n\n'
      'This label appears in Assign retailer. '
      'Retailers can read customer emails and '
      'reply to their assigned enquiries.',
    );

    if (name == null || !mounted) return;

    final ref = db.collection('staff').doc(uid);

    await db.runTransaction<void>((tx) async {
      final current = await tx.get(ref);

      if (grant) {
        if (current.exists) {
          throw StateError('Already staff');
        }

        tx.set(ref, {'role': 'retailer', 'name': name});
      } else {
        if (current.data()?['role'] != 'retailer') {
          throw StateError('Role changed');
        }

        tx.update(ref, {'name': name});
      }
    });

    notify(
      grant
          ? 'Retailer access granted. Sign in again.'
          : 'Retailer label saved.',
    );
  }

  // ==========================================
  // REMOVE RETAILER PRIVILEGES
  // ==========================================

  Future<void> revoke(_Doc member, String identity) async {
    final result = await showDialog<bool>(
      context: context,

      builder: (ctx) => AlertDialog(
        title: const Text('Remove retailer access?'),

        content: Text(
          '$identity\n\n'
          'This keeps the account and profile. '
          'Existing enquiries stay assigned until '
          'you reassign them.',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
            },

            child: const Text('Cancel'),
          ),

          FilledButton(
            onPressed: () {
              Navigator.pop(ctx, true);
            },

            child: const Text('Remove access'),
          ),
        ],
      ),
    );

    if (result != true || !mounted) return;

    await member.reference.delete();

    notify(
      'Retailer access removed. '
      'Sign in again as a customer.',
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,

      child: Scaffold(
        appBar: AppBar(
          title: const Text('People'),

          bottom: const TabBar(
            tabs: [
              Tab(text: 'Customers'),

              Tab(text: 'Retailers'),

              Tab(text: 'Owners'),
            ],
          ),
        ),

        body: StreamBuilder(
          stream: staff,

          builder: (context, roles) {
            if (roles.hasError) {
              return const Center(
                child: Text('Cannot read staff. Check owner access.'),
              );
            }

            if (!roles.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final members = {for (final d in roles.data!.docs) d.id: d};

            return StreamBuilder(
              stream: users,

              builder: (context, people) {
                if (people.hasError) {
                  return const Center(child: Text('Cannot read profiles.'));
                }

                if (!people.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final profiles = {for (final d in people.data!.docs) d.id: d};

                final ids = {...profiles.keys, ...members.keys};

                return Column(
                  children: [
                    // Search Field
                    Padding(
                      padding: const EdgeInsets.all(14),

                      child: TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),

                          hintText: 'Search name, email or UID',
                        ),

                        onChanged: (v) {
                          setState(() {
                            search = v.trim().toLowerCase();
                          });
                        },
                      ),
                    ),

                    // Enquiry Assignment
                    TextButton.icon(
                      icon: const Icon(Icons.assignment_ind_outlined),

                      label: const Text('Assign or reassign enquiries'),

                      onPressed: busy
                          ? null
                          : () {
                              Navigator.push(
                                context,

                                MaterialPageRoute(
                                  builder: (_) =>
                                      const EnquiriesScreen(inbox: Inbox.owner),
                                ),
                              );
                            },
                    ),

                    if (busy) const LinearProgressIndicator(),

                    // Three Tabs
                    Expanded(
                      child: TabBarView(
                        children: [
                          for (final role in ['customer', 'retailer', 'owner'])
                            directory(role, ids, profiles, members),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // USER DIRECTORY
  // ==========================================

  Widget directory(
    String role,
    Set<String> ids,
    Map<String, _Doc> profiles,
    Map<String, _Doc> members,
  ) {
    // Search and filter users
    final matches = ids.where((uid) {
      final p = profiles[uid]?.data();

      final s = members[uid]?.data();

      final actual = s == null ? 'customer' : s['role'];

      final text = [
        uid,

        p?['name'],

        p?['email'],

        s?['name'],

        p?['phone'],

        if (uid == me.uid) me.email,
      ].join(' ').toLowerCase();

      return actual == role && text.contains(search);
    }).toList();

    // Empty State
    if (matches.isEmpty) {
      return const Center(child: Text('No matching accounts.'));
    }

    // Registered Account List
    return ListView.builder(
      padding: const EdgeInsets.all(14),

      itemCount: matches.length,

      itemBuilder: (context, i) {
        final uid = matches[i];

        final p = profiles[uid]?.data();

        final member = members[uid];

        final String name = p?['name'] ?? 'No profile yet';

        final String email =
            p?['email'] ?? (uid == me.uid ? me.email : null) ?? '';

        final String label = member?.data()['name'] ?? name;

        final identity = '$name · $email';

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),

            child: Card(
              color: Colors.white,

              margin: const EdgeInsets.only(bottom: 12),

              child: Padding(
                padding: const EdgeInsets.all(18),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    // Account Name
                    Text(
                      uid == me.uid ? '$name (you)' : name,

                      style: Theme.of(context).textTheme.titleLarge,
                    ),

                    // Email
                    if (email.isNotEmpty) SelectableText(email),

                    // Mobile Number
                    if ((p?['phone'] ?? '') != '') SelectableText(p!['phone']),

                    // Firebase UID
                    SelectableText('UID: $uid'),

                    // Retailer Assignment Label
                    if (role == 'retailer') Text('Assignment label: $label'),

                    // Action Buttons
                    Wrap(
                      spacing: 8,

                      children: [
                        // Owner Name Editing
                        if (role == 'owner' && uid == me.uid)
                          FilledButton(
                            onPressed: busy
                                ? null
                                : () => run(() => renameOwner(profiles[uid])),

                            child: const Text('Edit my name'),
                          ),

                        // Convert Customer to Retailer
                        if (role == 'customer' && uid != me.uid)
                          FilledButton(
                            onPressed: busy
                                ? null
                                : () => run(
                                    () => retailer(uid, name, identity, true),
                                  ),

                            child: const Text('Make retailer'),
                          ),

                        // Retailer Management
                        if (role == 'retailer' && uid != me.uid) ...[
                          OutlinedButton(
                            onPressed: busy
                                ? null
                                : () => run(
                                    () => retailer(uid, label, identity, false),
                                  ),

                            child: const Text('Edit label'),
                          ),

                          TextButton(
                            onPressed: busy
                                ? null
                                : () => run(
                                    () => revoke(member!, '$identity\n$uid'),
                                  ),

                            child: const Text('Remove access'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
