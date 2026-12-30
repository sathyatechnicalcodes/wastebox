import 'package:material_ui/material_ui.dart';

import '../models/waste_bin.dart';
import '../theme/app_theme.dart';
import '../widgets/bin_card.dart';
import '../widgets/responsive_container.dart';

class BinsScreen extends StatefulWidget {
  const BinsScreen({
    super.key,
    required this.bins,
    required this.onMarkEmpty,
  });

  final List<WasteBin> bins;
  final ValueChanged<String> onMarkEmpty;

  @override
  State<BinsScreen> createState() => _BinsScreenState();
}

class _BinsScreenState extends State<BinsScreen> {
  static const _filters = ['All', 'Empty', 'Half', 'Full'];
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final visibleBins = _selectedFilter == 'All'
        ? widget.bins
        : widget.bins.where((b) => b.status == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('WasteBox Bins')),
      body: ResponsiveContainer(
        maxWidth: 820,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  final selected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: selected,
                      selectedColor: AppTheme.primaryGreen,
                      backgroundColor: AppTheme.softMint,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.darkText,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: selected
                            ? AppTheme.primaryGreen
                            : AppTheme.borderGreen,
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedFilter = filter),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            if (visibleBins.isEmpty)
              Card(
                color: AppTheme.softMint,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.delete_outline,
                        color: AppTheme.primaryGreen,
                        size: 36,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'No bins match this filter.',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.darkText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_selectedFilter != 'All')
                        TextButton(
                          onPressed: () =>
                              setState(() => _selectedFilter = 'All'),
                          child: const Text('Show all bins'),
                        ),
                    ],
                  ),
                ),
              )
            else
              ...visibleBins.map(
                (bin) => BinCard(
                  bin: bin,
                  onMarkEmpty: () {
                    widget.onMarkEmpty(bin.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${bin.name} marked empty.')),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
