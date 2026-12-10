import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../core/api_exception.dart';
import '../../../shared/widgets/load_error_view.dart';
import '../../../shared/widgets/scroll_to_top_button.dart';
import '../models.dart';
import '../search_repository.dart';
import 'professional_result_tile.dart';

/// Reusable paginated professional results list, backed by
/// GET /api/professionals/search. Shared by the "Find Professionals" screen
/// and the locations browser (county/town-filtered results) so both get the
/// same list item, loading/error/empty states, and "load more" paging.
class ProfessionalResultsList extends StatefulWidget {
  final ProfessionalSearchFilters filters;
  /// Optional widget (e.g. a result-count header) shown above the list once
  /// the first page has loaded.
  final Widget Function(int total)? headerBuilder;
  /// Multi-select mode (used by HireWorkersScreen's recipient picker): when
  /// [onToggleSelect] is set, each tile renders a checkbox reflecting
  /// whether its id is in [selectedIds] instead of navigating to the
  /// professional's profile on tap.
  final Set<String>? selectedIds;
  final void Function(ProfessionalSearchResult result)? onToggleSelect;

  const ProfessionalResultsList({
    super.key,
    required this.filters,
    this.headerBuilder,
    this.selectedIds,
    this.onToggleSelect,
  });

  @override
  State<ProfessionalResultsList> createState() => ProfessionalResultsListState();
}

class ProfessionalResultsListState extends State<ProfessionalResultsList> {
  static const _pageSize = 20;

  final List<ProfessionalSearchResult> _results = [];
  int _page = 1;
  int _totalPages = 1;
  int _total = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _loadError = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ProfessionalResultsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filters != widget.filters) reload();
  }

  Future<void> reload() async {
    setState(() {
      _loading = true;
      _loadError = false;
      _results.clear();
      _page = 1;
    });
    try {
      final page = await SearchRepository.instance.searchProfessionals(widget.filters, page: 1, pageSize: _pageSize);
      if (!mounted) return;
      setState(() {
        _results.addAll(page.professionals);
        _total = page.total;
        _totalPages = page.totalPages;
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

  Future<void> _loadMore() async {
    if (_loadingMore || _page >= _totalPages) return;
    setState(() => _loadingMore = true);
    try {
      final next = _page + 1;
      final page = await SearchRepository.instance.searchProfessionals(widget.filters, page: next, pageSize: _pageSize);
      if (!mounted) return;
      setState(() {
        _results.addAll(page.professionals);
        _page = next;
        _loadingMore = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ApiException.fromDioError(e).message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Something went wrong. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError) return LoadErrorView(onRetry: reload);
    if (_results.isEmpty) {
      return RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          children: const [SizedBox(height: 120), Center(child: Text('No professionals found. Try adjusting your filters.'))],
        ),
      );
    }
    final header = widget.headerBuilder?.call(_total);
    final hasMore = _page < _totalPages;
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: reload,
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(12),
            itemCount: (header != null ? 1 : 0) + _results.length + (hasMore ? 1 : 0),
            itemBuilder: (context, index) {
          var i = index;
          if (header != null) {
            if (i == 0) return Padding(padding: const EdgeInsets.only(bottom: 12), child: header);
            i -= 1;
          }
          if (i < _results.length) {
            final result = _results[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProfessionalResultTile(
                result: result,
                selected: widget.selectedIds?.contains(result.id),
                onToggleSelect: widget.onToggleSelect,
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: _loadingMore
                  ? const CircularProgressIndicator()
                  : OutlinedButton(onPressed: _loadMore, child: const Text('Load more')),
            ),
          );
            },
          ),
        ),
        Positioned(bottom: 16, right: 16, child: ScrollToTopButton(controller: _scrollController)),
      ],
    );
  }
}
