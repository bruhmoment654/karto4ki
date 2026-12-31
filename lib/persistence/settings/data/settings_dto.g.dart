// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SettingsDto _$SettingsDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SettingsDto', json, ($checkedConvert) {
  final val = SettingsDto(
    animationDurationMs: $checkedConvert(
      'animationDurationMs',
      (v) => (v as num?)?.toInt() ?? 300,
    ),
    shaderAnimationEnabled: $checkedConvert(
      'shaderAnimationEnabled',
      (v) => v as bool? ?? true,
    ),
    accentColorHue: $checkedConvert(
      'accentColorHue',
      (v) => (v as num?)?.toDouble() ?? 256.0,
    ),
    useSystemColors: $checkedConvert(
      'useSystemColors',
      (v) => v as bool? ?? false,
    ),
    mixupEnabled: $checkedConvert('mixupEnabled', (v) => v as bool? ?? false),
    mixupMin: $checkedConvert('mixupMin', (v) => (v as num?)?.toInt() ?? 1),
    mixupMax: $checkedConvert('mixupMax', (v) => (v as num?)?.toInt() ?? 5),
    themeMode: $checkedConvert(
      'themeMode',
      (v) =>
          $enumDecodeNullable(_$AppThemeModeEnumMap, v) ?? AppThemeMode.system,
    ),
    colorStyle: $checkedConvert(
      'colorStyle',
      (v) =>
          $enumDecodeNullable(
            _$AppColorStyleEnumMap,
            v,
            unknownValue: AppColorStyle.colorful,
          ) ??
          AppColorStyle.colorful,
    ),
    mixupAlgorithm: $checkedConvert(
      'mixupAlgorithm',
      (v) =>
          $enumDecodeNullable(_$MixupAlgorithmEnumMap, v) ??
          MixupAlgorithm.classic,
    ),
    cardFontSize: $checkedConvert(
      'cardFontSize',
      (v) => (v as num?)?.toDouble() ?? 96.0,
    ),
    streakNegativeBonus: $checkedConvert(
      'streakNegativeBonus',
      (v) => (v as num?)?.toDouble() ?? 0.35,
    ),
    streakPositivePenalty: $checkedConvert(
      'streakPositivePenalty',
      (v) => (v as num?)?.toDouble() ?? 0.35,
    ),
    experiments: $checkedConvert(
      'experiments',
      (v) =>
          (v as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ) ??
          const {},
    ),
    language: $checkedConvert(
      'language',
      (v) =>
          $enumDecodeNullable(
            _$AppLanguageEnumMap,
            v,
            unknownValue: AppLanguage.system,
          ) ??
          AppLanguage.system,
    ),
  );
  return val;
});

Map<String, dynamic> _$SettingsDtoToJson(SettingsDto instance) =>
    <String, dynamic>{
      'animationDurationMs': instance.animationDurationMs,
      'shaderAnimationEnabled': instance.shaderAnimationEnabled,
      'accentColorHue': instance.accentColorHue,
      'useSystemColors': instance.useSystemColors,
      'mixupEnabled': instance.mixupEnabled,
      'mixupMin': instance.mixupMin,
      'mixupMax': instance.mixupMax,
      'themeMode': _$AppThemeModeEnumMap[instance.themeMode]!,
      'colorStyle': _$AppColorStyleEnumMap[instance.colorStyle]!,
      'mixupAlgorithm': _$MixupAlgorithmEnumMap[instance.mixupAlgorithm]!,
      'cardFontSize': instance.cardFontSize,
      'streakNegativeBonus': instance.streakNegativeBonus,
      'streakPositivePenalty': instance.streakPositivePenalty,
      'experiments': instance.experiments,
      'language': _$AppLanguageEnumMap[instance.language]!,
    };

const _$AppThemeModeEnumMap = {
  AppThemeMode.light: 'light',
  AppThemeMode.dark: 'dark',
  AppThemeMode.system: 'system',
};

const _$AppColorStyleEnumMap = {
  AppColorStyle.colorful: 'colorful',
  AppColorStyle.monochrome: 'monochrome',
  AppColorStyle.amoled: 'amoled',
};

const _$MixupAlgorithmEnumMap = {
  MixupAlgorithm.classic: 'classic',
  MixupAlgorithm.scoring: 'scoring',
};

const _$AppLanguageEnumMap = {
  AppLanguage.system: 'system',
  AppLanguage.ru: 'ru',
  AppLanguage.en: 'en',
  AppLanguage.fr: 'fr',
};
