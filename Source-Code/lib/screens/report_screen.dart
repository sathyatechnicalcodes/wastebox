import 'package:material_ui/material_ui.dart';

import '../models/waste_bin.dart';
import '../theme/app_theme.dart';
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
    'General',
    'Organic',
    'Plastic',
    'Paper',
    'E-Waste',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  String _wasteType = 'Plastic';
  double _fillLevel = 60;
  bool _requestPickup = true;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final id = now.millisecondsSinceEpoch.toString();
    final bin = WasteBin(
      id: 'bin-$id',
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      wasteType: _wasteType,
      fillLevel: _fillLevel.round(),
      capacityKg: 40,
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
    _notesController.clear();
    setState(() {
      _wasteType = 'Plastic';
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
      body: Form(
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
                return ChoiceChip(
                  avatar: Icon(
                    wasteTypeIcon(type),
                    size: 18,
                    color: selected ? Colors.white : AppTheme.primaryGreen,
                  ),
                  label: Text(type),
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
                  onSelected: (_) => setState(() => _wasteType = type),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Bin name',
                hintText: 'e.g. Hostel Block B',
                prefixIcon: Icon(Icons.delete_outline),
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Enter a name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location',
                hintText: 'e.g. East Corridor',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a location'
                  : null,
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
    );
  }
}
