import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../search/widgets/professional_result_tile.dart';
import 'models.dart';
import 'saved_professionals_repository.dart';

/// Customer-only bookmarked-professionals list — mirrors the website's
/// SavedProfessionalsList.tsx. Reuses [ProfessionalResultTile] (same tile
/// used by the "Find Professionals" results and locations browser) and
/// layers an unsave action on top, so tapping the card still opens
/// ProfessionalProfileScreen exactly like everywhere else in the app.
class SavedProfessionalsScreen extends StatefulWidget {
  const SavedProfessionalsScreen({super.key});

  @override
  State<SavedProfessionalsScreen> createState() => SavedProfessionalsScreenState();
}

class SavedProfessionalsScreenState extends State<SavedProfessionalsScreen> {
  List<SavedProfessional> _saved = [];
  bool _loading = true;
  bool _loadError = false;
  String? _removingProfessionalId;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() => _loadError = false);
    try {
      final saved = await SavedProfessionalsRepository.instance.list();
      if (!mounted) return;
      setState(() {
        _saved = saved;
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

  Future<void> _unsave(SavedProfessional s) async {
    setState(() => _removingProfessionalId = s.professionalId);
    try {
      await SavedProfessionalsRepository.instance.unsave(s.professionalId);
      if (!mounted) return;
      setState(() {
        _saved.removeWhere((x) => x.professionalId == s.professionalId);
        _removingProfessionalId = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _removingProfessionalId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not remove this professional. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const WirraAppBar(title: 'Saved Professionals'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError
              ? LoadErrorView(onRetry: refresh)
              : _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_saved.isEmpty) {
      return RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          children: [
            const SizedBox(height: 120),
            Icon(LucideIcons.bookmark, size: 36, color: WirraColors.navyAlpha(0.3)),
            const SizedBox(height: 12),
            const Center(child: Text("You haven't saved any professionals yet.")),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _saved.length,
        itemBuilder: (context, index) {
          final s = _saved[index];
          final removing = _removingProfessionalId == s.professionalId;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Stack(
              children: [
                ProfessionalResultTile(result: s.professional),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    elevation: 1,
                    child: IconButton(
                      tooltip: 'Remove from saved',
                      onPressed: removing ? null : () => _unsave(s),
                      icon: removing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(LucideIcons.bookmarkMinus, size: 18, color: WirraColors.orange),
                    ),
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
