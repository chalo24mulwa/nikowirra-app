import 'package:flutter/material.dart';
import '../../shared/widgets/load_error_view.dart';
import 'models.dart';
import 'requests_repository.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => MyRequestsScreenState();
}

class MyRequestsScreenState extends State<MyRequestsScreen> {
  List<ServiceRequest> _requests = [];
  bool _loading = true;
  bool _loadError = false;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() => _loadError = false);
    try {
      final requests = await RequestsRepository.instance.myRequests();
      if (!mounted) return;
      setState(() {
        _requests = requests;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  Future<void> _respond(Quotation q, bool accept) async {
    try {
      if (accept) {
        await RequestsRepository.instance.acceptQuotation(q.id);
      } else {
        await RequestsRepository.instance.declineQuotation(q.id);
      }
      await refresh();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Something went wrong. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError) return LoadErrorView(onRetry: refresh);
    if (_requests.isEmpty) {
      return RefreshIndicator(
        onRefresh: refresh,
        child: ListView(children: const [SizedBox(height: 120), Center(child: Text('No service requests yet.'))]),
      );
    }
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _requests.length,
        itemBuilder: (context, index) {
          final r = _requests[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              title: Text(r.categoryName ?? 'Service request'),
              subtitle: Text('${r.county} • ${r.status}'),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Align(alignment: Alignment.centerLeft, child: Text(r.description)),
                ),
                if (r.quotations.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No quotations yet.'),
                  )
                else
                  ...r.quotations.map(
                    (q) => ListTile(
                      title: Text(q.professionalName ?? 'Professional'),
                      subtitle: Text('${q.priceLabel}${q.message != null && q.message!.isNotEmpty ? '\n${q.message}' : ''}'),
                      isThreeLine: q.message != null && q.message!.isNotEmpty,
                      trailing: q.status == 'PENDING'
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: () => _respond(q, true)),
                                IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: () => _respond(q, false)),
                              ],
                            )
                          : Text(q.status),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
