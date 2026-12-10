import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../../shared/widgets/wirra_card.dart';
import 'county_screen.dart';
import 'locations_repository.dart';
import 'models.dart';

/// Entry point for the locations browser, mirroring the website's
/// /locations pages: County -> Town, then paginated professionals in that
/// location (see CountyScreen and TownScreen).
class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  List<LocationCounty> _counties = [];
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
      final counties = await LocationsRepository.instance.getLocationTree();
      if (!mounted) return;
      setState(() {
        _counties = counties;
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
      appBar: const WirraAppBar(title: 'Browse by Location'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError
              ? LoadErrorView(onRetry: _load)
              : _counties.isEmpty
                  ? const Center(child: Text('No counties yet.'))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _counties.length,
                        itemBuilder: (context, index) {
                          final county = _counties[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: WirraCard(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => CountyScreen(county: county)),
                              ),
                              child: Row(
                                children: [
                                  Icon(LucideIcons.mapPin, size: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(county.name, style: Theme.of(context).textTheme.titleMedium),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${county.towns.length} town${county.towns.length == 1 ? '' : 's'}',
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
