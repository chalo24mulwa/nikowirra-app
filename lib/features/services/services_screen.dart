import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../../shared/widgets/wirra_card.dart';
import 'models.dart';
import 'services_repository.dart';
import 'subcategories_screen.dart';

/// Entry point for the services directory browser, mirroring the website's
/// /services pages: MainCategory -> Subcategory -> Profession, with a
/// "View professionals" action per profession (see SubcategoriesScreen and
/// ProfessionsScreen for the deeper levels).
class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  List<TaxonomyMainCategory> _mainCategories = [];
  bool _loading = true;
  bool _loadError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = false;
    });
    try {
      final tree = await ServicesRepository.instance.getTaxonomyTree();
      if (!mounted) return;
      setState(() {
        _mainCategories = tree;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const WirraAppBar(title: 'Services'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError
              ? LoadErrorView(onRetry: _load)
              : _mainCategories.isEmpty
                  ? const Center(child: Text('No service categories yet.'))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _mainCategories.length,
                        itemBuilder: (context, index) {
                          final category = _mainCategories[index];
                          final professionCount = category.subcategories.fold<int>(0, (n, s) => n + s.professions.length);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: WirraCard(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => SubcategoriesScreen(mainCategory: category)),
                              ),
                              child: Row(
                                children: [
                                  Icon(LucideIcons.briefcase, size: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(category.name, style: Theme.of(context).textTheme.titleMedium),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${category.subcategories.length} subcategor${category.subcategories.length == 1 ? 'y' : 'ies'} · $professionCount profession${professionCount == 1 ? '' : 's'}',
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(LucideIcons.chevronRight, size: 18),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
