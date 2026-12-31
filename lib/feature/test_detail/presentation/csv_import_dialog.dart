import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:quizzerg/core/bloc/state_streamable_builder.dart';
import 'package:quizzerg/feature/test_detail/domain/bloc/csv_import_bloc.dart';
import 'package:quizzerg/feature/test_detail/presentation/test_detail_screen.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/buttons/app_material_buttons.dart';
import 'package:quizzerg/uikit/buttons/karto4ki_button.dart';
import 'package:quizzerg/uikit/dialogs/app_dialog.dart';
import 'package:quizzerg/uikit/fields/karto4ki_text_field.dart';
import 'package:quizzerg/uikit/shape/shape_plate.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';

/// Диалог выбора файлов и разделителя для импорта CSV.
///
/// Черновик живёт в [CsvImportBloc] — диалог только показывает состояние
/// и шлёт события. Возвращает `true`, если пользователь подтвердил импорт.
class CsvImportDialog extends StatefulWidget {
  final ITestDetailViewModel viewModel;

  const CsvImportDialog({required this.viewModel, super.key});

  @override
  State<CsvImportDialog> createState() => _CsvImportDialogState();
}

class _CsvImportDialogState extends State<CsvImportDialog> {
  late final TextEditingController _delimiterController;

  @override
  void initState() {
    super.initState();
    _delimiterController = TextEditingController(
      text: widget.viewModel.csvImportState.state.delimiter,
    );
  }

  @override
  void dispose() {
    _delimiterController.dispose();
    super.dispose();
  }

  String _baseName(String path) {
    final separator = path.contains(r'\') ? r'\' : '/';
    return path.split(separator).last;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return StateStreamableBuilder<CsvImportState>(
      bloc: widget.viewModel.csvImportState,
      builder: (context, state) => AppDialog(
        title: _DialogTitle(text: l10n.csvImportDialogTitle),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.csvImportDialogDescription,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const Height(12),
                _ExampleBlock(text: l10n.csvImportDialogExample),
                const Height(16),
                Karto4kiTextField(
                  controller: _delimiterController,
                  labelText: l10n.csvImportDelimiterLabel,
                  hintText: l10n.csvImportDelimiterHint,
                  inputFormatters: [LengthLimitingTextInputFormatter(2)],
                  onChanged: widget.viewModel.onCsvDelimiterChanged,
                ),
                const Height(16),
                _FilesBlock(
                  fileNames: [
                    for (final path in state.files) _baseName(path),
                  ],
                  onAddFiles: widget.viewModel.onCsvFilesPickPressed,
                  onRemoveFile: widget.viewModel.onCsvFileRemovePressed,
                ),
              ],
            ),
          ),
        ),
        actions: [
          AppTextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.csvImportDialogCancel),
          ),
          AppFilledButton(
            onPressed: state.canImport
                ? () => Navigator.of(context).pop(true)
                : null,
            child: Text(l10n.csvImportDialogContinue),
          ),
        ],
      ),
    );
  }
}

class _ExampleBlock extends StatelessWidget {
  final String text;

  const _ExampleBlock({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppDimens.radius12),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          height: 1.6,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Заголовок диалога импорта: плашка-фигура с иконкой и текст.
class _DialogTitle extends StatelessWidget {
  final String text;

  const _DialogTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        ShapePlate(
          kind: ShapePlateKind.cookie4Sided,
          size: 48,
          color: colorScheme.primaryContainer,
          child: Icon(
            Icons.upload_file_rounded,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        const Width(12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}

/// Выбранные файлы и кнопка их добавления.
///
/// Пока файлов нет — тональная зона с подсказкой и кнопкой. Выбранные файлы
/// идут связанными сегментами, кнопка добавления остаётся под ними.
class _FilesBlock extends StatelessWidget {
  /// Зазор между сегментами списка и радиус их внутренних углов.
  static const _segmentGap = 2.0;

  final List<String> fileNames;
  final VoidCallback onAddFiles;
  final ValueChanged<int> onRemoveFile;

  const _FilesBlock({
    required this.fileNames,
    required this.onAddFiles,
    required this.onRemoveFile,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final addButton = Karto4kiButton(
      label: l10n.csvImportAddFiles,
      icon: Icons.attach_file_rounded,
      variant: Karto4kiButtonVariant.secondary,
      onPressed: onAddFiles,
    );

    if (fileNames.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppDimens.radius12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.csvImportNoFiles,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const Height(12),
                addButton,
              ],
            ),
          ),
        ),
      );
    }

    const outer = Radius.circular(AppDimens.radius12);
    const inner = Radius.circular(AppDimens.radius4);
    final lastIndex = fileNames.length - 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, fileName) in fileNames.indexed) ...[
          if (index > 0) const Height(_segmentGap),
          _FileListItem(
            fileName: fileName,
            borderRadius: BorderRadius.vertical(
              top: index == 0 ? outer : inner,
              bottom: index == lastIndex ? outer : inner,
            ),
            onRemove: () => onRemoveFile(index),
          ),
        ],
        const Height(12),
        addButton,
      ],
    );
  }
}

/// Сегмент списка выбранных файлов.
class _FileListItem extends StatelessWidget {
  final String fileName;
  final BorderRadius borderRadius;
  final VoidCallback onRemove;

  const _FileListItem({
    required this.fileName,
    required this.borderRadius,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: borderRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 4),
        child: Row(
          children: [
            Icon(
              Icons.insert_drive_file_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            const Width(12),
            Expanded(
              child: Text(
                fileName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            IconButton(
              onPressed: onRemove,
              tooltip: context.l10n.csvImportRemoveFile,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
