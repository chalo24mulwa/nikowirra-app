import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../../shared/widgets/wirra_card.dart';
import 'models.dart';
import 'professions_screen.dart';

/// Second level of the services drill-down: the subcategories of one
/// [mainCategory]. Tapping one opens [ProfessionsScreen].
class SubcategoriesScreen extends StatelessWidget {
  final TaxonomyMainCategory mainCategory;
  const SubcategoriesScreen({super.key, required this.mainCategory});

  @override
  Widget build(BuildContext context) {
    final subcategories = mainCategory.subcategories;
    return Scaffold(
      appBar: WirraAppBar(title: mainCategory.name),
      body: subcategories.isEmpty
          ? const Center(child: Text('No subcategories yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: subcategories.length,
              itemBuilder: (context, index) {
                final subcategory = subcategories[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: WirraCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ProfessionsScreen(subcategory: subcategory)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(subcategory.name, style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 2),
                              Text(
                                '${subcategory.professions.length} profession${subcategory.professions.length == 1 ? '' : 's'}',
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
    );
  }
}
