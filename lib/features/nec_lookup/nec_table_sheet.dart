import 'package:material_ui/material_ui.dart';
import '../../core/data/nec_tables.dart';
import '../../core/theme/app_theme.dart';

Future<void> showNecTableSheet(
  BuildContext context, {
  String initialQuery = '',
  int initialTabIndex = 0,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      side: BorderSide(color: AppColors.border),
    ),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (context, scrollController) => _NecTableSheetBody(
        initialQuery: initialQuery,
        initialTabIndex: initialTabIndex,
        scrollController: scrollController,
      ),
    ),
  );
}

class _NecTableSheetBody extends StatelessWidget {
  final String initialQuery;
  final int initialTabIndex;
  final ScrollController scrollController;

  const _NecTableSheetBody({
    required this.initialQuery,
    required this.initialTabIndex,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: initialTabIndex.clamp(0, 2),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(
              children: [
                const Icon(Icons.menu_book_outlined, color: AppColors.cyan),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'NEC 2023 Quick Reference',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close NEC Reference',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const TabBar(
            indicatorColor: AppColors.amber,
            labelColor: AppColors.amber,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [
              Tab(text: 'Articles'),
              Tab(text: 'Table 310.16'),
              Tab(text: '250.66 / 250.122'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                NecArticlesBrowser(
                  initialQuery: initialQuery,
                  scrollController: scrollController,
                ),
                const NecAmpacityTableView(),
                const NecGroundingTablesView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NecArticlesBrowser extends StatefulWidget {
  final String initialQuery;
  final ScrollController? scrollController;

  const NecArticlesBrowser({
    super.key,
    this.initialQuery = '',
    this.scrollController,
  });

  @override
  State<NecArticlesBrowser> createState() => _NecArticlesBrowserState();
}

class _NecArticlesBrowserState extends State<NecArticlesBrowser> {
  late final TextEditingController _searchCtrl;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _searchCtrl = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalized = _query.trim().toLowerCase();
    final filtered = NecTables.articles.where((item) {
      if (normalized.isEmpty) return true;
      return item.article.toLowerCase().contains(normalized) ||
          item.title.toLowerCase().contains(normalized) ||
          item.summary.toLowerCase().contains(normalized);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search NEC article (e.g. 220, 240.21, 250.66)...',
              prefixIcon: const Icon(Icons.search, color: AppColors.cyan),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.clear),
                    ),
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text(
                    'No matching NEC articles found.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  controller: widget.scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final ref = filtered[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.cyan.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: AppColors.cyan.withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Text(
                                    ref.article,
                                    style: AppTypography.mono(
                                      fontSize: 12,
                                      color: AppColors.cyan,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    ref.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Text(
                                  'Rel ${ref.releaseStage}',
                                  style: AppTypography.mono(
                                    fontSize: 11,
                                    color: AppColors.amber,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              ref.summary,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class NecAmpacityTableView extends StatelessWidget {
  const NecAmpacityTableView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'NEC Table 310.16 (30°C Ambient) & Annex C EMT Fill',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 4),
        const Text(
          'Copper / Aluminum ampacity at 60°C, 75°C, and 90°C.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: const WidgetStatePropertyAll(AppColors.surface),
            border: TableBorder.all(color: AppColors.border),
            columns: const [
              DataColumn(label: Text('Size')),
              DataColumn(label: Text('Cu 60°')),
              DataColumn(label: Text('Cu 75°')),
              DataColumn(label: Text('Cu 90°')),
              DataColumn(label: Text('Al 75°')),
              DataColumn(label: Text('EMT 3W')),
              DataColumn(label: Text('EMT 4W')),
            ],
            rows: NecTables.conductors.map((c) {
              return DataRow(
                cells: [
                  DataCell(Text(c.awg, style: AppTypography.mono(color: AppColors.amber))),
                  DataCell(Text('${c.cu60}A', style: AppTypography.mono())),
                  DataCell(Text('${c.cu75}A', style: AppTypography.mono(color: AppColors.cyan))),
                  DataCell(Text('${c.cu90}A', style: AppTypography.mono())),
                  DataCell(Text(c.al75 == 0 ? '—' : '${c.al75}A', style: AppTypography.mono())),
                  DataCell(Text(c.emt3Cond, style: AppTypography.mono())),
                  DataCell(Text(c.emt4Cond, style: AppTypography.mono())),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class NecGroundingTablesView extends StatelessWidget {
  const NecGroundingTablesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'NEC Table 250.66 — Grounding Electrode Conductor (GEC)',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 8),
        ...NecTables.gecTable.map(
          (row) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text('Service Cu: ${row.maxServiceCuAwg}'),
              trailing: Text(
                'Cu ${row.gecCopperAwg} • Al ${row.gecAluminumAwg}',
                style: AppTypography.mono(fontSize: 12, color: AppColors.cyan),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'NEC Table 250.122 — Equipment Grounding Conductor (EGC)',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 8),
        ...NecTables.egcTable.map(
          (row) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(
                'OCPD <= ${row.maxOcpdAmps} A',
                style: AppTypography.mono(fontSize: 14),
              ),
              trailing: Text(
                'Cu ${row.egcCopperAwg} • Al ${row.egcAluminumAwg}',
                style: AppTypography.mono(fontSize: 12, color: AppColors.passGreen),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
