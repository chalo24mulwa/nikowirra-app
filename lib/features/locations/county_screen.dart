import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../search/models.dart';
import '../search/widgets/professional_results_list.dart';
import 'models.dart';
import 'town_screen.dart';

/// Second level of the locations drill-down: one [county]'s towns (as
/// chips, mirroring the website's /locations/[county] page) plus a
/// paginated list of every professional registered in that county (reusing
/// item 2's [ProfessionalResultsList]). Tapping a town opens [TownScreen].
class CountyScreen extends StatelessWidget {
  final LocationCounty county;
  const CountyScreen({super.key, required this.county});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WirraAppBar(title: '${county.name} County'),
      body: Column(
        children: [
          if (county.towns.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: county.towns
                    .map(
                      (town) => ActionChip(
                        avatar: Icon(LucideIcons.mapPin, size: 14, color: WirraColors.orange),
                        label: Text(town.name),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => TownScreen(county: county, town: town)),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: ProfessionalResultsList(
              filters: ProfessionalSearchFilters(countyId: county.id),
              headerBuilder: (total) => Text(
                '$total professional${total == 1 ? '' : 's'} in ${county.name}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
