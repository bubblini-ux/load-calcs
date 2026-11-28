import 'package:material_ui/material_ui.dart';
import '../../core/data/nec_tables.dart';
import '../../core/state/progress_controller.dart';
import '../../core/theme/app_theme.dart';
import '../nec_lookup/nec_table_sheet.dart';
import '../release_1_load_calc/load_calc_engine.dart';

class GroundingLabScreen extends StatefulWidget {
  final String releaseId;
  final String labId;
  final String labTitle;

  const GroundingLabScreen({
    super.key,
    required this.releaseId,
    required this.labId,
    required this.labTitle,
  });

  @override
  State<GroundingLabScreen> createState() => _GroundingLabScreenState();
}

class _GroundingLabScreenState extends State<GroundingLabScreen> {
  int _serviceIndex = 2; // 2/0 or 3/0 AWG Cu
  int _ocpdAmps = 200;
  final _ohmsCtrl = TextEditingController(text: '18.5');

  @override
  void dispose() {
    _ohmsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final gec = GroundingEngine.lookupGec(_serviceIndex);
    final egc = GroundingEngine.lookupEgc(_ocpdAmps);
    final ohms = double.tryParse(_ohmsCtrl.text.trim()) ?? 999.0;
    final rodPass = GroundingEngine.isSingleRodCompliant(ohms);
    final labKey = '${widget.releaseId}:${widget.labId}';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.labTitle),
        actions: [
          TextButton.icon(
            onPressed: () => showNecTableSheet(context, initialTabIndex: 2),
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
                    'Modules X-A to X-E: GEC / EGC & Electrode Test',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _serviceIndex,
                    decoration: const InputDecoration(
                      labelText: 'Service-Entrance Conductor (Table 250.66)',
                    ),
                    items: [
                      for (var i = 0; i < NecTables.gecTable.length; i++)
                        DropdownMenuItem(
                          value: i,
                          child: Text(NecTables.gecTable[i].maxServiceCuAwg),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _serviceIndex = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _ocpdAmps,
                    decoration: const InputDecoration(
                      labelText: 'Feeder / Branch OCPD (Table 250.122)',
                    ),
                    items: NecTables.egcTable
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.maxOcpdAmps,
                            child: Text('${e.maxOcpdAmps} Amps'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _ocpdAmps = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ohmsCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Measured Ground Rod Resistance',
                      suffixText: 'Ohms',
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
                color: rodPass ? AppColors.amber : AppColors.failRed,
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
                        'GROUNDING SYSTEM OUTPUT',
                        style: AppTypography.mono(
                          fontSize: 12,
                          color: AppColors.amber,
                        ),
                      ),
                      Chip(
                        backgroundColor: (rodPass
                                ? AppColors.passGreen
                                : AppColors.failRed)
                            .withValues(alpha: 0.16),
                        label: Text(
                          rodPass ? '<= 25 Ω PASS' : 'Add Supplemental Rod',
                          style: AppTypography.mono(
                            fontSize: 11,
                            color: rodPass
                                ? AppColors.passGreen
                                : AppColors.failRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _row('GEC (NEC 250.66)',
                      '${gec.gecCopperAwg} Cu / ${gec.gecAluminumAwg} Al'),
                  _row('EGC (NEC 250.122)',
                      '${egc.egcCopperAwg} Cu / ${egc.egcAluminumAwg} Al'),
                  _row('NEC 250.53(A)(2)',
                      rodPass
                          ? 'Single rod verified (${ohms.toStringAsFixed(1)} Ω)'
                          : 'Exceeds 25 Ω — 2nd rod >= 6 ft required'),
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
                        'GEC ${gec.gecCopperAwg} Cu • EGC ${egc.egcCopperAwg} Cu • ${ohms.toStringAsFixed(1)} Ω';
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
                        content: Text('Grounding design check saved.'),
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
