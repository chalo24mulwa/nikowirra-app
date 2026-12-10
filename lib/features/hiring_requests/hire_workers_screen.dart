import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/api_exception.dart';
import '../../core/theme.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import '../agency/agency_repository.dart';
import '../agency/models.dart' as agency;
import '../locations/locations_repository.dart';
import '../locations/models.dart';
import '../search/models.dart';
import '../search/widgets/professional_results_list.dart';
import '../services/services_repository.dart';
import 'hiring_requests_repository.dart';
import 'widgets/hiring_fee_topup_dialog.dart';

/// Flat (id, name) option for the profession filter dropdown — mirrors
/// find_professionals_screen.dart's identical private `_Option`.
class _ProfessionOption {
  final String id;
  final String label;
  const _ProfessionOption(this.id, this.label);
}

/// Customer-side "Hire Workers" flow — the website's /dashboard/customer/hire
/// + /dashboard/customer/hire/new pages (HireBrowser.tsx +
/// HiringRequestForm.tsx) collapsed into one screen with two steps:
///
///  1. Browse/search professionals (reusing the "Find Professionals"
///     search machinery in multi-select mode) and pick one or more.
///  2. Fill in the job-posting details and send the hiring request to
///     everyone selected.
///
/// Distinct from the service-request/quotation flow in
/// lib/features/requests/ — this sends a direct hiring invitation a
/// professional can accept/decline (see lib/features/hiring/, the
/// professional-side counterpart which this screen must not touch).
class HireWorkersScreen extends StatefulWidget {
  const HireWorkersScreen({super.key});

  @override
  State<HireWorkersScreen> createState() => _HireWorkersScreenState();
}

class _HireWorkersScreenState extends State<HireWorkersScreen> {
  static const _availabilityOptions = [
    ('CASUAL', 'Casual'),
    ('HOURLY', 'Hourly'),
    ('DAILY', 'Daily'),
    ('PER_JOB', 'Per job'),
    ('CONTRACT', 'Contract'),
  ];

  List<_ProfessionOption> _professionOptions = [];
  List<LocationCounty> _filterCounties = [];

  _ProfessionOption? _profession;
  LocationCounty? _filterCounty;
  LocationTown? _filterTown;
  bool _verifiedOnly = false;
  String? _availabilityType;
  ProfessionalSearchFilters _filters = const ProfessionalSearchFilters();
  bool _filtersExpanded = false;

  /// id -> result, so selections (and the names needed for the review step)
  /// survive filter changes and pagination — matching the website's
  /// sessionStorage-backed HIRE_SELECTION_KEY in HireBrowser.tsx.
  final Map<String, ProfessionalSearchResult> _selected = {};

  bool _showForm = false;

  @override
  void initState() {
    super.initState();
    _loadFilterOptions();
  }

  Future<void> _loadFilterOptions() async {
    try {
      final tree = await ServicesRepository.instance.getTaxonomyTree();
      final options = <_ProfessionOption>[];
      for (final main in tree) {
        for (final sub in main.subcategories) {
          for (final profession in sub.professions) {
            options.add(_ProfessionOption(profession.id, profession.name));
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
      if (mounted) setState(() => _filterCounties = counties);
    } catch (_) {}
  }

  void _applyFilters() {
    setState(() {
      _filters = ProfessionalSearchFilters(
        categoryId: _profession?.id,
        countyId: _filterCounty?.id,
        townId: _filterTown?.id,
        verified: _verifiedOnly ? true : null,
        availabilityType: _availabilityType,
      );
      _filtersExpanded = false;
    });
  }

  void _clearFilters() {
    setState(() {
      _profession = null;
      _filterCounty = null;
      _filterTown = null;
      _verifiedOnly = false;
      _availabilityType = null;
      _filters = const ProfessionalSearchFilters();
    });
  }

  void _toggleSelect(ProfessionalSearchResult result) {
    setState(() {
      if (_selected.containsKey(result.id)) {
        _selected.remove(result.id);
      } else {
        _selected[result.id] = result;
      }
    });
  }

  void _removeSelected(String id) => setState(() => _selected.remove(id));

  void _proceed() {
    if (_selected.isEmpty) return;
    setState(() => _showForm = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_showForm ? 'Hiring details' : 'Select professionals'),
        leading: _showForm
            ? IconButton(
                icon: const Icon(LucideIcons.arrowLeft),
                onPressed: () => setState(() => _showForm = false),
              )
            : null,
      ),
      body: _showForm
          ? _HiringRequestFormStep(
              selected: _selected.values.toList(growable: false),
              onRemoveSelected: _removeSelected,
              onBrowseMore: () => setState(() => _showForm = false),
              onSent: () => Navigator.of(context).pop(true),
            )
          : _buildSelectionStep(),
    );
  }

  Widget _buildSelectionStep() {
    return Column(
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
                      const Icon(LucideIcons.listFilter, size: 18),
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
        Expanded(
          child: ProfessionalResultsList(
            filters: _filters,
            selectedIds: _selected.keys.toSet(),
            onToggleSelect: _toggleSelect,
          ),
        ),
        if (_selected.isNotEmpty)
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.black.withValues(alpha: 0.05))),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Icon(LucideIcons.users, size: 16, color: WirraColors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_selected.length} professional${_selected.length == 1 ? '' : 's'} selected',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: WirraColors.navy),
                      ),
                    ),
                    WirraButton(label: 'Proceed to Hire', onPressed: _proceed),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildFilterForm() {
    return [
      const SizedBox(height: 12),
      DropdownButtonFormField<_ProfessionOption>(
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
        initialValue: _filterCounty,
        decoration: const InputDecoration(labelText: 'County'),
        isExpanded: true,
        items: _filterCounties.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
        onChanged: (v) => setState(() {
          _filterCounty = v;
          _filterTown = null;
        }),
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<LocationTown>(
        initialValue: _filterTown,
        decoration: const InputDecoration(labelText: 'Town'),
        isExpanded: true,
        items: (_filterCounty?.towns ?? const <LocationTown>[])
            .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
            .toList(),
        onChanged: _filterCounty == null ? null : (v) => setState(() => _filterTown = v),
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

/// Step 2: the job-posting form, matching HiringRequestForm.tsx's fields
/// exactly (see hiringRequestSchema in src/lib/validators.ts) — employment
/// type, job title/description, number required, work location (county ->
/// constituency -> town), salary/payment, working hours, start date,
/// contract duration (contract hiring only), qualifications and
/// additional instructions.
class _HiringRequestFormStep extends StatefulWidget {
  final List<ProfessionalSearchResult> selected;
  final ValueChanged<String> onRemoveSelected;
  final VoidCallback onBrowseMore;
  final VoidCallback onSent;

  const _HiringRequestFormStep({
    required this.selected,
    required this.onRemoveSelected,
    required this.onBrowseMore,
    required this.onSent,
  });

  @override
  State<_HiringRequestFormStep> createState() => _HiringRequestFormStepState();
}

class _HiringRequestFormStepState extends State<_HiringRequestFormStep> {
  final _formKey = GlobalKey<FormState>();
  final _jobTitle = TextEditingController();
  final _jobDescription = TextEditingController();
  final _numberRequired = TextEditingController(text: '1');
  final _salaryOrPayment = TextEditingController();
  final _workingHours = TextEditingController();
  final _contractDurationDays = TextEditingController();
  final _requiredQualifications = TextEditingController();
  final _additionalInstructions = TextEditingController();

  String _employmentType = 'CONTRACT';
  DateTime? _startDate;

  List<agency.LocationCounty> _counties = [];
  bool _loadingLocations = true;
  bool _locationsFailed = false;
  String? _countyId;
  String? _constituencyId;
  String? _townId;

  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    try {
      final counties = await AgencyRepository.instance.locationTree();
      if (!mounted) return;
      setState(() {
        _counties = counties;
        _loadingLocations = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingLocations = false;
        _locationsFailed = true;
      });
    }
  }

  agency.LocationCounty? get _selectedCounty => _counties.where((c) => c.id == _countyId).firstOrNull;
  agency.LocationConstituency? get _selectedConstituency =>
      _selectedCounty?.constituencies.where((c) => c.id == _constituencyId).firstOrNull;

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    if (widget.selected.isEmpty) {
      setState(() => _error = 'Select at least one professional before continuing.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    final county = _selectedCounty;
    if (county == null || _constituencyId == null) {
      setState(() => _error = 'Select a work location (county and constituency).');
      return;
    }
    final constituency = _selectedConstituency;
    final town = constituency?.towns.where((t) => t.id == _townId).firstOrNull;

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await HiringRequestsRepository.instance.create(
        employmentType: _employmentType,
        jobTitle: _jobTitle.text.trim(),
        jobDescription: _jobDescription.text.trim(),
        numberRequired: int.tryParse(_numberRequired.text.trim()) ?? 1,
        workLocationCounty: county.name,
        workLocationTown: town?.name,
        workLocationCountyId: _countyId,
        workLocationConstituencyId: _constituencyId,
        workLocationTownId: _townId,
        salaryOrPayment: _salaryOrPayment.text.trim(),
        workingHours: _workingHours.text.trim().isEmpty ? null : _workingHours.text.trim(),
        startDate: _startDate == null ? null : _isoDate(_startDate!),
        contractDurationDays: _employmentType == 'CONTRACT' && _contractDurationDays.text.trim().isNotEmpty
            ? int.tryParse(_contractDurationDays.text.trim())
            : null,
        requiredQualifications: _requiredQualifications.text.trim().isEmpty ? null : _requiredQualifications.text.trim(),
        additionalInstructions: _additionalInstructions.text.trim().isEmpty ? null : _additionalInstructions.text.trim(),
        professionalIds: widget.selected.map((p) => p.id).toList(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hiring request sent.')));
      widget.onSent();
    } on HiringFeeFundingRequired catch (e) {
      await _handleFundingRequired(e);
    } on DioException catch (e) {
      setState(() => _error = ApiException.fromDioError(e).message);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// The request was created (status PENDING_FUNDING) but not dispatched
  /// because the wallet balance was short. Collect a top-up for exactly the
  /// shortfall, then retry dispatch via `resume` — mirroring
  /// HiringRequestForm.tsx's FundingPrompt -> handleResumeAfterFunding.
  Future<void> _handleFundingRequired(HiringFeeFundingRequired e) async {
    final funded = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => HiringFeeTopUpDialog(requiredAmount: e.requiredAmount, walletBalance: e.walletBalance),
    );
    if (funded != true) {
      setState(() => _error = e.message);
      return;
    }
    try {
      await HiringRequestsRepository.instance.resume(e.pendingRequestId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hiring request sent.')));
      widget.onSent();
    } on DioException catch (err) {
      setState(() => _error = ApiException.fromDioError(err).message);
    } catch (err) {
      setState(() => _error = err.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  void dispose() {
    _jobTitle.dispose();
    _jobDescription.dispose();
    _numberRequired.dispose();
    _salaryOrPayment.dispose();
    _workingHours.dispose();
    _contractDurationDays.dispose();
    _requiredQualifications.dispose();
    _additionalInstructions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.selected.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: WirraCard(
            dashed: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.briefcase, size: 32, color: WirraColors.navyAlpha(0.3)),
                const SizedBox(height: 12),
                Text('No professionals selected yet.', style: TextStyle(color: WirraColors.navyAlpha(0.6))),
                const SizedBox(height: 16),
                WirraButton(label: 'Browse professionals', onPressed: widget.onBrowseMore),
              ],
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Selected professionals (${widget.selected.length})',
                style: const TextStyle(fontWeight: FontWeight.w600, color: WirraColors.navy)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.selected
                  .map((p) => Chip(label: Text(p.name), onDeleted: () => widget.onRemoveSelected(p.id)))
                  .toList(),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: widget.onBrowseMore,
              icon: const Icon(LucideIcons.plus, size: 16),
              label: const Text('Add more professionals'),
            ),
            const SizedBox(height: 8),

            WirraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Employment type', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _EmploymentTypeOption(
                          label: 'Contract Hiring',
                          selected: _employmentType == 'CONTRACT',
                          onTap: () => setState(() => _employmentType = 'CONTRACT'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _EmploymentTypeOption(
                          label: 'Permanent Hiring',
                          selected: _employmentType == 'PERMANENT',
                          onTap: () => setState(() => _employmentType = 'PERMANENT'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            WirraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Job details', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _jobTitle,
                    decoration: const InputDecoration(labelText: 'Job title', hintText: 'e.g. Site Electrician'),
                    validator: (v) => (v == null || v.trim().length < 2) ? 'Enter a job title' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _jobDescription,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Job description'),
                    validator: (v) =>
                        (v == null || v.trim().length < 10) ? 'Describe the job in more detail' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _numberRequired,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Number required'),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n < 1 || n > 500) return 'Enter a number between 1 and 500';
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            WirraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Work location', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  if (_loadingLocations)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else ...[
                    if (_locationsFailed)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          "Couldn't load locations. Pull back and reopen this screen to retry.",
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                    DropdownButtonFormField<String>(
                      initialValue: _countyId,
                      decoration: const InputDecoration(labelText: 'County'),
                      items: _counties.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                      onChanged: (v) => setState(() {
                        _countyId = v;
                        _constituencyId = null;
                        _townId = null;
                      }),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _constituencyId,
                      decoration: const InputDecoration(labelText: 'Constituency'),
                      items: (_selectedCounty?.constituencies ?? const <agency.LocationConstituency>[])
                          .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                          .toList(),
                      onChanged: _selectedCounty == null
                          ? null
                          : (v) => setState(() {
                                _constituencyId = v;
                                _townId = null;
                              }),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _townId,
                      decoration: const InputDecoration(labelText: 'Town (optional)'),
                      items: (_selectedConstituency?.towns ?? const <agency.LocationTown>[])
                          .map((t) => DropdownMenuItem(value: t.id, child: Text(t.name)))
                          .toList(),
                      onChanged: _selectedConstituency == null ? null : (v) => setState(() => _townId = v),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            WirraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Pay & schedule', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _salaryOrPayment,
                    decoration: InputDecoration(
                      labelText: _employmentType == 'CONTRACT' ? 'Agreed payment (KSh)' : 'Monthly salary (KSh)',
                      hintText: 'e.g. 30,000 - 45,000',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter the salary or agreed payment' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _workingHours,
                    decoration: const InputDecoration(labelText: 'Working hours (optional)', hintText: 'e.g. Mon–Sat, 8am–5pm'),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _pickStartDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Start date (optional)'),
                      child: Text(_startDate == null ? 'Select a date' : _isoDate(_startDate!)),
                    ),
                  ),
                  if (_employmentType == 'CONTRACT') ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _contractDurationDays,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Contract duration in days (optional)'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        final n = int.tryParse(v.trim());
                        if (n == null || n < 1 || n > 3650) return 'Enter a number of days between 1 and 3650';
                        return null;
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            WirraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('More details', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _requiredQualifications,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Required qualifications (optional)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _additionalInstructions,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: _employmentType == 'PERMANENT'
                          ? 'Additional benefits & instructions (optional)'
                          : 'Additional instructions (optional)',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Text(
              'A hiring fee is deducted from your WIRRA Coins wallet when this request is sent. If your '
              'balance is too low, we\'ll ask you to top up via M-Pesa and send it automatically once it lands.',
              style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5)),
            ),

            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],

            const SizedBox(height: 24),
            WirraButton(
              label: _submitting ? 'Sending…' : 'Send Hiring Request',
              expand: true,
              onPressed: _submitting ? null : _submit,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _EmploymentTypeOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _EmploymentTypeOption({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? WirraColors.orange : Colors.black.withValues(alpha: 0.1), width: 2),
          color: selected ? WirraColors.orange.withValues(alpha: 0.05) : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: selected ? WirraColors.orange : WirraColors.navyAlpha(0.6),
          ),
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
