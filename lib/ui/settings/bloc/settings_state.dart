import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// What the user chose in the settings. Restored from storage before the first
/// build, so there is no loading phase to model.
final class SettingsState extends Equatable {
  const SettingsState({this.themeMode = ThemeMode.system, this.locale});

  final ThemeMode themeMode;

  /// Null follows the device.
  final Locale? locale;

  @override
  List<Object?> get props => <Object?>[themeMode, locale];
}
