import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/local/paint/catalog_paint.dart';
import '../color_swatch.dart' as swatches;
import '../utils/round_button.dart';
import '../utils/search_bar.dart';
import 'catalog_viewmodel.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late final TextEditingController _searchController;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _searchController.text =
          context.read<CatalogViewModel>().filters.query ?? '';
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => const FilterChips(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CatalogViewModel>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Catalog',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: PaintSearchBar(
                  controller: _searchController,
                  onChanged: viewModel.setQuery,
                ),
              ),
              const SizedBox(width: 8),
              RoundButton(onTap: _openFilters),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: _buildList(viewModel)),
      ],
    );
  }

  Widget _buildList(CatalogViewModel viewModel) {
    if (viewModel.isLoading && viewModel.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.error != null && viewModel.items.isEmpty) {
      return Center(child: Text(viewModel.error!));
    }

    final grouped = <String, List<CatalogPaint>>{};
    for (final item in viewModel.items) {
      final key = '${item.brandName} · ${item.rangeName}';
      grouped.putIfAbsent(key, () => []).add(item);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        for (final entry in grouped.entries) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              entry.key,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ),
          ...entry.value.map(
            (item) => CatalogRow(
              item: item,
              onAdd: () => viewModel.addToCollection(item.paint),
            ),
          ),
        ],
      ],
    );
  }
}

class FilterChips extends StatelessWidget {
  const FilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CatalogViewModel>();
    final filters = viewModel.filters;
    final metallicLabel = switch (filters.metallic) {
      null => 'Metallic: any',
      true => 'Metallic: yes',
      false => 'Metallic: no',
    };
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Filters', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final range in viewModel.ranges)
                FilterChip(
                  selected: filters.rangeId == range.id,
                  onSelected: (_) => viewModel.toggleRange(range.id),
                  label: Text(range.name),
                ),
              for (final type in viewModel.types)
                FilterChip(
                  selected: filters.type == type,
                  onSelected: (_) => viewModel.toggleType(type),
                  label: Text(type.value),
                ),
              FilterChip(
                selected: filters.metallic != null,
                onSelected: (_) => viewModel.cycleMetallic(),
                label: Text(metallicLabel),
              ),
            ],
          ),
          Row(
            children: [
              const Text('Show discontinued'),
              Switch(
                value: filters.includeDiscontinued,
                onChanged: viewModel.setIncludeDiscontinued,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CatalogRow extends StatelessWidget {
  const CatalogRow({super.key, required this.item, required this.onAdd});

  final CatalogPaint item;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final type = item.paint.type.value;
    final capitalizedType =
        type.isEmpty ? type : '${type[0].toUpperCase()}${type.substring(1)}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          swatches.ColorSwatch(hex: item.paint.colorHex),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.paint.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${item.rangeName} · $capitalizedType${item.paint.metallic ? ' · metallic' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  item.quantity > 0 ? 'Owned ×${item.quantity}' : 'Not owned',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: item.quantity == 0
                            ? Theme.of(context).colorScheme.outline
                            : Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
          ),
          if (item.quantity == 0)
            TextButton(onPressed: onAdd, child: const Text('Add')),
        ],
      ),
    );
  }
}
