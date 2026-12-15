import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../design_system/gleam_surfaces.dart';
import '../../design_system/gleamlist_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../domain/department.dart';
import 'shopping_labels.dart';

class DepartmentOrderPage extends ConsumerWidget {
  const DepartmentOrderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    Future<void> move(DepartmentId id, int position) async {
      try {
        await ref.read(shoppingRepositoryProvider).moveDepartment(id, position);
      } on Exception {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(strings.shoppingError)));
        }
      }
    }

    final style = GleamStyle.of(context);
    return GleamSubpage(
      title: strings.departmentOrder,
      icon: Icons.reorder,
      body: ref
          .watch(shoppingListProvider)
          .when(
            loading: () => Center(
              child: CircularProgressIndicator(
                semanticsLabel: strings.shoppingLoading,
              ),
            ),
            error: (_, _) =>
                GleamNotice(strings.shoppingError, icon: Icons.error_outline),
            data: (list) {
              final ids = list.departments
                  .map((row) => row.id)
                  .where((id) => id != DepartmentId.other)
                  .toList();
              return ReorderableListView.builder(
                buildDefaultDragHandles: false,
                itemCount: ids.length,
                padding: const EdgeInsets.fromLTRB(2, 4, 2, 18),
                footer: GleamCard(
                  child: GleamTile(
                    title: strings.depOther,
                    icon: Icons.grid_view_rounded,
                    tint: style.department(DepartmentId.other),
                  ),
                ),
                onReorder: (oldIndex, newIndex) => move(
                  ids[oldIndex],
                  newIndex > oldIndex ? newIndex - 1 : newIndex,
                ),
                itemBuilder: (_, index) {
                  final id = ids[index];
                  return GleamCard(
                    key: ValueKey(id),
                    child: GleamTile(
                      title: strings.departmentName(id),
                      leading: ReorderableDragStartListener(
                        index: index,
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: GleamBadge(
                              Icons.drag_handle,
                              tint: style.department(id),
                            ),
                          ),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: strings.moveUp,
                            icon: const Icon(Icons.arrow_upward),
                            onPressed: index > 0
                                ? () => move(id, index - 1)
                                : null,
                          ),
                          IconButton(
                            tooltip: strings.moveDown,
                            icon: const Icon(Icons.arrow_downward),
                            onPressed: index + 1 < ids.length
                                ? () => move(id, index + 1)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
    );
  }
}
