import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

/// Owns the Supabase connection. If the project keys are still the
/// placeholders — or the project is unreachable — the app keeps
/// working with empty states instead of crashing.
class SupabaseService extends GetxService {
  bool _initialized = false;

  /// True only after Supabase.initialize succeeded.
  bool get isReady => _initialized;

  SupabaseClient? get client =>
      _initialized ? Supabase.instance.client : null;

  Future<SupabaseService> init() async {
    final url = SupabaseConfig.supabaseUrl;
    final key = SupabaseConfig.supabaseAnonKey;
    if (!url.startsWith('http') || key == 'YOUR_SUPABASE_ANON_KEY') {
      return this;
    }
    try {
      await Supabase.initialize(url: url, publishableKey: key);
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
    return this;
  }
}
