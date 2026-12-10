import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import '../search/find_professionals_screen.dart';
import 'models.dart';

/// Third (leaf) level of the services drill-down: the professions of one
/// [subcategory]. Each profession shows its specializations as tags and a
/// "View professionals" action, which opens item 2's results screen
/// ([FindProfessionalsScreen]) filtered by that profession's categoryId.
class ProfessionsScreen extends StatelessWidget {
  final TaxonomySubcategory subcategory;
  const ProfessionsScreen({super.key, required this.subcategory});

  @override
  Widget build(BuildContext context) {
    final professions = subcategory.professions;
    return Scaffold(
      appBar: WirraAppBar(title: subcategory.name),
      body: professions.isEmpty
          ? const Center(child: Text('No professions yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: professions.length,
              itemBuilder: (context, index) {
                final profession = professions[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: WirraCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(LucideIcons.wrench, size: 18),
                            const SizedBox(width: 10),
                            Expanded(child: Text(profession.name, style: Theme.of(context).textTheme.titleMedium)),
                            if (profession.requiresVerification)
                              Icon(LucideIcons.badgeCheck, size: 16),
                          ],
                        ),
                        if (profession.specializations.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: profession.specializations
                                .map((s) => Chip(
                                      label: Text(s.name, style: const TextStyle(fontSize: 12)),
                                      visualDensity: VisualDensity.compact,
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ))
                                .toList(),
                          ),
                        ],
                        const SizedBox(height: 10),
                        WirraButton(
                          label: 'View professionals',
                          icon: LucideIcons.search,
                          expand: true,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => FindProfessionalsScreen(
                                initialCategoryId: profession.id,
                                initialCategoryName: profession.name,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
