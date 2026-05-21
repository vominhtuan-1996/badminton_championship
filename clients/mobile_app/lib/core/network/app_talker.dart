import 'package:talker/talker.dart';

/// Singleton Talker instance for app-wide logging
class AppTalker {
  static final Talker _instance = Talker(
    settings: TalkerSettings(
      enabled: true,
      useHistory: true,
      maxHistoryItems: 100,
    ),
  );

  static Talker get instance => _instance;
}
