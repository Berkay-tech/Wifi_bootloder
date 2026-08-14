import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/machine_config.dart';
import '../models/machine_config_provider.dart';
import '../services/ble_service.dart';

class CalibrationScreen extends ConsumerStatefulWidget {
  const CalibrationScreen({super.key});

  @override
  ConsumerState<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends ConsumerState<CalibrationScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _wheelDiameterCtrl;
  late TextEditingController _wheelPulseCountCtrl;
  late TextEditingController _ratioCtrl;
  late TextEditingController _motorPulseCountCtrl;
  late TextEditingController _fertilizerCalibrationPowerCtrl;
  late TextEditingController _unitCalibrationPowerCtrl;

  // Original config to compare changes
  late MachineConfig _originalConfig;

  @override
  void initState() {
    super.initState();
    _originalConfig = ref.read(machineConfigProvider);

    _wheelDiameterCtrl = TextEditingController(text: _originalConfig.wheelDiameter.toString());
    _wheelPulseCountCtrl = TextEditingController(text: _originalConfig.wheelPulseCount.toString());
    _ratioCtrl = TextEditingController(text: _originalConfig.ratio.toString());
    _motorPulseCountCtrl = TextEditingController(text: _originalConfig.motorPulseCount.toString());
    _fertilizerCalibrationPowerCtrl = TextEditingController(text: _originalConfig.fertilizerCalibrationPower.toString());
    _unitCalibrationPowerCtrl = TextEditingController(text: _originalConfig.unitCalibrationPower.toString());
  }

  @override
  void dispose() {
    _wheelDiameterCtrl.dispose();
    _wheelPulseCountCtrl.dispose();
    _ratioCtrl.dispose();
    _motorPulseCountCtrl.dispose();
    _fertilizerCalibrationPowerCtrl.dispose();
    _unitCalibrationPowerCtrl.dispose();
    super.dispose();
  }

  void _saveCalibration() async {
    if (!_formKey.currentState!.validate()) return;

    final bleService = ref.read(bleServiceProvider);

    // Check and send changes
    if (int.parse(_wheelDiameterCtrl.text) != _originalConfig.wheelDiameter) {
      await bleService.sendSetting('TekerCapi', int.parse(_wheelDiameterCtrl.text));
    }
    if (int.parse(_wheelPulseCountCtrl.text) != _originalConfig.wheelPulseCount) {
      await bleService.sendSetting('TekerPulseCount', int.parse(_wheelPulseCountCtrl.text));
    }
    if (int.parse(_ratioCtrl.text) != _originalConfig.ratio) {
      await bleService.sendSetting('TahvilOrani', int.parse(_ratioCtrl.text));
    }
    if (int.parse(_motorPulseCountCtrl.text) != _originalConfig.motorPulseCount) {
      await bleService.sendSetting('MotorPulseCount', int.parse(_motorPulseCountCtrl.text));
    }
    if (int.parse(_fertilizerCalibrationPowerCtrl.text) != _originalConfig.fertilizerCalibrationPower) {
      await bleService.sendSetting('GubreKalibrasyonGucu', int.parse(_fertilizerCalibrationPowerCtrl.text));
    }
    if (int.parse(_unitCalibrationPowerCtrl.text) != _originalConfig.unitCalibrationPower) {
      await bleService.sendSetting('UniteKalibrasyonGucu', int.parse(_unitCalibrationPowerCtrl.text));
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Calibration Saved!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Machine Calibration', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSectionTitle('Calibration Parameters'),
            const SizedBox(height: 16),
            _buildNumericField('Wheel Diameter (TekerCapi)', _wheelDiameterCtrl),
            _buildNumericField('Wheel Pulse Count (TekerPulseCount)', _wheelPulseCountCtrl),
            _buildNumericField('Ratio (TahvilOrani)', _ratioCtrl),
            _buildNumericField('Motor Pulse Count (MotorPulseCount)', _motorPulseCountCtrl),
            _buildNumericField('Fertilizer Cal Power (GubreKalibrasyonGucu)', _fertilizerCalibrationPowerCtrl),
            _buildNumericField('Unit Cal Power (UniteKalibrasyonGucu)', _unitCalibrationPowerCtrl),
            const SizedBox(height: 100), // Space for fab
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveCalibration,
        backgroundColor: Theme.of(context).primaryColor,
        icon: const Icon(Icons.build, color: Colors.white),
        label: const Text('Save Calibration', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
