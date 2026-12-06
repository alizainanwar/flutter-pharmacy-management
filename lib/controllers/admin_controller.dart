import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../models/profile.dart';
import '../services/supabase_service.dart';

/// The admin portal: pending signups, and approving or rejecting
/// them. Only the admin ever sees this screen; the methods also
/// refuse to run for anyone else.
class AdminController extends GetxController {
  final _service = Get.find<SupabaseService>();

  final pendingUsers = <Profile>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  bool get _isAdmin {
    try {
      return Get.find<AuthController>().isAdmin;
    } catch (_) {
      return false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    // The role loads after login — refresh the list as soon as
    // the user turns out to be the admin.
    try {
      final auth = Get.find<AuthController>();
      ever(auth.role, (_) {
        if (auth.isAdmin) loadPending();
      });
    } catch (_) {}
    loadPending();
  }

  Future<void> loadPending() async {
    final client = _service.client;
    if (client == null || !_isAdmin) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final rows = await client
          .from('profiles')
          .select('id, email, name, role, status')
          .eq('status', 'pending')
          .order('email');
      pendingUsers.assignAll(
        (rows as List).map(
          (e) => Profile.fromMap(Map<String, dynamic>.from(e as Map)),
        ),
      );
    } catch (_) {
      // Status column may not exist yet — nothing can be pending.
      pendingUsers.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Approve a signup with the given role (manager or staff).
  /// The profile keeps its requested role unless the admin picks
  /// a different one here.
  Future<bool> approve(Profile profile, String role) async {
    final client = _service.client;
    if (client == null || !_isAdmin) return false;
    final approvedRole = role == 'manager' ? 'manager' : 'staff';
    try {
      await client
          .from('profiles')
          .update({'role': approvedRole, 'status': 'approved'})
          .eq('id', profile.id);
      pendingUsers.removeWhere((p) => p.id == profile.id);
      return true;
    } catch (_) {
      errorMessage.value = 'Could not approve this user. Try again.';
      return false;
    }
  }

  /// Reject a signup. The user stays in Auth but can never sign
  /// in — the pending screen tells them the account was rejected.
  Future<bool> reject(Profile profile) async {
    final client = _service.client;
    if (client == null || !_isAdmin) return false;
    try {
      await client
          .from('profiles')
          .update({'status': 'rejected'})
          .eq('id', profile.id);
      pendingUsers.removeWhere((p) => p.id == profile.id);
      return true;
    } catch (_) {
      errorMessage.value = 'Could not reject this user. Try again.';
      return false;
    }
  }
}
