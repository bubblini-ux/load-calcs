import 'package:material_ui/material_ui.dart';
import '../../core/state/progress_controller.dart';
import '../../core/theme/app_theme.dart';
import '../nec_lookup/nec_table_sheet.dart';
import '../release_1_load_calc/load_calc_engine.dart';

class FeederLabScreen extends StatefulWidget {
  final String releaseId;
  final String labId;
  final String labTitle;

  const FeederLabScreen({
    super.key,
    required this.releaseId,
    required this.labId,
    required this.labTitle,
  });

  @override
  State<FeederLabScreen> createState() => _FeederLabScreenState();
}

class _FeederLabScreenState extends State<FeederLabScreen> {
  final _contAmpsCtrl = TextEditingController(text: '96');
  final _nonContAmpsCtrl = TextEditingController(text: '45');
  final _voltageCtrl = TextEditingController(text: '208');
  final _lengthCtrl = TextEditingController(text: '140');

  bool _isThreePhase = true;
  ConductorMaterial _material = ConductorMaterial.copper;
  InsulationTemp _tempRating = InsulationTemp.c75;

  @override
  void dispose() {
    _contAmpsCtrl.dispose();
    _nonContAmpsCtrl.dispose();
    _voltageCtrl.dispose();
    _lengthCtrl.dispose();
    super.dispose();
  }

  double _val(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final result = FeederEngine.calculate(
      continuousAmps: _val(_contAmpsCtrl),
      nonContinuousAmps: _val(_nonContAmpsCtrl),
      voltage: _val(_voltageCtrl),
      isThreePhase: _isThreePhase,
      oneWayLengthFt: _val(_lengthCtrl),
      material: _material,
      tempRating: _tempRating,
    );
    final labKey = '${widget.releaseId}:${widget.labId}';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.labTitle),
        actions: [
          TextButton.icon(
            onPressed: () => showNecTableSheet(context, initialTabIndex: 1),
            icon: const Icon(Icons.table_chart_outlined, color: AppColors.cyan),
            label: const Text(
              'NEC Table',
              style: TextStyle(color: AppColors.cyan),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Feeder & Raceway Inputs (NEC 215.2)',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('1-Phase')),
                      ButtonSegment(value: true, label: Text('3-Phase')),
                    ],
                    selected: {_isThreePhase},
                    onSelectionChanged: (v) =>
                        setState(() => _isThreePhase = v.first),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<ConductorMaterial>(
                    segments: const [
                      ButtonSegment(
                        value: ConductorMaterial.copper,
                        label: Text('Cu'),
                      ),
                      ButtonSegment(
                        value: ConductorMaterial.aluminum,
                        label: Text('Al'),
                      ),
                    ],
                    selected: {_material},
                    onSelectionChanged: (v) =>
                        setState(() => _material = v.first),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<InsulationTemp>(
                    segments: const [
                      ButtonSegment(
                        value: InsulationTemp.c60,
                        label: Text('60°C'),
                      ),
                      ButtonSegment(
                        value: InsulationTemp.c75,
                        label: Text('75°C'),
                      ),
                      ButtonSegment(
                        value: InsulationTemp.c90,
                        label: Text('90°C'),
                      ),
                    ],
                    selected: {_tempRating},
                    onSelectionChanged: (v) =>
                        setState(() => _tempRating = v.first),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _contAmpsCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Continuous Load (125%)',
                      suffixText: 'Amps',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nonContAmpsCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Non-Continuous Load (100%)',
                      suffixText: 'Amps',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _voltageCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Voltage',
                            suffixText: 'Volts',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _lengthCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Feeder Length',
                            suffixText: 'Ft',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: result.isVoltageDropPass
                    ? AppColors.amber
                    : AppColors.failRed,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'FEEDER SIZING OUTPUT',
                        style: AppTypography.mono(
                          fontSize: 12,
                          color: AppColors.amber,
                        ),
                      ),
                      Chip(
                        backgroundColor: (result.isVoltageDropPass
                                ? AppColors.passGreen
                                : AppColors.failRed)
                            .withValues(alpha: 0.16),
                        label: Text(
                          result.isVoltageDropPass
                              ? 'PASS'
                              : '>3% VD Warning',
                          style: AppTypography.mono(
                            fontSize: 11,
                            color: result.isVoltageDropPass
                                ? AppColors.passGreen
                                : AppColors.failRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _row('Design Ampacity (125%+100%)',
                      '${result.designAmps.toStringAsFixed(1)} A'),
                  _row('Conductor Size',
                      '${result.conductorAwg} ${_material.shortLabel} (${result.conductorAmpacity}A)'),
                  _row('EMT Trade Size', result.conduitTradeSize),
                  _row('Feeder OCPD (NEC 240.6)', '${result.ocpdAmps} A'),
                  _row('Voltage Drop',
                      '${result.voltageDropPercent.toStringAsFixed(2)}% (${result.voltageDropVolts.toStringAsFixed(1)} V)'),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    final summary =
                        '${result.conductorAwg} ${_material.shortLabel} in ${result.conduitTradeSize} EMT • ${result.ocpdAmps}A OCPD';
                    progress.saveDeliverable(labKey, summary);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Saved: $summary')),
                    );
                  },
                  child: const Text('Save Deliverable'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    progress.completeLab(labKey);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Feeder worksheet verified & completed.'),
                      ),
                    );
                  },
                  child: const Text('Submit for Check'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: AppTypography.mono(fontSize: 13)),
        ],
      ),
    );
  }
}
