import 'package:flutter/material.dart';
import 'body_metrics_model.dart';
import 'body_metrics_service.dart';

class LogBodyMetricsSheet extends StatefulWidget {
  final double? currentWeight;

  const LogBodyMetricsSheet({super.key, this.currentWeight});

  @override
  State<LogBodyMetricsSheet> createState() => _LogBodyMetricsSheetState();
}

class _LogBodyMetricsSheetState extends State<LogBodyMetricsSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _weightController;
  final _waistController = TextEditingController();
  final _hipsController = TextEditingController();
  final _thighsController = TextEditingController();
  final _bicepsController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  bool _includeMeasurements = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(
      text: widget.currentWeight != null ? widget.currentWeight!.toStringAsFixed(1) : '',
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _waistController.dispose();
    _hipsController.dispose();
    _thighsController.dispose();
    _bicepsController.dispose();
    super.dispose();
  }

  // Formats date into MM DD YYYY
  String _formatDisplayDate(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    final y = d.year.toString();
    return "$m $day $y";
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveMetrics() async {
    if (!_formKey.currentState!.validate()) return;

    final weightVal = double.tryParse(_weightController.text.trim());
    if (weightVal == null) return;

    setState(() => _saving = true);

    final metrics = BodyMetrics(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: _selectedDate,
      weight: weightVal,
      waist: _includeMeasurements ? double.tryParse(_waistController.text.trim()) : null,
      hips: _includeMeasurements ? double.tryParse(_hipsController.text.trim()) : null,
      thighs: _includeMeasurements ? double.tryParse(_thighsController.text.trim()) : null,
      biceps: _includeMeasurements ? double.tryParse(_bicepsController.text.trim()) : null,
    );

    await BodyMetricsService().logMetrics(metrics);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Body metrics logged successfully!')),
      );
      Navigator.pop(context); // Close the bottom sheet
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header & Date Button (MM DD YYYY)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Log Metrics',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            _formatDisplayDate(_selectedDate),
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Scale Weight Input (Required)
              TextFormField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Scale Weight (lbs)',
                  hintText: 'e.g. 176.0',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Please enter weight';
                  if (double.tryParse(val) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Toggle: Include or Exclude Body Measurements
              Card(
                elevation: 0,
                color: Colors.grey.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text(
                        'Track Body Measurements',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Waist, hips, thighs, biceps (Optional)',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: _includeMeasurements,
                      onChanged: (val) => setState(() => _includeMeasurements = val),
                    ),
                    if (_includeMeasurements) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _waistController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Waist (in)',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _hipsController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Hips (in)',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _thighsController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Thighs (in)',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _bicepsController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Biceps (in)',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _saving ? null : _saveMetrics,
                  child: Text(_saving ? 'Saving...' : 'Save Metrics'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}