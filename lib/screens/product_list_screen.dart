import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../providers/locale_provider.dart';
import '../services/catalog_service.dart';
import '../widgets/filters_sheet.dart';
import '../widgets/product_card.dart';
import '../widgets/gradient_app_bar.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/illustrated_empty_state.dart';

class ProductListScreen extends StatefulWidget {
  final String title;
  final String? categorySlug;
  final String? parentCategorySlug;
  final int? brandId;
  final String? search;
  final String? ordering;
  final bool onlyDiscounted;

  const ProductListScreen({
    super.key,
    required this.title,
    this.categorySlug,
    this.parentCategorySlug,
    this.brandId,
    this.search,
    this.ordering,
    this.onlyDiscounted = false,
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _catalogService = CatalogService();
  final List<ItemSummary> _items = [];

  int _page = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  String? _error;
  int? _totalCount;
  ProductFilters _filters = const ProductFilters();

  @override
  void initState() {
    super.initState();
    _loadPage(reset: true);
  }

  Future<void> _loadPage({bool reset = false}) async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _error = null;
      if (reset) {
        _page = 1;
        _hasMore = true;
        _items.clear();
        _totalCount = null;
      }
    });
    try {
      if (_isClientFiltered) {
        // Для "Скидки"/фильтра по цене грузим сразу несколько страниц
        // ПАРАЛЛЕЛЬНО, а не одну за другой — иначе, если подходящих товаров
        // мало, приходится последовательно ждать десятки запросов подряд,
        // и экран открывается очень медленно. Так же не знаем точных
        // параметров фильтра на бэкенде, поэтому продолжаем фильтровать
        // результат на телефоне.
        const batchSize = 6;
        final futures = List.generate(
          batchSize,
          (i) => _catalogService.getItems(
            categorySlug: widget.categorySlug,
            parentCategorySlug: widget.parentCategorySlug,
            brandId: widget.brandId,
            colorId: _filters.colorId,
            sizeId: _filters.sizeId,
            search: widget.search,
            ordering: widget.ordering,
            page: _page + i,
          ),
        );
        final results = await Future.wait(futures, eagerError: false);
        setState(() {
          _totalCount = results.first.count;
          for (final result in results) {
            var pageResults = result.results;
            if (widget.onlyDiscounted) {
              pageResults = pageResults.where((i) => i.discountPrice != null).toList();
            }
            if (_filters.minPrice != null || _filters.maxPrice != null) {
              pageResults = pageResults.where((i) {
                final effectivePrice = i.discountPrice ?? i.price;
                if (effectivePrice == null) return false;
                if (_filters.minPrice != null && effectivePrice < _filters.minPrice!) {
                  return false;
                }
                if (_filters.maxPrice != null && effectivePrice > _filters.maxPrice!) {
                  return false;
                }
                return true;
              }).toList();
            }
            _items.addAll(pageResults);
          }
          _hasMore = results.last.next != null;
          _page += batchSize;
        });
      } else {
        final result = await _catalogService.getItems(
          categorySlug: widget.categorySlug,
          parentCategorySlug: widget.parentCategorySlug,
          brandId: widget.brandId,
          colorId: _filters.colorId,
          sizeId: _filters.sizeId,
          minPrice: _filters.minPrice,
          maxPrice: _filters.maxPrice,
          search: widget.search,
          ordering: widget.ordering,
          page: _page,
        );
        setState(() {
          _totalCount = result.count;
          _items.addAll(result.results);
          _hasMore = result.next != null;
          _page++;
        });
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _openFilters() async {
    final result = await showFiltersSheet(context, current: _filters);
    if (result != null) {
      setState(() => _filters = result);
      _loadPage(reset: true);
    }
  }

  // Пока не знаем точных названий параметров цены/скидки в вашем REST API,
  // эти два фильтра применяются на стороне приложения (см. _loadPage) — в
  // этом случае "count" от сервера уже не совпадает с реально показанным
  // числом, поэтому в шапке показываем количество уже загруженных и
  // отфильтрованных карточек вместо серверного total.
  bool get _isClientFiltered => widget.onlyDiscounted || _filters.minPrice != null || _filters.maxPrice != null;

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    return Scaffold(
      appBar: GradientAppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, overflow: TextOverflow.ellipsis),
            if (_totalCount != null)
              Text(
                _isClientFiltered ? '${locale.t('found_count')}: ${_items.length}${_hasMore ? '+' : ''}' : '${locale.t('found_count')}: $_totalCount',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: Colors.white70),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: !_filters.isEmpty,
              label: const Text(''),
              smallSize: 8,
              child: const HugeIcon(icon: HugeIcons.strokeRoundedFilterHorizontal),
            ),
            tooltip: locale.t('filters'),
            onPressed: _openFilters,
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: RefreshIndicator(
        onRefresh: () => _loadPage(reset: true),
        child: _buildBody(locale),
      ),
    );
  }

  Widget _buildBody(LocaleProvider locale) {
    if (_items.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_items.isEmpty && _error != null) {
      return Center(child: Text('${locale.t('error')}: $_error'));
    }
    if (_items.isEmpty && !_hasMore) {
      return IllustratedEmptyState(
        image: EmptyIllustrations.catalog,
        title: locale.t('nothing_found'),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.62,
      ),
      itemCount: _items.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _items.length) {
          // подгрузка следующей страницы при достижении конца списка
          WidgetsBinding.instance.addPostFrameCallback((_) => _loadPage());
          return const Center(
              child: Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          ));
        }
        return ProductCard(item: _items[index]);
      },
    );
  }
}
