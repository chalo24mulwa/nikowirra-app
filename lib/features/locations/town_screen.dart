import 'package:flutter/material.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../search/models.dart';
import '../search/widgets/professional_results_list.dart';
import 'models.dart';

/// Third (leaf) level of the locations drill-down: paginated professionals
/// in one [town], via item 2's shared [ProfessionalResultsList] filtered by
/// countyId + townId (mirrors the website's /locations/[county]/[town] page).
class TownScreen extends StatelessWidget {
  final LocationCounty county;
  final LocationTown town;
  const TownScreen({super.key, required this.county, required this.town});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WirraAppBar(title: town.name),
      body: ProfessionalResultsList(
        filters: ProfessionalSearchFilters(countyId: county.id, townId: town.id),
        headerBuilder: (total) => Text(
          '$total professional${total == 1 ? '' : 's'} in ${town.name}, ${county.name}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}
