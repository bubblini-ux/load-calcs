import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';
import 'nec_table_sheet.dart';

class NecLookupScreen extends StatelessWidget {
  const NecLookupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('NEC 2023 Lookup'),
          bottom: const TabBar(
            indicatorColor: AppColors.amber,
            labelColor: AppColors.amber,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [
              Tab(text: 'Articles'),
              Tab(text: 'Table 310.16'),
              Tab(text: '250.66 / 250.122'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            NecArticlesBrowser(),
            NecAmpacityTableView(),
            NecGroundingTablesView(),
          ],
        ),
      ),
    );
  }
}
