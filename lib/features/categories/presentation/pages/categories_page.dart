import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/category_icon_resolver.dart';
import '../../../../shared/widgets/empty_state_card.dart';
import '../cubit/categories_cubit.dart';
import '../widgets/category_editor_sheet.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.errorMessage != null) {
          return Center(child: Text(state.errorMessage!));
        }

        if (state.categories.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: EmptyStateCard(
              title: 'No categories found',
              message:
                  'Create custom categories to organize expenses your way.',
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          itemBuilder: (context, index) {
            final category = state.categories[index];
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                leading: CircleAvatar(
                  backgroundColor: Color(
                    category.colorValue,
                  ).withValues(alpha: 0.12),
                  child: Icon(
                    categoryIconForName(category.name),
                    color: Color(category.colorValue),
                  ),
                ),
                title: Text(category.name),
                subtitle: Text(
                  category.isDefault ? 'Default category' : 'Custom category',
                ),
                trailing: category.isDefault
                    ? null
                    : PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'edit') {
                            await CategoryEditorSheet.show(
                              context,
                              category: category,
                            );
                          } else {
                            await context
                                .read<CategoriesCubit>()
                                .deleteCategory(category.id);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
              ),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemCount: state.categories.length,
        );
      },
    );
  }
}
