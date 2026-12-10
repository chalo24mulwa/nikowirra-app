import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import '../../shared/widgets/wirra_status_pill.dart';
import 'agency_repository.dart';
import 'models.dart';
import 'worker_form_screen.dart';

/// Lists the agency's worker roster, with entry points to add a new worker
/// or edit/toggle an existing one. See POST/GET /api/agency/workers.
class WorkersScreen extends StatefulWidget {
  const WorkersScreen({super.key});

  @override
  State<WorkersScreen> createState() => _WorkersScreenState();
}

class _WorkersScreenState extends State<WorkersScreen> {
  List<AgencyWorker> _workers = [];
  bool _loading = true;
  bool _loadError = false;
  final Set<String> _togglingIds = {};

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loadError = false);
    try {
      final workers = await AgencyRepository.instance.workers();
      if (!mounted) return;
      setState(() {
        _workers = workers;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  Future<void> _toggleOnline(AgencyWorker worker) async {
    setState(() => _togglingIds.add(worker.id));
    try {
      final isOnline = await AgencyRepository.instance.setWorkerOnline(worker.id, !worker.isOnline);
      if (!mounted) return;
      final index = _workers.indexWhere((w) => w.id == worker.id);
      if (index != -1) {
        setState(() {
          _workers[index] = AgencyWorker(
            id: worker.id,
            name: worker.name,
            email: worker.email,
            phone: worker.phone,
            bio: worker.bio,
            county: worker.county,
            town: worker.town,
            countyId: worker.countyId,
            constituencyId: worker.constituencyId,
            townId: worker.townId,
            experienceYears: worker.experienceYears,
            availabilityType: worker.availabilityType,
            isOnline: isOnline,
            verified: worker.verified,
            categories: worker.categories,
            specializations: worker.specializations,
            createdAt: worker.createdAt,
          );
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't update that worker's status. Try again.")),
      );
    } finally {
      if (mounted) setState(() => _togglingIds.remove(worker.id));
    }
  }

  Future<void> _openAdd() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const WorkerFormScreen()),
    );
    if (created == true) _refresh();
  }

  Future<void> _openEdit(AgencyWorker worker) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => WorkerFormScreen(worker: worker)),
    );
    if (updated == true) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WirraAppBar(
        title: 'Your workers',
        actions: [
          IconButton(onPressed: _openAdd, icon: const Icon(LucideIcons.userPlus), tooltip: 'Add worker'),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError) return LoadErrorView(onRetry: _refresh);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: _workers.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 60),
                WirraCard(
                  dashed: true,
                  child: Column(
                    children: [
                      Icon(LucideIcons.users, size: 36, color: WirraColors.navyAlpha(0.3)),
                      const SizedBox(height: 12),
                      const Text('No workers yet', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(
                        'Add the people you employ so they can receive and quote on jobs through WIRRA.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: WirraColors.navyAlpha(0.6), fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      WirraButton(label: 'Add your first worker', icon: LucideIcons.userPlus, onPressed: _openAdd),
                    ],
                  ),
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _workers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final worker = _workers[index];
                final toggling = _togglingIds.contains(worker.id);
                return WirraCard(
                  onTap: () => _openEdit(worker),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              worker.name.isEmpty ? worker.email : worker.name,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                          ),
                          WirraStatusPill(isOnline: worker.isOnline),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [worker.county, if (worker.town != null && worker.town!.isNotEmpty) worker.town].join(', '),
                        style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.6)),
                      ),
                      if (worker.categories.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: worker.categories.map((c) => WirraTagChip(label: c.name)).toList(),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(worker.phone ?? worker.email, style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5))),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(worker.isOnline ? 'Online' : 'Offline', style: const TextStyle(fontSize: 12)),
                              const SizedBox(width: 4),
                              toggling
                                  ? const SizedBox(
                                      width: 32,
                                      height: 20,
                                      child: Center(child: SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))),
                                    )
                                  : Switch(
                                      value: worker.isOnline,
                                      onChanged: (_) => _toggleOnline(worker),
                                    ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
