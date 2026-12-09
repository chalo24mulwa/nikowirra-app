import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/api_exception.dart';
import '../../shared/widgets/load_error_view.dart';
import 'hiring_repository.dart';
import 'models.dart';

class HiringInvitationsScreen extends StatefulWidget {
  const HiringInvitationsScreen({super.key});

  @override
  State<HiringInvitationsScreen> createState() => HiringInvitationsScreenState();
}

class HiringInvitationsScreenState extends State<HiringInvitationsScreen> {
  List<HiringInvitation> _invitations = [];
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
      final invitations = await HiringRepository.instance.invitations();
      if (!mounted) return;
      setState(() {
        _invitations = invitations;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  Future<void> _respond(HiringInvitation invite, bool accept) async {
    try {
      await HiringRepository.instance.respond(invite.recipientId, accept: accept);
      await refresh();
    } on DioException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ApiException.fromDioError(e).message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError) return LoadErrorView(onRetry: refresh);
    if (_invitations.isEmpty) {
      return RefreshIndicator(
        onRefresh: refresh,
        child: ListView(children: const [SizedBox(height: 120), Center(child: Text('No hiring invitations yet.'))]),
      );
    }
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _invitations.length,
        itemBuilder: (context, index) {
          final i = _invitations[index];
          final isPending = i.status == 'PENDING' || i.status == 'VIEWED';
          final isOpen = i.hiringRequestStatus == 'SENT';
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(i.jobTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${i.employerName} • ${i.workLocationCounty}'),
                  const SizedBox(height: 8),
                  Text(i.jobDescription),
                  const SizedBox(height: 8),
                  Text('Pay: ${i.salaryOrPayment}'),
                  const SizedBox(height: 12),
                  if (isPending && isOpen)
                    Row(
                      children: [
                        Expanded(child: OutlinedButton(onPressed: () => _respond(i, false), child: const Text('Decline'))),
                        const SizedBox(width: 12),
                        Expanded(child: ElevatedButton(onPressed: () => _respond(i, true), child: const Text('Accept'))),
                      ],
                    )
                  else
                    Text(isOpen ? i.status : i.hiringRequestStatus, style: const TextStyle(fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
