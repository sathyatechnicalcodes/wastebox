import 'package:material_ui/material_ui.dart';

import '../models/waste_bin.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_container.dart';
import '../widgets/waste_icon_badge.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({
    super.key,
    required this.onSubmit,
  });

  final void Function(WasteBin bin, PickupRequest? pickup) onSubmit;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const _wasteTypes = [
    'Wet Waste',
    'Dry Waste',
    'Hazardous Waste',
    'Plastic',
    'Paper',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _capacityController = TextEditingController(text: '40');
  final _notesController = TextEditingController();

  String _wasteType = 'Dry Waste';
  double _fillLevel = 60;
  bool _requestPickup = true;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _capacityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;

    final parsedCapacity =
        (int.tryParse(_capacityController.text.trim()) ?? 40).clamp(5, 500);
    final now = DateTime.now();
    final id = now.millisecondsSinceEpoch.toString();
    final bin = WasteBin(
      id: 'bin-$id',
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      wasteType: _wasteType,
      fillLevel: _fillLevel.round(),
      capacityKg: parsedCapacity,
      lastUpdated: now,
    );

    final pickup = _requestPickup
        ? PickupRequest(
            id: 'pk-$id',
            location: bin.location,
            wasteType: bin.wasteType,
            status: 'pending',
            notes: _notesController.text.trim(),
            requestedAt: now,
          )
        : null;

    widget.onSubmit(bin, pickup);

    _nameController.clear();
    _locationController.clear();
    _capacityController.text = '40';
    _notesController.clear();
    setState(() {
      _wasteType = 'Dry Waste';
      _fillLevel = 60;
      _requestPickup = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('WasteBox bin saved.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report Waste')),
      body: ResponsiveContainer(
        maxWidth: 680,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Select waste type',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _wasteTypes.map((type) {
                  final selected = _wasteType == type;
                  final accent = wasteCategoryColor(type);
                  return ChoiceChip(
                    avatar: Icon(
                      wasteTypeIcon(type),
                      size: 18,
                      color: selected ? Colors.white : accent,
                    ),
                    label: Text(type),
                    selected: selected,
                    selectedColor: accent,
                    backgroundColor: accent.withValues(alpha: 0.08),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppTheme.darkText,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: selected ? accent : accent.withValues(alpha: 0.3),
                    ),
                    onSelected: (_) => setState(() => _wasteType = type),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Bin name',
                  hintText: 'e.g. Hostel Block B',
                  prefixIcon: Icon(Icons.delete_outline),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a bin name'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  hintText: 'e.g. East Corridor',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a location'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _capacityController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Bin capacity (kg)',
                  hintText: 'e.g. 40',
                  prefixIcon: Icon(Icons.scale_outlined),
                ),
                validator: (value) {
                  final parsed = int.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed < 5 || parsed > 500) {
                    return 'Enter a number between 5 and 500 kg';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Fill level: ${_fillLevel.round()}%',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Slider(
                value: _fillLevel,
                min: 0,
                max: 100,
                divisions: 20,
                activeColor: AppTheme.primaryGreen,
                label: '${_fillLevel.round()}%',
                onChanged: (value) => setState(() => _fillLevel = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Also request a pickup'),
                secondary: const Icon(
                  Icons.local_shipping_outlined,
                  color: AppTheme.primaryGreen,
                ),
                value: _requestPickup,
                onChanged: (value) => setState(() => _requestPickup = value),
              ),
              if (_requestPickup) ...[
                const SizedBox(height: 8),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Pickup notes (optional)',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _handleSubmit,
                icon: const Icon(Icons.recycling),
                label: const Text('Save to WasteBox'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
