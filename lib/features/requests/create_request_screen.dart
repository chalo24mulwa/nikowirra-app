import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../core/api_exception.dart';
import '../../core/constants.dart';
import '../../core/upload_repository.dart';
import '../../shared/widgets/searchable_dropdown_field.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import 'models.dart';
import 'requests_repository.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _budget = TextEditingController();

  List<ServiceCategory> _categories = [];
  String? _categoryId;
  String _county = kKenyaCounties.first;
  String _budgetMethod = 'PER_JOB';
  final List<_PickedPhoto> _photos = [];
  bool _loadingCategories = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await RequestsRepository.instance.categories();
      setState(() {
        _categories = cats;
        _categoryId = cats.isNotEmpty ? cats.first.id : null;
        _loadingCategories = false;
      });
    } catch (_) {
      setState(() => _loadingCategories = false);
    }
  }

  Future<void> _pickPhoto() async {
    if (_photos.length >= 6) return;
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result.isEmpty) return;
    final path = result.single.path;
    if (path == null) return;
    setState(() => _photos.add(_PickedPhoto(path: path)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _categoryId == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final photoUrls = <String>[];
      for (final photo in _photos) {
        final url = await UploadRepository.instance.uploadFile(photo.path);
        photoUrls.add(url);
      }
      await RequestsRepository.instance.createRequest(
        categoryId: _categoryId!,
        description: _description.text.trim(),
        county: _county,
        photoUrls: photoUrls,
        budgetAmount: _budget.text.trim().isEmpty ? null : double.tryParse(_budget.text.trim()),
        budgetMethod: _budgetMethod,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on DioException catch (e) {
      setState(() => _error = ApiException.fromDioError(e).message);
    } catch (e) {
      setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const WirraAppBar(title: 'New service request'),
      body: _loadingCategories
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SearchableDropdownField<String>(
                      label: 'Service category',
                      initialValue: _categoryId,
                      items: _categories.map((c) => c.id).toList(),
                      itemLabel: (id) => _categories.firstWhere((c) => c.id == id).name,
                      onChanged: (v) => setState(() => _categoryId = v),
                      validator: (v) => v == null ? 'Choose a category' : null,
                    ),
                    const SizedBox(height: 16),
                    SearchableDropdownField<String>(
                      label: 'County',
                      initialValue: _county,
                      items: kKenyaCounties,
                      itemLabel: (c) => c,
                      onChanged: (v) => setState(() => _county = v ?? _county),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _description,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'Describe the job'),
                      validator: (v) =>
                          (v == null || v.trim().length < 10) ? 'Please describe the job in more detail' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _budget,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Budget (optional, KSh)'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        DropdownButton<String>(
                          value: _budgetMethod,
                          items: const [
                            DropdownMenuItem(value: 'PER_JOB', child: Text('Per job')),
                            DropdownMenuItem(value: 'PER_HOUR', child: Text('Per hour')),
                          ],
                          onChanged: (v) => setState(() => _budgetMethod = v ?? _budgetMethod),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final photo in _photos)
                          Chip(
                            label: Text(photo.path.split(RegExp(r'[\\/]')).last, overflow: TextOverflow.ellipsis),
                            onDeleted: () => setState(() => _photos.remove(photo)),
                          ),
                        if (_photos.length < 6)
                          ActionChip(avatar: const Icon(Icons.add_photo_alternate), label: const Text('Add photo'), onPressed: _pickPhoto),
                      ],
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Post request'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _PickedPhoto {
  final String path;
  _PickedPhoto({required this.path});
}
