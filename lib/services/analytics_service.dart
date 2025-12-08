import 'package:firebase_analytics/firebase_analytics.dart';
import '../models/music_entry.dart';

class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  Future<void> logLogin({String method = 'email'}) {
    return _analytics.logLogin(loginMethod: method);
  }

  Future<void> logSignUp({String method = 'email'}) {
    return _analytics.logSignUp(signUpMethod: method);
  }

  Future<void> logCreateEntry(MusicEntry entry) {
    return _analytics.logEvent(
      name: 'create_entry',
      parameters: {
        'title': entry.title,
        'artist': entry.artist,
        'rating': entry.rating,
      },
    );
  }

  Future<void> logOpenEntry(MusicEntry entry) {
    return _analytics.logEvent(
      name: 'open_entry',
      parameters: {
        'title': entry.title,
        'artist': entry.artist,
      },
    );
  }
}
