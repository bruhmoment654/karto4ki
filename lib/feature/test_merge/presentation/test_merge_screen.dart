import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quizzerg/feature/test_merge/domain/bloc/test_merge_bloc.dart';
import 'package:quizzerg/feature/test_merge/presentation/test_merge_view.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_entity.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/buttons/app_material_buttons.dart';
import 'package:quizzerg/uikit/dialogs/app_dialog.dart';
import 'package:quizzerg/uikit/fields/karto4ki_text_field.dart';
import 'package:quizzerg/uikit/snackbars/snack_controller.dart';

class TestMergeScreen extends StatefulWidget {
  const TestMergeScreen({super.key});

  @override
  State<TestMergeScreen> createState() => _TestMergeScreenState();
}

class _TestMergeScreenState extends State<TestMergeScreen>
    implements ITestMergeViewModel {
  @override
  StateStreamable<TestMergeState> get testMergeState =>
      context.read<TestMergeBloc>();

  @override
  Widget build(BuildContext context) {
    return BlocListener<TestMergeBloc, TestMergeState>(
      listener: (context, state) {
        if (state is TestMergeState$Success) {
          SnackController.show(context, context.l10n.testMergeSuccessMessage);
          context.router.maybePop(true);
        }
      },
      child: TestMergeView(viewModel: this),
    );
  }

  @override
  void onTestToggled(TestEntity test) {
    context.read<TestMergeBloc>().add(
      TestMergeEvent.testToggled(testId: test.id),
    );
  }

  @override
  void onMergePressed() {
    _showTitleDialog();
  }

  @override
  void onBackPressed() {
    context.router.maybePop();
  }

  void _showTitleDialog() {
    final titleController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AppDialog(
        title: Text(context.l10n.testMergeNewTestTitle),
        content: Karto4kiTextField(
          controller: titleController,
          hintText: context.l10n.testMergeNewTestTitle,
          autofocus: true,
        ),
        actions: [
          AppTextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.testsListDeleteDialogCancel),
          ),
          AppFilledButton(
            onPressed: () {
              final title = titleController.text.trim();
              if (title.isNotEmpty) {
                context.read<TestMergeBloc>().add(
                  TestMergeEvent.mergeConfirmed(title: title),
                );
                Navigator.of(dialogContext).pop();
              }
            },
            child: Text(context.l10n.testMergeConfirmButton),
          ),
        ],
      ),
    );
  }
}

/// ViewModel интерфейс для экрана объединения тестов.
abstract interface class ITestMergeViewModel {
  /// Состояние объединения тестов.
  StateStreamable<TestMergeState> get testMergeState;

  void onTestToggled(TestEntity test);

  void onMergePressed();

  void onBackPressed();
}
