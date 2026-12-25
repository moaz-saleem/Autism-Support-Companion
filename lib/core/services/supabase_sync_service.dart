import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/app_models.dart';

/// Optional Supabase cloud backend service.
/// Automatically becomes active when `SUPABASE_URL` and `SUPABASE_ANON_KEY`
/// are supplied via `--dart-define`; otherwise operates as a safe no-op so
/// offline local persistence works seamlessly.
class SupabaseSyncService {
  SupabaseSyncService._();
  static final SupabaseSyncService instance = SupabaseSyncService._();

  bool _initialized = false;

  bool get isReady => _initialized && SupabaseConfig.isConfigured;

  SupabaseClient? get _client => isReady ? Supabase.instance.client : null;

  Future<void> initialize() async {
    if (_initialized || !SupabaseConfig.isConfigured) return;
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.anonKey,
      );
      _initialized = true;
    } catch (e) {
      debugPrint('Supabase init skipped: $e');
    }
  }

  Future<String?> signUpCaregiver({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final client = _client;
    if (client == null) return null;
    final res = await client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
    return res.user?.id;
  }

  Future<String?> signInCaregiver({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) return null;
    final res = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return res.user?.id;
  }

  Future<void> resetPassword(String email) async {
    final client = _client;
    if (client == null) return;
    await client.auth.resetPasswordForEmail(email);
  }

  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    await client.auth.signOut();
  }

  Future<void> upsertChildProfile(ChildProfile child) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return;
    try {
      final data = child.toJson()..['caregiver_id'] = userId;
      await client.from('child_profiles').upsert(data);
    } catch (e) {
      debugPrint('Supabase upsertChildProfile skipped: $e');
    }
  }

  Future<void> upsertAacCard(AacCard card, String childId) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      final data = card.toJson()..['child_id'] = childId;
      await client.from('aac_cards').upsert(data);
    } catch (e) {
      debugPrint('Supabase upsertAacCard skipped: $e');
    }
  }

  Future<void> upsertRoutine(VisualRoutine routine, String childId) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from('routines').upsert({
        'id': routine.id,
        'child_id': childId,
        'title': routine.title,
        'days_of_week': routine.daysOfWeek,
        'alert_mode': routine.alertMode,
      });
      for (var i = 0; i < routine.tasks.length; i++) {
        final task = routine.tasks[i];
        await client.from('routine_tasks').upsert({
          'id': task.id,
          'routine_id': routine.id,
          'title': task.title,
          'icon_name': task.iconName,
          'duration_minutes': task.durationMinutes,
          'scheduled_time': task.scheduledTime,
          'reminder_enabled': task.reminderEnabled,
          'is_completed': task.isCompleted,
          'completed_at': task.completedAt?.toIso8601String(),
          'reward_stars': task.rewardStars,
          'sort_order': i,
          'steps': task.steps.map((s) => s.toJson()).toList(),
        });
      }
    } catch (e) {
      debugPrint('Supabase upsertRoutine skipped: $e');
    }
  }

  Future<void> insertMoodLog(MoodEntry entry, String childId) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      final data = entry.toJson()..['child_id'] = childId;
      await client.from('mood_incident_logs').insert(data);
    } catch (e) {
      debugPrint('Supabase insertMoodLog skipped: $e');
    }
  }

  Future<void> upsertSocialProgress(
    String childId,
    String scenarioId,
    int stars,
  ) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from('social_training_progress').upsert({
        'child_id': childId,
        'scenario_id': scenarioId,
        'is_completed': true,
        'stars_earned': stars,
        'last_practiced_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Supabase upsertSocialProgress skipped: $e');
    }
  }
}
