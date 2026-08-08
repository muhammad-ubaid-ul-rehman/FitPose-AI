import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Placeholder for future dark-mode / accessibility theme toggle.
final themeModeProvider = StateProvider((ref) => ThemeModeOption.light);

enum ThemeModeOption { light, dark }
