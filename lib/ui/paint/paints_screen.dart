import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../color_swatch.dart' as swatches;
import 'paints_viewmodel.dart';

class PaintsScreen extends StatelessWidget {
  const PaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PaintsViewModel>();
    if (viewModel.isLoading && viewModel.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.error != null && viewModel.items.isEmpty) {
      return Center(child: Text(viewModel.error!));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: viewModel.items.length,
      itemBuilder: (context, index) {
        final item = viewModel.items[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              swatches.ColorSwatch(hex: item.paint.colorHex),
              const SizedBox(width: 12),
              Expanded(child: Text(item.paint.name)),
              TextButton(
                onPressed: () => viewModel.decrement(item),
                child: const Text('−'),
              ),
              Text('${item.quantity}'),
              TextButton(
                onPressed: () => viewModel.increment(item),
                child: const Text('+'),
              ),
              IconButton(
                onPressed: () => viewModel.remove(item),
                icon: const Icon(Icons.delete),
                tooltip: 'Remove',
              ),
            ],
          ),
        );
      },
    );
  }
}
