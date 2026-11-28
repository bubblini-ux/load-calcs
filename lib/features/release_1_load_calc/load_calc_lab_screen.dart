import 'package:material_ui/material_ui.dart';
import '../../core/state/progress_controller.dart';
import '../../core/theme/app_theme.dart';
import '../nec_lookup/nec_table_sheet.dart';
import 'load_calc_engine.dart';

class LoadCalcLabScreen extends StatefulWidget {
  final String releaseId;
  final String labId;
  final String labTitle;

  const LoadCalcLabScreen({
    super.key,
    this.releaseId = 'release_1',
    this.labId = 'load-calc',
    this.labTitle = 'Load Calculation & Feeder Lab',
  });

  @override
  State<LoadCalcLabScreen> createState() => _LoadCalcLabScreenState();
}

class _LoadCalcLabScreenState extends State<LoadCalcLabScreen> {
  final _sqftCtrl = TextEditingController(text: '2400');
  final _smallAppCtrl = TextEditingController(text: '2');
  final _laundryCtrl = TextEditingController(text: '1');
  final _nonContCtrl = TextEditingController(text: '12000');
  final _continuousCtrl = TextEditingController(text: '4800');
  final _voltageCtrl = TextEditingController(text: '240');
  final _lengthCtrl = TextEditingController(text: '85');

  int _step = 2;
  bool _isThreePhase = false;
  ConductorMaterial _material = ConductorMaterial.copper;
  InsulationTemp _tempRating = InsulationTemp.c75;
  bool _isContinuous = true;

  @override
  void dispose() {
    _sqftCtrl.dispose();
    _smallAppCtrl.dispose();
    _laundryCtrl.dispose();
    _nonContCtrl.dispose();
    _continuousCtrl.dispose();
    _voltageCtrl.dispose();
    _lengthCtrl.dispose();
    super.dispose();
  }

  double _parseDouble(TextEditingController ctrl) =>
      double.tryParse(ctrl.text.trim()) ?? 0;

  int _parseInt(TextEditingController ctrl) =>
      int.tryParse(ctrl.text.trim()) ?? 0;

  LoadCalcResult _computeResult() {
    return LoadCalcEngine.calculate(
      LoadCalcInput(
        floorAreaSqFt: _parseDouble(_sqftCtrl),
        smallAppCircuits: _parseInt(_smallAppCtrl),
        laundryCircuits: _parseInt(_laundryCtrl),
        nonContinuousVa: _parseDouble(_nonContCtrl),
        continuousVa: _parseDouble(_continuousCtrl),
        voltage: _parseDouble(_voltageCtrl),
        isThreePhase: _isThreePhase,
        oneWayLengthFt: _parseDouble(_lengthCtrl),
        material: _material,
        tempRating: _tempRating,
        applyContinuousFactor: _isContinuous,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _computeResult();
    final progress = ProgressScope.of(context);
    final labKey = '${widget.releaseId}:${widget.labId}';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.labTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () =>
                  showNecTableSheet(context, initialTabIndex: 1),
              icon: const Icon(Icons.table_chart_outlined, color: AppColors.cyan),
              label: const Text(
                'NEC Table',
                style: TextStyle(color: AppColors.cyan),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _StepHeaderBar(
            currentStep: _step,
            totalSteps: 4,
            onStepSelected: (next) => setState(() => _step = next),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'System & Conductor Parameters',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ToggleLabel('Phase Configuration'),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('1-Phase')),
                        ButtonSegment(value: true, label: Text('3-Phase')),
                      ],
                      selected: {_isThreePhase},
                      onSelectionChanged: (values) {
                        setState(() {
                          _isThreePhase = values.first;
                          if (_isThreePhase && _voltageCtrl.text == '240') {
                            _voltageCtrl.text = '208';
                          } else if (!_isThreePhase &&
                              _voltageCtrl.text == '208') {
                            _voltageCtrl.text = '240';
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ToggleLabel('Conductor Material'),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ConductorMaterial>(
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
                  ),
                  const SizedBox(height: 12),
                  _ToggleLabel('Terminal Temperature Rating (NEC 110.14(C))'),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<InsulationTemp>(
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
                  ),
                  const SizedBox(height: 12),
                  _ToggleLabel('Load Duty Cycle'),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          label: Text('Continuous (125%)'),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text('Non-Continuous'),
                        ),
                      ],
                      selected: {_isContinuous},
                      onSelectionChanged: (v) =>
                          setState(() => _isContinuous = v.first),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _UnitNumberField(
                          controller: _voltageCtrl,
                          label: 'System Voltage',
                          unit: 'Volts',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _UnitNumberField(
                          controller: _lengthCtrl,
                          label: 'One-Way Run',
                          unit: 'Ft',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  _UnitNumberField(
                    controller: _sqftCtrl,
                    label: 'Floor Area (3 VA / sq ft)',
                    unit: 'sq ft',
                    onChanged: (_) => setState(() {}),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _UnitNumberField(
                          controller: _smallAppCtrl,
                          label: 'Small Appl. Ckts',
                          unit: 'ea',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _UnitNumberField(
                          controller: _laundryCtrl,
                          label: 'Laundry Ckts',
                          unit: 'ea',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  _UnitNumberField(
                    controller: _nonContCtrl,
                    label: 'Non-Continuous Appliances',
                    unit: 'VA',
                    onChanged: (_) => setState(() {}),
                  ),
                  _UnitNumberField(
                    controller: _continuousCtrl,
                    label: 'Continuous Loads',
                    unit: 'VA',
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _LiveOutputBanner(
            result: result,
            material: _material,
            tempRating: _tempRating,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    final summary =
                        'Demand ${result.totalDemandKva.toStringAsFixed(1)} kVA • '
                        '${result.conductorAwg} ${_material.shortLabel} • '
                        '${result.conduitTradeSize} EMT • '
                        'VD ${result.voltageDropPercent.toStringAsFixed(2)}%';
                    progress.saveDeliverable(labKey, summary);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Deliverable saved: $summary')),
                    );
                  },
                  child: const Text('Save Deliverable'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => _submitForCheck(context, progress, labKey, result),
                  child: const Text('Submit for Check'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitForCheck(
    BuildContext context,
    ProgressController progress,
    String labKey,
    LoadCalcResult result,
  ) {
    final summary =
        '${result.totalDemandKva.toStringAsFixed(1)} kVA | '
        '${result.requiredAmps.toStringAsFixed(1)} A | '
        '${result.conductorAwg} ${_material.shortLabel}';
    progress.saveDeliverable(labKey, summary);
    if (result.isVoltageDropPass && result.requiredAmps > 0) {
      progress.completeLab(labKey);
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  result.isVoltageDropPass
                      ? Icons.check_circle
                      : Icons.warning_amber_rounded,
                  color: result.isVoltageDropPass
                      ? AppColors.passGreen
                      : AppColors.failRed,
                ),
                const SizedBox(width: 8),
                Text(
                  result.isVoltageDropPass
                      ? 'NEC 220 & 310.16 Check Passed'
                      : 'Voltage Drop Exceeds 3% Target',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '• Connected Load: ${result.connectedLoadVa.toStringAsFixed(0)} VA\n'
              '• Demand Load: ${result.totalDemandKva.toStringAsFixed(2)} kVA '
              '(${result.requiredAmps.toStringAsFixed(1)} A)\n'
              '• Conductor: ${result.conductorAwg} ${_material.shortLabel} '
              '(${result.conductorAmpacity} A @ ${_tempRating.label})\n'
              '• Conduit: ${result.conduitTradeSize} EMT • '
              'Service OCPD: ${result.recommendedServiceAmps} A\n'
              '• Voltage Drop: ${result.voltageDropPercent.toStringAsFixed(2)}% '
              '(${result.voltageDropVolts.toStringAsFixed(1)} V)',
              style: AppTypography.mono(fontSize: 13),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepHeaderBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final ValueChanged<int> onStepSelected;

  const _StepHeaderBar({
    required this.currentStep,
    required this.totalSteps,
    required this.onStepSelected,
  });

  static const _stepLabels = [
    '1. Connected',
    '2. Demand',
    '3. Conductor',
    '4. VD Check',
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Step $currentStep of $totalSteps',
                  style: AppTypography.mono(
                    fontSize: 13,
                    color: AppColors.amber,
                  ),
                ),
                Text(
                  _stepLabels[(currentStep - 1).clamp(0, 3)],
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 1; i <= totalSteps; i++) ...[
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => onStepSelected(i),
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: i <= currentStep
                              ? AppColors.amber
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                  if (i < totalSteps) const SizedBox(width: 6),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleLabel extends StatelessWidget {
  final String text;
  const _ToggleLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _UnitNumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String unit;
  final ValueChanged<String> onChanged;

  const _UnitNumberField({
    required this.controller,
    required this.label,
    required this.unit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: onChanged,
        style: AppTypography.mono(fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
        ),
      ),
    );
  }
}

class _LiveOutputBanner extends StatelessWidget {
  final LoadCalcResult result;
  final ConductorMaterial material;
  final InsulationTemp tempRating;

  const _LiveOutputBanner({
    required this.result,
    required this.material,
    required this.tempRating,
  });

  @override
  Widget build(BuildContext context) {
    final pass = result.isVoltageDropPass;
    final badgeColor = pass ? AppColors.passGreen : AppColors.failRed;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: pass ? AppColors.amber : AppColors.failRed,
          width: 1.5,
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
                  'LIVE NEC 220 OUTPUT',
                  style: AppTypography.mono(
                    fontSize: 12,
                    color: AppColors.amber,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: badgeColor),
                  ),
                  child: Text(
                    pass ? 'PASS' : '>3% VD Warning',
                    style: AppTypography.mono(
                      fontSize: 11,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _OutputRow(
              label: 'Calculated Demand Load',
              value:
                  '${result.totalDemandKva.toStringAsFixed(2)} kVA (${result.totalDemandVa.toStringAsFixed(0)} VA)',
              valueColor: AppColors.textPrimary,
            ),
            _OutputRow(
              label: 'Service Current',
              value: '${result.requiredAmps.toStringAsFixed(1)} Amps',
              valueColor: AppColors.cyan,
            ),
            _OutputRow(
              label: 'Required Conductor Size',
              value:
                  '${result.conductorAwg} ${material.shortLabel} (${result.conductorAmpacity}A @ ${tempRating.label})',
              valueColor: AppColors.amber,
            ),
            _OutputRow(
              label: 'Conduit Trade Size (EMT)',
              value: result.conduitTradeSize,
              valueColor: AppColors.textPrimary,
            ),
            _OutputRow(
              label: 'Voltage Drop',
              value:
                  '${result.voltageDropPercent.toStringAsFixed(2)}% (${result.voltageDropVolts.toStringAsFixed(1)} V)',
              valueColor: badgeColor,
            ),
            const Divider(height: 20),
            _OutputRow(
              label: 'Recommended Service / OCPD',
              value: '${result.recommendedServiceAmps} Amps',
              valueColor: AppColors.passGreen,
              isLarge: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _OutputRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool isLarge;

  const _OutputRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: AppTypography.mono(
              fontSize: isLarge ? 16 : 13,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
