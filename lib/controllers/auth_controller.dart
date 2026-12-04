import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';

/// Email/password auth with a role (admin / manager / staff).
/// The role is picked at signup and saved in the profiles table.
class AuthController extends GetxController {
  final _service = Get.find<SupabaseService>();

  final isLoading = false.obs;
  final errorMessage = RxnString();
  final user = Rxn<User>();
  final role = RxnString();

  /// Display name from the profiles table.
  final displayName = RxnString();

  /// Role picked on the signup screen.
  final selectedRole = 'staff'.obs;

  SupabaseClient? get _client => _service.client;

  bool get isLoggedIn => user.value != null;

  String get displayRole => role.value ?? 'staff';

  /// Name shown as the seller on a sale: the profile name, or the
  /// email prefix when no name is saved yet.
  String get sellerName {
    final name = displayName.value;
    if (name != null && name.isNotEmpty) return name;
    final email = user.value?.email ?? '';
    if (email.contains('@')) return email.split('@').first;
    return 'Staff';
  }

  @override
  void onInit() {
    super.onInit();
    final client = _client;
    if (client == null) return;
    user.value = client.auth.currentUser;
    if (user.value != null) _loadRole();
    client.auth.onAuthStateChange.listen((data) {
      user.value = data.session?.user;
      if (user.value != null) {
        _loadRole();
      } else {
        role.value = null;
      }
    });
  }

  Future<void> _loadRole() async {
    final client = _client;
    final uid = user.value?.id;
    if (client == null || uid == null) return;
    try {
      final row = await client
          .from('profiles')
          .select('role, name')
          .eq('id', uid)
          .maybeSingle();
      if (row != null) {
        role.value = row['role'] as String?;
        final name = row['name'] as String?;
        if (name != null && name.isNotEmpty) displayName.value = name;
      }
    } catch (_) {
      // Profiles table may not exist yet — keep the default role.
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      errorMessage.value =
          'Supabase is not connected yet. Add the project keys first.';
      return false;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final res = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      user.value = res.user;
      return res.user != null;
    } on AuthException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    final client = _client;
    if (client == null) {
      errorMessage.value =
          'Supabase is not connected yet. Add the project keys first.';
      return false;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final res = await client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName, 'role': role},
      );
      final newUser = res.user;
      if (newUser == null) return false;
      // Save the name + role in profiles (id, email, name, role).
      try {
        await client.from('profiles').insert({
          'id': newUser.id,
          'email': email,
          'name': fullName,
          'role': role,
        });
      } catch (_) {}
      user.value = client.auth.currentUser;
      // Show the name + role straight away (profile fetch follows).
      displayName.value = fullName;
      // `role` here is the signUp parameter; the field needs `this`.
      this.role.value = role;
      return true;
    } on AuthException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      await _client?.auth.signOut();
    } catch (_) {}
    user.value = null;
    role.value = null;
    displayName.value = null;
  }
}
