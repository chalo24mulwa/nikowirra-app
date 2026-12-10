import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import '../locations/locations_repository.dart';
import '../locations/models.dart';
import '../services/services_repository.dart';
import 'models.dart';
import 'widgets/professional_results_list.dart';

/// Flat (id, name) option used by the profession/county/town dropdowns —
/// built by flattening the full taxonomy/location trees so the filter form
/// can offer the same picks as the website's /search page filters.
class _Option {
  final String id;
  final String label;
  const _Option(this.id, this.label);
}

/// "Find Professionals" screen: a filter form (profession/category,
/// county/town, min rating, verified-only, availability type) plus a
/// paginated results list. [initialCategoryId]/[initialCategoryName] let the
/// services browser deep-link straight into results for one profession
/// ("View professionals").
class FindProfessionalsScreen extends StatefulWidget {
  final String? initialCategoryId;
  final String? initialCategoryName;
  final String? initialCountyId;
  final String? initialCountyName;

  const FindProfessionalsScreen({
    super.key,
    this.initialCategoryId,
    this.initialCategoryName,
    this.initialCountyId,
    this.initialCountyName,
  });

  @override
  State<FindProfessionalsScreen> createState() => _FindProfessionalsScreenState();
}

class _FindProfessionalsScreenState extends State<FindProfessionalsScreen> {
  static const _availabilityOptions = [
    ('CASUAL', 'Casual'),
    ('HOURLY', 'Hourly'),
    ('DAILY', 'Daily'),
    ('PER_JOB', 'Per job'),
    ('CONTRACT', 'Contract'),
  ];

  List<_Option> _professionOptions = [];
  List<LocationCounty> _counties = [];

  _Option? _profession;
  LocationCounty? _county;
  LocationTown? _town;
  double? _minRating;
  bool _verifiedOnly = false;
  String? _availabilityType;

  ProfessionalSearchFilters _filters = const ProfessionalSearchFilters();
  bool _filtersExpanded = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategoryId != null) {
      _profession = _Option(widget.initialCategoryId!, widget.initialCategoryName ?? 'Selected profession');
    }
    if (widget.initialCategoryId != null || widget.initialCountyId != null) {
      _filtersExpanded = true;
      _filters = ProfessionalSearchFilters(categoryId: widget.initialCategoryId, countyId: widget.initialCountyId);
    }
    _loadFilterOptions();
  }

  Future<void> _loadFilterOptions() async {
    try {
      final tree = await ServicesRepository.instance.getTaxonomyTree();
      final options = <_Option>[];
      for (final main in tree) {
        for (final sub in main.subcategories) {
          for (final profession in sub.professions) {
            options.add(_Option(profession.id, profession.name));
          }
        }
      }
      if (mounted) setState(() => _professionOptions = options);
    } catch (_) {
      // The filter dropdown is a nice-to-have; a failed load just leaves it
      // empty — the results list has its own retry if the search itself fails.
    }
    try {
      final counties = await LocationsRepository.instance.getLocationTree();
      if (!mounted) return;
      setState(() {
        _counties = counties;
        if (widget.initialCountyId != null) {
          for (final c in counties) {
            if (c.id == widget.initialCountyId) {
              _county = c;
              break;
            }
          }
        }
      });
    } catch (_) {}
  }

  void _applyFilters() {
    setState(() {
      _filters = ProfessionalSearchFilters(
        categoryId: _profession?.id,
        countyId: _county?.id,
        townId: _town?.id,
        verified: _verifiedOnly ? true : null,
        minRating: _minRating,
        availabilityType: _availabilityType,
      );
      _filtersExpanded = false;
    });
  }

  void _clearFilters() {
    setState(() {
      _profession = null;
      _county = null;
      _town = null;
      _minRating = null;
      _verifiedOnly = false;
      _availabilityType = null;
      _filters = const ProfessionalSearchFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find Professionals')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: WirraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
                    child: Row(
                      children: [
                        Icon(LucideIcons.listFilter, size: 18),
                        const SizedBox(width: 8),
                        const Expanded(child: Text('Filters', style: TextStyle(fontWeight: FontWeight.w600))),
                        Icon(_filtersExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown, size: 18),
                      ],
                    ),
                  ),
                  if (_filtersExpanded) ..._buildFilterForm(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: ProfessionalResultsList(filters: _filters)),
        ],
      ),
    );
  }

  List<Widget> _buildFilterForm() {
    return [
      const SizedBox(height: 12),
      DropdownButtonFormField<_Option>(
        initialValue: _profession,
        decoration: const InputDecoration(labelText: 'Profession / Category'),
        isExpanded: true,
        items: _professionOptions
            .map((o) => DropdownMenuItem(value: o, child: Text(o.label, overflow: TextOverflow.ellipsis)))
            .toList(),
        onChanged: (v) => setState(() => _profession = v),
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<LocationCounty>(
        initialValue: _county,
        decoration: const InputDecoration(labelText: 'County'),
        isExpanded: true,
        items: _counties.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
        onChanged: (v) => setState(() {
          _county = v;
          _town = null;
        }),
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<LocationTown>(
        initialValue: _town,
        decoration: const InputDecoration(labelText: 'Town'),
        isExpanded: true,
        items: (_county?.towns ?? const <LocationTown>[])
            .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
            .toList(),
        onChanged: _county == null ? null : (v) => setState(() => _town = v),
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<double>(
        initialValue: _minRating,
        decoration: const InputDecoration(labelText: 'Minimum rating'),
        isExpanded: true,
        items: const [
          DropdownMenuItem(value: null, child: Text('Any rating')),
          DropdownMenuItem(value: 3.0, child: Text('3.0 and up')),
          DropdownMenuItem(value: 4.0, child: Text('4.0 and up')),
          DropdownMenuItem(value: 4.5, child: Text('4.5 and up')),
        ],
        onChanged: (v) => setState(() => _minRating = v),
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        initialValue: _availabilityType,
        decoration: const InputDecoration(labelText: 'Availability'),
        isExpanded: true,
        items: [
          const DropdownMenuItem(value: null, child: Text('Any availability')),
          ..._availabilityOptions.map((o) => DropdownMenuItem(value: o.$1, child: Text(o.$2))),
        ],
        onChanged: (v) => setState(() => _availabilityType = v),
      ),
      const SizedBox(height: 4),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Verified professionals only'),
        value: _verifiedOnly,
        onChanged: (v) => setState(() => _verifiedOnly = v),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(child: WirraButton(label: 'Search', variant: WirraButtonVariant.primary, onPressed: _applyFilters)),
          const SizedBox(width: 12),
          WirraButton(label: 'Clear', variant: WirraButtonVariant.ghost, onPressed: _clearFilters),
        ],
      ),
      const SizedBox(height: 12),
    ];
  }
}
