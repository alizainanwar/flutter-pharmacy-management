import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';

/// Email/password auth with a role (admin / manager / staff) and an
/// admin-approval status (pending / approved / rejected).
///
/// Only ONE admin exists: zain715741@gmail.com. A new signup can
/// only ask for manager or staff, and stays PENDING until the admin
/// approves it — a pending user cannot use the app.
///
/// The profiles row is created at first login if signup could not
/// create it (the confirmation email leaves no session at signup
/// time, so the signup insert usually cannot run). The role is only
/// shown once it has actually loaded — before that the app shows a
/// loader instead of flashing the wrong 'staff' fallback.
class AuthController extends GetxController {
  static const adminEmail = 'zain715741@gmail.com';

  final _service = Get.find<SupabaseService>();

  final isLoading = false.obs;
  final errorMessage = RxnString();
  final user = Rxn<User>();
  final role = RxnString();

  /// Approval status from profiles: pending / approved / rejected.
  final status = RxnString();

  /// True once the role + status have been read (or the read failed).
  final roleLoaded = false.obs;

  /// Display name from the profiles table.
  final displayName = RxnString();

  /// Role picked on the signup screen.
  final selectedRole = 'staff'.obs;

  SupabaseClient? get _client => _service.client;

  bool get isLoggedIn => user.value != null;

  bool get isAdmin => role.value == 'admin';

  bool get isManager => role.value == 'manager';

  /// Staff can only VIEW products and stock — never write.
  /// A role that has not loaded yet (null) is not treated as
  /// staff, so the app keeps working while the profile loads.
  bool get isStaff => role.value == 'staff';

  /// Role check for controllers that run without a widget
  /// context: true only when an AuthController is registered
  /// AND its loaded role is staff. Unregistered (tests) or
  /// not-yet-loaded means "not staff", never a false block.
  static bool get currentIsStaff =>
      Get.isRegistered<AuthController>() &&
      Get.find<AuthController>().isStaff;

  /// Same, for the admin-only Mark Paid action.
  static bool get currentIsAdmin =>
      Get.isRegistered<AuthController>() &&
      Get.find<AuthController>().isAdmin;

  bool get isPending =>
      status.value == 'pending' || role.value == 'pending';

  bool get isRejected => status.value == 'rejected';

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
        status.value = null;
        displayName.value = null;
        roleLoaded.value = false;
      }
    });
  }

  /// Read the profile row (role, name, status). The status column
  /// may not exist yet on an older database — then read without it
  /// and treat the row as approved.
  Future<Map<String, dynamic>?> _readProfile(
    SupabaseClient client,
    String uid,
  ) async {
    try {
      return await client
          .from('profiles')
          .select('role, name, status')
          .eq('id', uid)
          .maybeSingle();
    } catch (_) {
      return await client
          .from('profiles')
          .select('role, name')
          .eq('id', uid)
          .maybeSingle();
    }
  }

  /// Create the profiles row for a user that has none (the Day 1
  /// signup flow never created one). The requested role comes from
  /// the signup metadata; 'admin' is never granted here — only the
  /// owner's email becomes admin, everyone else starts pending.
  Future<void> _ensureProfile(SupabaseClient client, String uid) async {
    try {
      final email = user.value?.email ?? '';
      final meta = user.value?.userMetadata ?? {};
      var requestedRole =
          (meta['role'] as String? ?? 'staff').toLowerCase();
      if (requestedRole != 'manager' && requestedRole != 'staff') {
        requestedRole = 'staff';
      }
      final isOwner = email.toLowerCase() == adminEmail;
      final metaName = (meta['full_name'] as String?)?.trim() ?? '';
      final name = metaName.isNotEmpty
          ? metaName
          : (email.contains('@') ? email.split('@').first : '');
      final row = {
        'id': uid,
        'email': email,
        'name': name,
        'role': isOwner ? 'admin' : requestedRole,
        'status': isOwner ? 'approved' : 'pending',
      };
      try {
        await client.from('profiles').insert(row);
      } catch (_) {
        // Status column may not exist yet — insert without it.
        await client.from('profiles').insert({
          'id': uid,
          'email': email,
          'name': name,
          'role': isOwner ? 'admin' : requestedRole,
        });
      }
    } catch (_) {
      // Creating the row is best-effort; the app keeps the old
      // 'staff' fallback instead of crashing.
    }
  }

  void _applyProfileRow(Map<String, dynamic> row) {
    role.value = row['role'] as String?;
    status.value = row['status'] as String? ?? 'approved';
    final name = row['name'] as String?;
    if (name != null && name.isNotEmpty) displayName.value = name;
  }

  Future<void> _loadRole() async {
    final client = _client;
    final uid = user.value?.id;
    if (client == null || uid == null) {
      roleLoaded.value = true;
      return;
    }
    try {
      var row = await _readProfile(client, uid);
      if (row == null) {
        await _ensureProfile(client, uid);
        row = await _readProfile(client, uid);
      }
      if (row != null) _applyProfileRow(row);
    } catch (_) {
      // Profiles table may not exist yet — keep the default role.
    } finally {
      roleLoaded.value = true;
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
      if (res.user != null) await _loadRole();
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
    // No new signup may become admin — only manager or staff.
    final requestedRole = role == 'manager' ? 'manager' : 'staff';
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final res = await client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName, 'role': requestedRole},
      );
      final newUser = res.user;
      if (newUser == null) return false;
      // Best-effort profile row: with email confirmation on there
      // is no session yet, so this usually cannot run — the row is
      // created at first login instead (see _ensureProfile).
      try {
        await client.from('profiles').insert({
          'id': newUser.id,
          'email': email,
          'name': fullName,
          'role': requestedRole,
          'status': 'pending',
        });
      } catch (_) {}
      user.value = client.auth.currentUser;
      if (user.value != null) await _loadRole();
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
    status.value = null;
    displayName.value = null;
    roleLoaded.value = false;
  }
}
