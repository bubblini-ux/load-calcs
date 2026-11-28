import 'package:material_ui/material_ui.dart';
import '../../core/state/progress_controller.dart';
import '../../core/theme/app_theme.dart';
import '../nec_lookup/nec_table_sheet.dart';
import '../release_1_load_calc/load_calc_engine.dart';

class OcpdLabScreen extends StatefulWidget {
  final String releaseId;
  final String labId;
  final String labTitle;

  const OcpdLabScreen({
    super.key,
    required this.releaseId,
    required this.labId,
    required this.labTitle,
  });

  @override
  State<OcpdLabScreen> createState() => _OcpdLabScreenState();
}

class _OcpdLabScreenState extends State<OcpdLabScreen> {
  final _loadAmpsCtrl = TextEditingController(text: '145');
  final _faultKaicCtrl = TextEditingController(text: '42');
  final _deviceAicCtrl = TextEditingController(text: '65');
  final _feederOcpdCtrl = TextEditingController(text: '400');
  bool _isContinuous = true;
  bool _isTimeDelayFuse = true;

  @override
  void dispose() {
    _loadAmpsCtrl.dispose();
    _faultKaicCtrl.dispose();
    _deviceAicCtrl.dispose();
    _feederOcpdCtrl.dispose();
    super.dispose();
  }

  double _val(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final result = OcpdEngine.evaluate(
      loadAmps: _val(_loadAmpsCtrl),
      isContinuous: _isContinuous,
      availableFaultKaic: _val(_faultKaicCtrl),
      deviceAicKaic: _val(_deviceAicCtrl),
      feederOcpdAmps: _val(_feederOcpdCtrl),
    );
    final labKey = '${widget.releaseId}:${widget.labId}';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.labTitle),
        actions: [
          TextButton.icon(
            onPressed: () =>
                showNecTableSheet(context, initialQuery: '240'),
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
                    'Module IX-A: OCPD, AIC & Tap Rules',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Time-Delay Fuse')),
                      ButtonSegment(value: false, label: Text('Circuit Breaker')),
                    ],
                    selected: {_isTimeDelayFuse},
                    onSelectionChanged: (v) =>
                        setState(() => _isTimeDelayFuse = v.first),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Continuous (125%)')),
                      ButtonSegment(value: false, label: Text('Non-Continuous')),
                    ],
                    selected: {_isContinuous},
                    onSelectionChanged: (v) =>
                        setState(() => _isContinuous = v.first),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _loadAmpsCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Calculated Load Current',
                      suffixText: 'Amps',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _faultKaicCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Available Fault',
                            suffixText: 'kAIC',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _deviceAicCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Device Rating',
                            suffixText: 'kAIC',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _feederOcpdCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Upstream Feeder OCPD (Tap Rules)',
                      suffixText: 'Amps',
                    ),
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
                color: result.isAicCompliant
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
                        'OCPD SELECTION OUTPUT',
                        style: AppTypography.mono(
                          fontSize: 12,
                          color: AppColors.amber,
                        ),
                      ),
                      Chip(
                        backgroundColor: (result.isAicCompliant
                                ? AppColors.passGreen
                                : AppColors.failRed)
                            .withValues(alpha: 0.16),
                        label: Text(
                          result.isAicCompliant ? 'AIC PASS' : 'AIC FAIL',
                          style: AppTypography.mono(
                            fontSize: 11,
                            color: result.isAicCompliant
                                ? AppColors.passGreen
                                : AppColors.failRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _row('Min Required OCPD',
                      '${result.requiredOcpdAmps.toStringAsFixed(1)} A'),
                  _row('Standard NEC 240.6(A)',
                      '${result.standardOcpdAmps} A (${_isTimeDelayFuse ? 'Class J/RK5 Fuse' : 'MCCB'})'),
                  _row('10-Ft Tap Min (NEC 240.21(B)(1))',
                      '${result.min10FtTapAmpacity.toStringAsFixed(1)} A'),
                  _row('25-Ft Tap Min (NEC 240.21(B)(2))',
                      '${result.min25FtTapAmpacity.toStringAsFixed(1)} A'),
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
                        '${result.standardOcpdAmps}A OCPD • AIC ${result.isAicCompliant ? 'PASS' : 'FAIL'}';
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
                    if (result.isAicCompliant) {
                      progress.completeLab(labKey);
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          result.isAicCompliant
                              ? 'OCPD & AIC lab check passed.'
                              : 'AIC rating is below available fault current (NEC 110.9).',
                        ),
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
          Flexible(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Text(value, style: AppTypography.mono(fontSize: 13)),
        ],
      ),
    );
  }
}
