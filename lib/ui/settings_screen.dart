import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/machine_config.dart';
import '../models/machine_config_provider.dart';
import '../services/ble_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _periodCtrl;
  late TextEditingController _holeCountCtrl;
  late TextEditingController _rowSpacingCtrl;
  late TextEditingController _fertilizerPerDecareCtrl;
  late TextEditingController _unitCountCtrl;
  late TextEditingController _plantingRowWidthCtrl;

  // Active units states
  late List<bool> _activeUnits;

  // Original config to compare changes
  late MachineConfig _originalConfig;

  @override
  void initState() {
    super.initState();
    _originalConfig = ref.read(machineConfigProvider);

    _periodCtrl = TextEditingController(text: _originalConfig.period.toString());
    _holeCountCtrl = TextEditingController(text: _originalConfig.holeCount.toString());
    _rowSpacingCtrl = TextEditingController(text: _originalConfig.rowSpacing.toString());
    _fertilizerPerDecareCtrl = TextEditingController(text: _originalConfig.fertilizerPerDecare.toString());
    _unitCountCtrl = TextEditingController(text: _originalConfig.unitCount.toString());
    _plantingRowWidthCtrl = TextEditingController(text: _originalConfig.plantingRowWidth.toString());

    _activeUnits = _originalConfig.activeUnits.map((e) => e == 1).toList();
  }

  @override
  void dispose() {
    _periodCtrl.dispose();
    _holeCountCtrl.dispose();
    _rowSpacingCtrl.dispose();
    _fertilizerPerDecareCtrl.dispose();
    _unitCountCtrl.dispose();
    _plantingRowWidthCtrl.dispose();
    super.dispose();
  }

  void _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final bleService = ref.read(bleServiceProvider);

    // Check and send changes
    if (int.parse(_periodCtrl.text) != _originalConfig.period) {
      await bleService.sendSetting('Period', int.parse(_periodCtrl.text));
    }
    if (int.parse(_holeCountCtrl.text) != _originalConfig.holeCount) {
      await bleService.sendSetting('DelikSayisi', int.parse(_holeCountCtrl.text));
    }
    if (int.parse(_rowSpacingCtrl.text) != _originalConfig.rowSpacing) {
      await bleService.sendSetting('SiraUstuMesafe', int.parse(_rowSpacingCtrl.text));
    }
    if (int.parse(_fertilizerPerDecareCtrl.text) != _originalConfig.fertilizerPerDecare) {
      await bleService.sendSetting('DonumeAtilanGubre_gr', int.parse(_fertilizerPerDecareCtrl.text));
    }
    if (int.parse(_unitCountCtrl.text) != _originalConfig.unitCount) {
      await bleService.sendSetting('UniteSayisi', int.parse(_unitCountCtrl.text));
    }
    if (int.parse(_plantingRowWidthCtrl.text) != _originalConfig.plantingRowWidth) {
      await bleService.sendSetting('EkimSiraGen', int.parse(_plantingRowWidthCtrl.text));
    }

    // Check active units
    for (int i = 0; i < 12; i++) {
      int newVal = _activeUnits[i] ? 1 : 0;
      if (newVal != _originalConfig.activeUnits[i]) {
        await bleService.sendSetting('AktifUnite\${i+1}', newVal);
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings Sent to Machine Successfully!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Machine Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSectionTitle('General Parameters'),
            const SizedBox(height: 16),
            _buildNumericField('Period', _periodCtrl),
            _buildNumericField('Hole Count (DelikSayisi)', _holeCountCtrl),
            _buildNumericField('Row Spacing (SiraUstuMesafe)', _rowSpacingCtrl),
            _buildNumericField('Fertilizer/Decare (DonumeAtilanGubre_gr)', _fertilizerPerDecareCtrl),
            _buildNumericField('Unit Count (UniteSayisi)', _unitCountCtrl),
            _buildNumericField('Planting Row Width (EkimSiraGen)', _plantingRowWidthCtrl),

            const SizedBox(height: 24),
            _buildSectionTitle('Active Units Toggle'),
            const SizedBox(height: 16),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 4, offset: const Offset(0, 2))
                    ]
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text('Unit \${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Switch(
                        value: _activeUnits[index],
                        activeTrackColor: Theme.of(context).primaryColor,
                        onChanged: (val) {
                          setState(() {
                            _activeUnits[index] = val;
                          });
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 100), // Space for fab
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveSettings,
        backgroundColor: Theme.of(context).primaryColor,
        icon: const Icon(Icons.save, color: Colors.white),
        label: const Text('Save Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
    );
  }

  Widget _buildNumericField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return 'Required';
          if (int.tryParse(value) == null) return 'Must be a valid integer';
          return null;
        },
      ),
    );
  }
}
