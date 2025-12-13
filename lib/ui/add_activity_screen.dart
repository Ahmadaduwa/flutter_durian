import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/activity_model.dart';
import '../services/database_helper.dart';
import '../utils/app_localizations.dart';

class AddActivityScreen extends StatefulWidget {
  const AddActivityScreen({super.key});

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _notesController = TextEditingController(); // Added notes controller

  String _selectedActivity = 'Fertilizing';
  final List<String> _activityTypes = [
    'Fertilizing',
    'Spraying Chemicals',
    'Watering',
    'Disease Checking',
    'Harvesting',
    'Pruning',
  ];

  String? _selectedInput;
  final Map<String, List<String>> _inputSuggestions = {
    'Fertilizing': [
      'NPK 15-15-15',
      'NPK 8-24-24',
      'NPK 13-13-21',
      'Organic Manure',
      'Urea 46-0-0',
    ],
    'Spraying Chemicals': [
      'Abamectin',
      'Cypermethrin',
      'Mancozeb',
      'Metalaxyl',
      'Copper Oxychloride',
    ],
    'Watering': ['Sprinkler System', 'Manual Hose', 'Drip Irrigation'],
    'Disease Checking': ['Visual Inspection', 'Leaf Sampling'],
    'Harvesting': ['Durian Fruit'],
    'Pruning': ['Branch Pruning', 'Flower Thinning'],
  };

  String _selectedUnit = 'kg';
  final Map<String, List<String>> _unitOptions = {
    'Fertilizing': ['kg', 'grams', 'bags'],
    'Spraying Chemicals': ['liters', 'ml', 'tanks'],
    'Watering': ['liters', 'minutes', 'hours'],
    'Disease Checking': ['trees', 'hours'],
    'Harvesting': ['kg', 'fruits'],
    'Pruning': ['trees', 'branches'],
  };

  DateTime _selectedDate = DateTime.now();
  final _inputController = TextEditingController(); // For custom input

  @override
  void initState() {
    super.initState();
    _updateDefaults();
  }

  void _updateDefaults() {
    // Set defaults based on activity type
    setState(() {
      _selectedInput = null; // Clear input selection
      _inputController.clear();

      final units = _unitOptions[_selectedActivity];
      if (units != null && units.isNotEmpty) {
        _selectedUnit = units.first;
      }
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _inputController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.green,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveActivity() async {
    if (_formKey.currentState!.validate()) {
      final inputName = _inputController.text.isNotEmpty
          ? _inputController.text
          : (_selectedInput ?? 'N/A');

      final activity = ActivityModel(
        activityType: _selectedActivity,
        inputName: inputName,
        quantity: double.tryParse(_quantityController.text) ?? 0.0,
        unit: _selectedUnit,
        timestamp: _selectedDate.millisecondsSinceEpoch,
        notes: _notesController.text, // Save notes
      );

      await DatabaseHelper().insertActivity(activity);

      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine input suggestions for current activity
    final suggestions = _inputSuggestions[_selectedActivity] ?? [];
    final units = _unitOptions[_selectedActivity] ?? ['units'];

    return ValueListenableBuilder<String>(
      valueListenable: AppLocalizations.languageNotifier,
      builder: (context, lang, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            title: Text(
              AppLocalizations.get('log_activity'),
              style: GoogleFonts.outfit(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date Picker
                  _buildLabel(AppLocalizations.get('date')),
                  InkWell(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('yyyy-MM-dd').format(_selectedDate),
                            style: GoogleFonts.outfit(fontSize: 16),
                          ),
                          const Icon(Icons.calendar_today, color: Colors.green),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Activity Type Dropdown
                  _buildLabel(AppLocalizations.get('activity_type')),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedActivity,
                        isExpanded: true,
                        items: _activityTypes.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            // TODO: Map 'value' to localized string using a helper if strictly needed,
                            // but for now, we rely on the internal logic. Ideally, we should show localized text.
                            // Quick fix: Map logic or use AppLocalizations.get('act_${value.lower}')
                            child: Text(
                              _getLocalizedActivityName(value),
                              style: GoogleFonts.outfit(),
                            ),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            _selectedActivity = newValue!;
                            _updateDefaults();
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Input Name (Combo Box behavior: Dropdown + Text Field)
                  _buildLabel(AppLocalizations.get('input_name')),
                  if (suggestions.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          hint: Text(
                            AppLocalizations.get('select_standard_formula'),
                            style: GoogleFonts.outfit(color: Colors.grey),
                          ),
                          value: _selectedInput,
                          isExpanded: true,
                          items: suggestions.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value, style: GoogleFonts.outfit()),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            setState(() {
                              _selectedInput = newValue;
                              _inputController.text = newValue!;
                            });
                          },
                        ),
                      ),
                    ),
                  TextFormField(
                    controller: _inputController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required'; // Could localize error msg too
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: AppLocalizations.get('or_type_custom'),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Quantity and Unit
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel(AppLocalizations.get('quantity')),
                            TextFormField(
                              controller: _quantityController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel(AppLocalizations.get('unit')),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedUnit,
                                  isExpanded: true,
                                  items: units.map((String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(
                                        value,
                                        style: GoogleFonts.outfit(),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (newValue) {
                                    setState(() {
                                      _selectedUnit = newValue!;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Notes Field
                  _buildLabel(AppLocalizations.get('notes')),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: AppLocalizations.get('optional_details'),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _saveActivity,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.get('save_log'),
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getLocalizedActivityName(String type) {
    switch (type) {
      case 'Fertilizing':
        return AppLocalizations.get('act_fertilizing');
      case 'Spraying Chemicals':
        return AppLocalizations.get('act_spraying');
      case 'Watering':
        return AppLocalizations.get('act_watering');
      case 'Disease Checking':
        return AppLocalizations.get('act_disease_check');
      case 'Harvesting':
        return AppLocalizations.get('act_harvesting');
      case 'Pruning':
        return AppLocalizations.get('act_pruning');
      default:
        return type;
    }
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.grey[700],
        ),
      ),
    );
  }
}
