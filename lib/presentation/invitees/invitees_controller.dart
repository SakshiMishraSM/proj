import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/routes/app_routes.dart';
import 'invitee_model.dart';
import 'invitee_repository.dart';

  enum ViewType { list, grid }
class InviteesController extends GetxController {
  final InviteeRepository _repository = InviteeRepository();
  final RxList<Invitee> invitees = <Invitee>[].obs;
  final RxList<Invitee> filteredInvitees = <Invitee>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  // ADD THESE NEW PROPERTIES
  final Rx<ViewType> currentViewType = ViewType.list.obs;

  final RxBool isGridView = false.obs;

  // REPLACE toggleViewType with:
  void toggleView() {
    isGridView.value = !isGridView.value;
    debugPrint('Grid view: ${isGridView.value}'); // Debug line
  }


  @override
  void onInit() {
    super.onInit();
    fetchInvitees();
  }

  bool _isAuthError(dynamic error) {
    return error.toString().contains('Unauthorized') ||
        error.toString().contains('401') ||
        error.toString().contains('Authentication failed');
  }

  Future<void> _handleAuthError() async {
    // Show sign-in dialog
    final result = await Get.dialog(
      AlertDialog(
        title: Text('Session Expired'),
        content: Text('Your session has expired. Please sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('Sign In'),
          ),
        ],
      ),
    );

    if (result == true) {
      Get.offAllNamed(AppRoutes.signupScreen);
    }
  }

  Future<void> fetchInvitees() async {
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';
    try {
      final data = await _repository.fetchInvitees();
      invitees.assignAll(data);
      filteredInvitees.assignAll(data); // Initialize filtered list with all invitees
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to load invitees: ${e.toString()}';

      if (_isAuthError(e)) {
        await _handleAuthError();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> searchInvitees(String query) async {
    searchQuery.value = query; // Update the search query
    if (query.isEmpty) {
      // If search query is empty, show all invitees
      filteredInvitees.assignAll(invitees);
    } else {
      // Filter invitees based on search query
      final results = invitees.where((invitee) {
        // Search in name, phone, address, and notes
        return invitee.name.toLowerCase().contains(query.toLowerCase()) ||
            invitee.phone.toLowerCase().contains(query.toLowerCase()) ||
            invitee.address.toLowerCase().contains(query.toLowerCase()) ||
            invitee.add_note.toLowerCase().contains(query.toLowerCase());
      }).toList();

      filteredInvitees.assignAll(results);
    }
  }

  Future<void> addInvitee(Invitee invitee) async {
    isLoading.value = true;
    try {
      final newInvitee = await _repository.createInvitee(invitee);
      invitees.add(newInvitee);
      filteredInvitees.add(newInvitee); // Also add to filtered list
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to add invitee: ${e.toString()}';

      if (_isAuthError(e)) {
        await _handleAuthError();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateInvitee(Invitee invitee) async {
    isLoading.value = true;
    try {
      final updatedInvitee = await _repository.updateInvitee(invitee);
      final index = invitees.indexWhere((i) => i.id == invitee.id);
      if (index != -1) {
        invitees[index] = updatedInvitee;
        // Also update in filtered list if present
        final filteredIndex = filteredInvitees.indexWhere((i) => i.id == invitee.id);
        if (filteredIndex != -1) {
          filteredInvitees[filteredIndex] = updatedInvitee;
        }
      }
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to update invitee: ${e.toString()}';

      if (_isAuthError(e)) {
        await _handleAuthError();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteInvitee(int id) async {
    isLoading.value = true;
    try {
      await _repository.deleteInvitee(id);
      invitees.removeWhere((invitee) => invitee.id == id);
      filteredInvitees.removeWhere((invitee) => invitee.id == id); // Also remove from filtered list
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to delete invitee: ${e.toString()}';

      if (_isAuthError(e)) {
        await _handleAuthError();
      }
    } finally {
      isLoading.value = false;
    }
  }

  void filterByGiftStatus(String status) {
    if (status == 'All') {
      filteredInvitees.assignAll(invitees);
    } else if (status == 'Gifted') {
      filteredInvitees.assignAll(
        invitees.where((i) => i.gift!.isNotEmpty && i.gift != '0').toList(),
      );
    } else if (status == 'Not Gifted') {
      filteredInvitees.assignAll(
        invitees.where((i) => i.gift!.isEmpty || i.gift == '0').toList(),
      );
    }
  }

  // ADD THIS NEW METHOD
  void toggleViewType() {
    currentViewType.value = currentViewType.value == ViewType.list
        ? ViewType.grid
        : ViewType.list;
  }
}