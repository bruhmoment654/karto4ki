import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizzerg/feature/developer/domain/bloc/debug_bloc.dart';
import 'package:quizzerg/feature/developer/presentation/developer_debug_screen.dart';
import 'package:quizzerg/feature/developer/presentation/developer_debug_view.dart';
import 'package:quizzerg/feature/experiments/domain/entity/experiment.dart';
import 'package:quizzerg/feature/experiments/domain/entity/experiments.dart';
import 'package:zoloto/zoloto.dart';

import '../../util/fake_state_streamable.dart';
import '../../util/golden_themes.dart';

class _ViewModel implements IDeveloperDebugViewModel {
  _ViewModel(TestDetailTitleFont titleFont)
    : debugState = FakeStateStreamable(
        DebugState(
          baseUrl: 'https://api.example.test',
          experimentVariants: {Experiments.testDetailTitleFont.key: titleFont},
        ),
      );

  @override
  final StateStreamable<DebugState> debugState;

  @override
  final TextEditingController proxyController = TextEditingController();

  @override
  void onApplyProxyPressed() {}

  @override
  void onClearProxyPressed() {}

  @override
  void onExperimentVariantSelected(
    Experiment<ExperimentVariant> experiment,
    ExperimentVariant variant,
  ) {}

  @override
  void onUikitCatalogPressed() {}

  @override
  void onBackPressed() {}
}

void main() {
  Zoloto.zolotoTest(
    'developer_debug_experiments',
    widgetBuilder: (context, tester, testCase) =>
        DeveloperDebugView(viewModel: _ViewModel(TestDetailTitleFont.current)),
  );

  Zoloto.zolotoTest(
    'developer_debug_experiments_light',
    widgetBuilder: (context, tester, testCase) => goldenThemed(
      GoldenThemes.light,
      DeveloperDebugView(viewModel: _ViewModel(TestDetailTitleFont.tall)),
    ),
  );
}
