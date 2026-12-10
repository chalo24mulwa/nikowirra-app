import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/api_exception.dart';
import '../../core/theme.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import '../../shared/widgets/searchable_dropdown_field.dart';
import 'agency_repository.dart';
import 'models.dart';

/// Add-a-worker / edit-a-worker form. In add mode this posts to
/// POST /api/agency/workers (name/email/phone + profile fields); in edit
/// mode (worker != null) identity fields are read-only and only the
/// profile fields go to PUT /api/agency/workers/[id].
class WorkerFormScreen extends StatefulWidget {
  final AgencyWorker? worker;
  const WorkerFormScreen({super.key, this.worker});

  @override
  State<WorkerFormScreen> createState() => _WorkerFormScreenState();
}

class _WorkerFormScreenState extends State<WorkerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _bio = TextEditingController();

  List<LocationCounty> _counties = [];
  List<CategoryMainCategory> _mainCategories = [];
  bool _loadingPickers = true;
  bool _pickersFailed = false;

  String? _countyId;
  String? _constituencyId;
  String? _townId;
  String _countyName = '';
  String _townName = '';

  final Set<String> _categoryIds = {};
  final Map<String, String> _categoryNames = {}; // id -> name, for display before the tree loads

  bool _submitting = false;
  String? _error;

  bool get _isEdit => widget.worker != null;

  @override
  void initState() {
    super.initState();
    final worker = widget.worker;
    if (worker != null) {
      _name.text = worker.name;
      _email.text = worker.email;
      _phone.text = worker.phone ?? '';
      _bio.text = worker.bio ?? '';
      _countyId = worker.countyId;
      _constituencyId = worker.constituencyId;
      _townId = worker.townId;
      _countyName = worker.county;
      _townName = worker.town ?? '';
      for (final c in worker.categories) {
        _categoryIds.add(c.id);
        _categoryNames[c.id] = c.name;
      }
    }
    _loadPickers();
  }

  Future<void> _loadPickers() async {
    try {
      final results = await Future.wait([
        AgencyRepository.instance.locationTree(),
        AgencyRepository.instance.categoryTree(),
      ]);
      if (!mounted) return;
      setState(() {
        _counties = results[0] as List<LocationCounty>;
        _mainCategories = results[1] as List<CategoryMainCategory>;
        _loadingPickers = false;
        // Reconcile county/constituency selection with the loaded tree, and
        // backfill category display names now that the tree is available.
        if (_countyId == null && _countyName.isNotEmpty) {
          final match = _counties.where((c) => c.name.toLowerCase() == _countyName.toLowerCase());
          if (match.isNotEmpty) _countyId = match.first.id;
        }
        for (final main in _mainCategories) {
          for (final sub in main.subcategories) {
            for (final profession in sub.professions) {
              if (_categoryIds.contains(profession.id)) _categoryNames[profession.id] = profession.name;
            }
          }
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingPickers = false;
        _pickersFailed = true;
      });
    }
  }

  LocationCounty? get _selectedCounty => _counties.where((c) => c.id == _countyId).firstOrNull;
  LocationConstituency? get _selectedConstituency =>
      _selectedCounty?.constituencies.where((c) => c.id == _constituencyId).firstOrNull;

  Future<void> _pickCategories() async {
    final selected = Set<String>.from(_categoryIds);
    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setSheetState) {
                return Column(
                  children: [
                    const SizedBox(height: 12),
                    Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(2))),
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Select categories', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                    Expanded(
                      child: _mainCategories.isEmpty
                          ? const Center(child: Text('No categories available.'))
                          : ListView(
                              controller: scrollController,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              children: [
                                for (final main in _mainCategories)
                                  for (final sub in main.subcategories)
                                    if (sub.professions.isNotEmpty)
                                      ExpansionTile(
                                        title: Text(sub.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                        subtitle: Text(main.name, style: TextStyle(fontSize: 11, color: WirraColors.navyAlpha(0.5))),
                                        children: [
                                          for (final profession in sub.professions)
                                            CheckboxListTile(
                                              dense: true,
                                              title: Text(profession.name),
                                              value: selected.contains(profession.id),
                                              onChanged: (checked) => setSheetState(() {
                                                if (checked == true) {
                                                  selected.add(profession.id);
                                                } else {
                                                  selected.remove(profession.id);
                                                }
                                              }),
                                            ),
                                        ],
                                      ),
                              ],
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: WirraButton(
                        label: 'Done (${selected.length} selected)',
                        expand: true,
                        onPressed: () => Navigator.of(sheetContext).pop(selected),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
    if (result == null) return;
    setState(() {
      _categoryIds
        ..clear()
        ..addAll(result);
      for (final main in _mainCategories) {
        for (final sub in main.subcategories) {
          for (final profession in sub.professions) {
            if (_categoryIds.contains(profession.id)) _categoryNames[profession.id] = profession.name;
          }
        }
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryIds.isEmpty) {
      setState(() => _error = 'Select at least one category.');
      return;
    }
    final countyName = _selectedCounty?.name ?? _countyName;
    if (countyName.trim().length < 2) {
      setState(() => _error = 'Select a county.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      if (_isEdit) {
        await AgencyRepository.instance.updateWorker(
          widget.worker!.id,
          bio: _bio.text.trim(),
          county: countyName,
          town: _townName.trim().isEmpty ? null : _townName.trim(),
          countyId: _countyId,
          constituencyId: _constituencyId,
          townId: _townId,
          categoryIds: _categoryIds.toList(),
        );
      } else {
        await AgencyRepository.instance.createWorker(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
          county: countyName,
          town: _townName.trim().isEmpty ? null : _townName.trim(),
          countyId: _countyId,
          constituencyId: _constituencyId,
          townId: _townId,
          bio: _bio.text.trim().isEmpty ? null : _bio.text.trim(),
          categoryIds: _categoryIds.toList(),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on DioException catch (e) {
      setState(() => _error = ApiException.fromDioError(e).message);
    } catch (_) {
      setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WirraAppBar(title: _isEdit ? 'Edit worker' : 'Add worker'),
      body: _loadingPickers
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_pickersFailed)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: Text(
                          "Couldn't load categories/locations. Pull down to retry or try again later.",
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                    WirraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('Worker details', style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _name,
                            enabled: !_isEdit,
                            decoration: const InputDecoration(labelText: 'Full name'),
                            validator: (v) => (!_isEdit && (v == null || v.trim().length < 2)) ? 'Name is too short' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _email,
                            enabled: !_isEdit,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(labelText: 'Email'),
                            validator: (v) => (!_isEdit && (v == null || !v.contains('@'))) ? 'Enter a valid email' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _phone,
                            enabled: !_isEdit,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(labelText: 'Phone (optional)'),
                          ),
                          if (_isEdit) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Name, email and phone are set when the worker is added and cannot be changed here.',
                              style: TextStyle(fontSize: 11, color: WirraColors.navyAlpha(0.5)),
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
                          const Text('Location', style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          SearchableDropdownField<String>(
                            label: 'County',
                            initialValue: _countyId,
                            items: _counties.map((c) => c.id).toList(),
                            itemLabel: (id) => _counties.firstWhere((c) => c.id == id).name,
                            onChanged: (v) => setState(() {
                              _countyId = v;
                              _constituencyId = null;
                              _townId = null;
                            }),
                          ),
                          if (_countyId == null && _countyName.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text('Current: $_countyName', style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.6))),
                          ],
                          const SizedBox(height: 12),
                          SearchableDropdownField<String>(
                            label: 'Constituency (optional)',
                            initialValue: _constituencyId,
                            items: (_selectedCounty?.constituencies ?? const <LocationConstituency>[])
                                .map((c) => c.id)
                                .toList(),
                            itemLabel: (id) =>
                                (_selectedCounty?.constituencies ?? const <LocationConstituency>[])
                                    .firstWhere((c) => c.id == id)
                                    .name,
                            enabled: _selectedCounty != null,
                            onChanged: (v) => setState(() {
                              _constituencyId = v;
                              _townId = null;
                            }),
                          ),
                          const SizedBox(height: 12),
                          SearchableDropdownField<String>(
                            label: 'Town (optional)',
                            initialValue: _townId,
                            items: (_selectedConstituency?.towns ?? const <LocationTown>[])
                                .map((t) => t.id)
                                .toList(),
                            itemLabel: (id) => (_selectedConstituency?.towns ?? const <LocationTown>[])
                                .firstWhere((t) => t.id == id)
                                .name,
                            enabled: _selectedConstituency != null,
                            onChanged: (v) => setState(() {
                              _townId = v;
                              _townName = (_selectedConstituency?.towns ?? const <LocationTown>[])
                                      .where((t) => t.id == v)
                                      .firstOrNull
                                      ?.name ??
                                  '';
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    WirraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Expanded(child: Text('Categories', style: TextStyle(fontWeight: FontWeight.w700))),
                              TextButton(onPressed: _pickCategories, child: const Text('Select')),
                            ],
                          ),
                          const SizedBox(height: 4),
                          if (_categoryIds.isEmpty)
                            Text('No categories selected yet.', style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5)))
                          else
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: _categoryIds
                                  .map((id) => Chip(
                                        label: Text(_categoryNames[id] ?? id),
                                        onDeleted: () => setState(() => _categoryIds.remove(id)),
                                      ))
                                  .toList(),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    WirraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('About', style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _bio,
                            maxLines: 4,
                            decoration: const InputDecoration(labelText: 'Bio (optional)'),
                          ),
                        ],
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 24),
                    WirraButton(
                      label: _submitting ? 'Saving…' : (_isEdit ? 'Save changes' : 'Add worker'),
                      expand: true,
                      onPressed: _submitting ? null : _submit,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
