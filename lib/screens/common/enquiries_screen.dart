import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../models/product_model.dart';
import '../../services/enquiry_service.dart';

import 'shopping.dart';

export '../../services/enquiry_service.dart' show Inbox;

// ==========================================
// SUBMIT ENQUIRY BUTTON
// ==========================================

class SubmitEnquiryButton extends StatefulWidget {
  final ProductModel product;

  final String code;

  final int quantity;

  const SubmitEnquiryButton({
    super.key,
    required this.product,
    required this.code,
    required this.quantity,
  });

  @override
  State<SubmitEnquiryButton> createState() => _SubmitEnquiryButtonState();
}

class _SubmitEnquiryButtonState extends State<SubmitEnquiryButton> {
  bool busy = false;

  String? error;

  // ==========================================
  // SUBMIT CUSTOMER ENQUIRY
  // ==========================================

  Future<void> submit() async {
    if (busy) return;

    final p = widget.product;

    final code = widget.code;

    final qty = widget.quantity;

    String note = '';

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Enquiry'),

        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                p.name,

                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 8),

              Text('Product Code: $code'),

              Text('Quantity: $qty'),

              const SizedBox(height: 14),

              const Text(
                'Arrow and the assigned retailer can '
                'see your email and message.',
              ),

              const SizedBox(height: 14),

              TextField(
                maxLength: 500,

                maxLines: 3,

                decoration: const InputDecoration(
                  labelText: 'Message (optional)',

                  hintText: 'Please share product pricing and availability.',

                  border: OutlineInputBorder(),
                ),

                onChanged: (v) => note = v,
              ),
            ],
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
              Navigator.pop(ctx, true);
            },

            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      busy = true;
      error = null;
    });

    try {
      await EnquiryService().submit(p, code, qty, note);

      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);

      Navigator.pop(context);

      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Enquiry submitted successfully. '
            'Open Enquiries to track it.',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;

          error =
              'Could not submit. Check your connection, '
              'product availability and Firestore rules.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),

          onPressed:
              busy ||
                  !widget.product.available ||
                  widget.quantity < 1 ||
                  widget.quantity > 999
              ? null
              : submit,

          icon: busy
              ? const SizedBox(
                  height: 18,
                  width: 18,

                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_outlined),

          label: Text(busy ? 'Submitting...' : 'Submit & Track Enquiry'),
        ),

        if (widget.quantity > 999) const Text('Maximum 999 units per enquiry.'),

        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),

            child: Text(
              error!,

              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),

        const SizedBox(height: 12),
      ],
    );
  }
}

// ==========================================
// ENQUIRY MANAGEMENT SCREEN
// ==========================================

class EnquiriesScreen extends StatefulWidget {
  final Inbox inbox;

  const EnquiriesScreen({super.key, required this.inbox});

  @override
  State<EnquiriesScreen> createState() => _EnquiriesScreenState();
}

class _EnquiriesScreenState extends State<EnquiriesScreen> {
  static const green = Color(0xff526B19);

  final service = EnquiryService();

  late Stream<List<Ticket>> feed = service.watch(widget.inbox);

  bool busy = false;

  // ==========================================
  // DISPLAY MESSAGE
  // ==========================================

  void message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  // ==========================================
  // ERROR HANDLING
  // ==========================================

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;

    setState(() => busy = true);

    try {
      await action();
    } catch (e) {
      message(
        'Could not save. Check permissions '
        'and retry with the latest enquiry.',
      );
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  // ==========================================
  // ENQUIRY STATUS COLOURS
  // ==========================================

  Color statusColor(String status) {
    switch (status) {
      case 'New':
        return Colors.orange.shade800;

      case 'Assigned':
        return Colors.blue.shade700;

      case 'In progress':
        return Colors.deepPurple;

      case 'Completed':
        return Colors.green.shade700;

      default:
        return Colors.grey;
    }
  }

  // ==========================================
  // ASSIGN RETAILER
  // ==========================================

  Future<void> assign(Ticket d) async {
    final people = await service.retailers();

    if (!mounted) return;

    if (people.isEmpty) {
      message(
        'No retailers found. Add a retailer '
        'from customer and retailer management.',
      );

      return;
    }

    final id = await showDialog<String>(
      context: context,

      builder: (ctx) => SimpleDialog(
        title: const Text('Assign Retailer'),

        children: [
          for (final person in people)
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xffE8EED7),

                child: Icon(Icons.storefront, color: green),
              ),

              title: Text(person.data()['name'] as String? ?? 'Retailer'),

              subtitle: Text(person.id),

              enabled: person.id != d['retailerId'],

              trailing: person.id == d['retailerId']
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : const Icon(Icons.chevron_right),

              onTap: () {
                Navigator.pop(ctx, person.id);
              },
            ),
        ],
      ),
    );

    if (id == null || !mounted) return;

    await service.update(d, 'Assigned', d['reply'], retailerId: id);

    message('Retailer assigned successfully.');
  }

  // ==========================================
  // UPDATE ENQUIRY
  // ==========================================

  Future<void> edit(Ticket d) async {
    String status = d['status'];

    String reply = d['reply'];

    final choices = {status, 'In progress', 'Completed'};

    final ok = await showDialog<bool>(
      context: context,

      builder: (ctx) => AlertDialog(
        title: const Text('Update Enquiry'),

        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                d['product'],

                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: status,

                isExpanded: true,

                decoration: const InputDecoration(
                  labelText: 'Enquiry Status',
                  border: OutlineInputBorder(),
                ),

                items: [
                  for (final s in choices)
                    DropdownMenuItem(value: s, child: Text(s)),
                ],

                onChanged: (s) {
                  if (s != null) {
                    status = s;
                  }
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                initialValue: reply,

                maxLines: 3,

                maxLength: 500,

                decoration: const InputDecoration(
                  labelText: 'Reply visible to customer',

                  border: OutlineInputBorder(),
                ),

                onChanged: (v) => reply = v,
              ),

              const SizedBox(height: 8),

              const Text(
                'Completing an enquiry prevents further '
                'replies and new quotations. '
                'Existing orders can still be tracked.',

                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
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
              Navigator.pop(ctx, true);
            },

            child: const Text('Save Changes'),
          ),
        ],
      ),
    );

    if (!mounted || ok != true) return;

    await service.update(d, status, reply);

    message('Enquiry updated successfully.');
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final title = switch (widget.inbox) {
      Inbox.customer => 'My Enquiries & Orders',

      Inbox.owner => 'Enquiries & Orders',

      Inbox.retailer => 'Assigned Enquiries',
    };

    return DefaultTabController(
      length: 3,

      child: Scaffold(
        backgroundColor: const Color(0xffF8F9F5),

        appBar: AppBar(
          backgroundColor: Colors.white,

          title: Text(
            title,

            style: const TextStyle(fontWeight: FontWeight.bold),
          ),

          automaticallyImplyLeading: widget.inbox != Inbox.retailer,

          bottom: const TabBar(
            labelColor: green,

            indicatorColor: green,

            tabs: [
              Tab(text: 'All'),

              Tab(text: 'Open'),

              Tab(text: 'Completed'),
            ],
          ),
        ),

        body: StreamBuilder<List<Ticket>>(
          stream: feed,

          builder: (context, snapshot) {
            // Error handling
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 54,
                      color: Colors.red,
                    ),

                    const SizedBox(height: 12),

                    const Text('Unable to load enquiries.'),

                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          feed = service.watch(widget.inbox);
                        });
                      },

                      icon: const Icon(Icons.refresh),

                      label: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            // Loading
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final all = snapshot.data!;

            final open = all.where((d) => d['status'] != 'Completed').toList();

            final completed = all
                .where((d) => d['status'] == 'Completed')
                .toList();

            return Column(
              children: [
                if (busy) const LinearProgressIndicator(),

                // Enquiry summary
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),

                  child: Wrap(
                    spacing: 10,
                    runSpacing: 6,

                    children: [
                      Chip(
                        avatar: const Icon(Icons.inbox_outlined, size: 18),

                        label: Text('Total: ${all.length}'),
                      ),

                      Chip(
                        avatar: const Icon(
                          Icons.schedule,
                          color: Colors.orange,
                          size: 18,
                        ),

                        label: Text('Open: ${open.length}'),
                      ),

                      Chip(
                        avatar: const Icon(
                          Icons.check_circle_outline,
                          color: Colors.green,
                          size: 18,
                        ),

                        label: Text('Completed: ${completed.length}'),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: TabBarView(
                    children: [listing(all), listing(open), listing(completed)],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // ENQUIRY LIST
  // ==========================================

  Widget listing(List<Ticket> docs) {
    if (docs.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Icon(Icons.inbox_outlined, size: 70, color: Colors.grey),

            SizedBox(height: 14),

            Text(
              'No enquiries here yet.',

              style: TextStyle(fontSize: 17, color: Colors.black54),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(14),

      itemCount: docs.length,

      itemBuilder: (context, i) {
        final d = docs[i];

        final date = (d['createdAt'] as Timestamp?)?.toDate();

        final staff = widget.inbox != Inbox.customer;

        final owner = widget.inbox == Inbox.owner;

        final done = d['status'] == 'Completed';

        final status = d['status'] as String;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),

            child: Card(
              color: Colors.white,

              elevation: 1,

              margin: const EdgeInsets.only(bottom: 16),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),

              child: Padding(
                padding: const EdgeInsets.all(18),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    // Product details
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xffE8EED7),

                          child: Icon(Icons.inventory_2_outlined, color: green),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                d['product'],

                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text("Code: ${d['code']}"),

                              Text("Quantity: ${d['quantity']}"),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Enquiry date
                    if (date != null)
                      Text(
                        DateFormat('dd MMM yyyy, h:mm a').format(date),

                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),

                    const SizedBox(height: 10),

                    // Enquiry status
                    Align(
                      alignment: Alignment.centerLeft,

                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),

                        decoration: BoxDecoration(
                          color: statusColor(status).withAlpha(25),

                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: Text(
                          'Enquiry: $status',

                          style: TextStyle(
                            color: statusColor(status),

                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Customer email
                    if (staff) SelectableText("Customer: ${d['email']}"),

                    // Assigned retailer
                    if (owner && d['retailerId'] != '')
                      SelectableText("Retailer UID: ${d['retailerId']}"),

                    // Customer message
                    if (d['message'] != '') ...[
                      const SizedBox(height: 12),

                      const Text(
                        'Customer Message',

                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 4),

                      Text(d['message']),
                    ],

                    // Staff reply
                    if (d['reply'] != '') ...[
                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.all(14),

                        decoration: BoxDecoration(
                          color: const Color(0xffF1F5E7),

                          borderRadius: BorderRadius.circular(12),
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Text(
                              'Arrow Reply',

                              style: TextStyle(
                                color: green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(d['reply']),
                          ],
                        ),
                      ),
                    ],

                    // ==================================
                    // QUOTATION AND ORDER MANAGEMENT
                    // ==================================
                    if (widget.inbox != Inbox.retailer)
                      OrderPanel(key: ValueKey(d.id), enquiry: d, owner: owner),

                    const SizedBox(height: 10),

                    // ==================================
                    // OWNER AND RETAILER ACTIONS
                    // ==================================
                    if (staff && !done) ...[
                      const Divider(),

                      const SizedBox(height: 8),

                      Wrap(
                        spacing: 10,
                        runSpacing: 10,

                        children: [
                          // Owner assigns retailer
                          if (owner)
                            OutlinedButton.icon(
                              onPressed: busy
                                  ? null
                                  : () => run(() => assign(d)),

                              icon: const Icon(Icons.person_add_alt),

                              label: Text(
                                d['retailerId'] == ''
                                    ? 'Assign Retailer'
                                    : 'Reassign Retailer',
                              ),
                            ),

                          // Update enquiry
                          FilledButton.icon(
                            onPressed: busy ? null : () => run(() => edit(d)),

                            icon: const Icon(Icons.edit_outlined),

                            label: const Text('Update Enquiry'),
                          ),
                        ],
                      ),
                    ],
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
