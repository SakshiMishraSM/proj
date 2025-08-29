import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'invitee_model.dart';
import 'invitees_controller.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:google_places_autocomplete_text_field/google_places_autocomplete_text_field.dart';
import 'package:permission_handler/permission_handler.dart';

class InviteesListScreen extends StatelessWidget {
  final InviteesController controller = Get.put(InviteesController());
  final RxBool showStats = false.obs;

  InviteesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text('Guest Management',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        // ADD THIS actions property
        actions: [
          Obx(() => showStats.value
              ? Container()
              : IconButton(
            onPressed: controller.toggleViewType,
            icon: Icon(
              controller.currentViewType.value == ViewType.list
                  ? Icons.grid_view
                  : Icons.view_list,
            ),
            tooltip: controller.currentViewType.value == ViewType.list
                ? 'Switch to Grid View'
                : 'Switch to List View',
          ),
          ),
        ],
      ),
      body: Column(
        children: [
          // View selection tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Obx(() => Row(
                  children: [
                    _buildTabOption(
                      context: context,
                      title: 'Guest List',
                      icon: Icons.people_alt_outlined,
                      isSelected: !showStats.value,
                      onTap: () => showStats.value = false,
                    ),
                    SizedBox(
                      width: 8,
                    ),
                    _buildTabOption(
                      context: context,
                      title: 'Statistics',
                      icon: Icons.analytics_outlined,
                      isSelected: showStats.value,
                      onTap: () => showStats.value = true,
                    ),
                  ],
                )),
          ),

          // Search bar and filter dropdown
          if (!showStats.value)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search guests...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      ),
                      onChanged: (value) {
                        controller.searchInvitees(value);
                      },
                    ),
                  ),
                  SizedBox(width: 12),
                  _buildFilterDropdown(context),
                ],
              ),
            ),

          // Main content
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: ScaleTransition(
                    scale: AlwaysStoppedAnimation(1.5),
                    child: CircularProgressIndicator(),
                  ),
                );
              } else if (controller.hasError.value) {
                return _buildErrorView(context);
              } else if (controller.filteredInvitees.isEmpty) {
                return _buildEmptyView(context);
              }

              return showStats.value
                  ? _buildStatsView(context)
                  : _buildGuestListView(context);
            }),
          ),
        ],
      ),
      floatingActionButton: Obx(
        () => showStats.value
            ? Container()
            : FloatingActionButton.extended(
                onPressed: () => _showAddInviteeDialog(context, controller),
                label: const Text('Add Guest'),
                icon: const Icon(Icons.person_add_alt_1),
                elevation: 4,
              ),
      ),
    );
  }

  Widget _buildTabOption(
      {required BuildContext context,
      required String title,
      required IconData icon,
      required bool isSelected,
      required VoidCallback onTap}) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? ThemeHelper().primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? Colors.white
                    : isDarkMode
                        ? Colors.grey[400]
                        : Colors.grey[700],
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[700],
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorView(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Icon(
              Icons.error_outline,
              key: ValueKey<bool>(controller.hasError.value),
              size: 48,
              color: Colors.red[400],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              controller.errorMessage.value.substring(10, 100),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: isDarkMode ? Colors.white70 : Colors.grey[700],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => controller.fetchInvitees(),
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedOpacity(
            opacity: 1.0,
            duration: const Duration(milliseconds: 500),
            child: Icon(
              Icons.people_alt_outlined,
              size: 72,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 16),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
            ),
            child: Text('No guests found of ${controller.searchQuery.value}'),
          ),
          const SizedBox(height: 8),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: TextStyle(
              color: isDarkMode ? Colors.white54 : Colors.grey[500],
            ),
            child: const Text(
              'Tap the + button to add your guest',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestContentView(BuildContext context) {
    return Obx(() {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        child: controller.currentViewType.value == ViewType.list
            ? _buildGuestContentView(context)
            : _buildGuestGridView(context),
      );
    });
  }

  Widget _buildGuestListView(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => await controller.fetchInvitees(),
      child: Obx(() {
        final invitees = controller.filteredInvitees;

        return ListView.builder(
          key: const ValueKey('list_view'),
          padding: const EdgeInsets.only(top: 8, bottom: 80, left: 8, right: 8),
          itemCount: invitees.length,
          itemBuilder: (context, index) {
            final invitee = invitees[index];
            return AnimatedContainer(
              duration: Duration(milliseconds: 300 + (index * 50)),
              curve: Curves.easeOutQuart,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: _buildInviteeCard(context, invitee, index),
              ),
            );
          },
        );
      }),
    );
  }


  Widget _buildGuestGridView(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => await controller.fetchInvitees(),
      child: Obx(() {
        final invitees = controller.filteredInvitees;

        return GridView.builder(
          key: const ValueKey('grid_view'),
          padding: const EdgeInsets.only(top: 8, bottom: 80, left: 8, right: 8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _getGridCrossAxisCount(context),
            childAspectRatio: 0.75,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: invitees.length,
          itemBuilder: (context, index) {
            final invitee = invitees[index];
            return AnimatedContainer(
              duration: Duration(milliseconds: 300 + (index * 30)),
              curve: Curves.easeOutQuart,
              child: _buildInviteeGridCard(context, invitee, index),
            );
          },
        );
      }),
    );
  }

// ADD this helper method for responsive grid columns
  int _getGridCrossAxisCount(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 1200) return 4;
    if (screenWidth > 800) return 3;
    if (screenWidth > 500) return 2;
    return 2;
  }


  Widget _buildInviteeGridCard(BuildContext context, Invitee invitee, int index) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showInviteeDetails(context, invitee),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Avatar
              CircleAvatar(
                radius: 32,
                backgroundColor: ThemeHelper().primaryColor.withValues(alpha: 0.1),
                child: Text(
                  invitee.name.isNotEmpty ? invitee.name[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: ThemeHelper().primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Name
              Text(
                invitee.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // Phone
              Text(
                invitee.phone,
                style: TextStyle(
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Gift amount chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.teal[800] : Colors.teal[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  invitee.gift != null && invitee.gift!.isNotEmpty
                      ? '₹${double.tryParse(invitee.gift!)?.toStringAsFixed(0) ?? '0'}'
                      : 'No gift',
                  style: TextStyle(
                    color: isDarkMode ? Colors.teal[100] : Colors.teal[900],
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),

              const Spacer(),

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    onPressed: () => _showEditInviteeDialog(context, invitee),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    onPressed: () => _confirmDeleteInvitee(context, invitee),
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.red, size: 20),
                    tooltip: 'Delete',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

// ADD this helper method for delete confirmation
  void _confirmDeleteInvitee(BuildContext context, Invitee invitee) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to remove ${invitee.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (result == true) {
      controller.deleteInvitee(invitee.id);
    }
  }

  Widget _buildStatsView(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Calculate statistics
    double totalGift = 0;
    double avgGift = 0;
    double maxGift = 0;
    String maxGiftPerson = "";
    Map<String, int> cityDistribution = {};

    for (var invitee in controller.invitees) {
      double giftAmount =
          invitee.gift != null ? double.tryParse(invitee.gift!) ?? 0 : 0;
      totalGift += giftAmount;
      if (giftAmount > maxGift) {
        maxGift = giftAmount;
        maxGiftPerson = invitee.name;
      }

      // Extract city from address (simplified)
      List<String> addressParts = invitee.address.split(',');
      if (addressParts.length > 1) {
        String city = addressParts[1].trim();
        cityDistribution[city] = (cityDistribution[city] ?? 0) + 1;
      }
    }

    if (controller.invitees.isNotEmpty) {
      avgGift = totalGift / controller.invitees.length;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with total guests count
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  ThemeHelper().primaryColor,
                  ThemeHelper().gradientStartColor
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_alt,
                      size: 36,
                      color: isDarkMode ? Colors.white : Colors.white,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Total Guests',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white : Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  controller.invitees.length.toString(),
                  style: TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.white,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Text(
            'Gift Statistics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 12),

          // Gift statistics cards
          Row(
            children: [
              // Total Gift Amount
              Expanded(
                child: _buildStatCard(
                  context: context,
                  title: 'Total Gift',
                  value: '₹${totalGift.toStringAsFixed(0)}',
                  icon: Icons.card_giftcard,
                  color: Colors.purple,
                ),
              ),
              const SizedBox(width: 12),
              // Average Gift Amount
              Expanded(
                child: _buildStatCard(
                  context: context,
                  title: 'Average Gift',
                  value: '₹${avgGift.toStringAsFixed(0)}',
                  icon: Icons.equalizer,
                  color: Colors.orange,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          // Top Contributor
          if (maxGift > 0)
            _buildStatCard(
              context: context,
              title: 'Top Contributor',
              value: maxGiftPerson,
              subtitle: '₹${maxGift.toStringAsFixed(0)}',
              icon: Icons.emoji_events,
              color: Colors.amber,
              fullWidth: true,
            ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? subtitle,
    bool fullWidth = false,
  }) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    Color lightColor = color.withValues(alpha: isDarkMode ? 0.2 : 0.1);
    Color iconColor = isDarkMode ? color.withValues(alpha: 0.8) : color;

    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: lightColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.white70 : Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: fullWidth ? 20 : 18,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: isDarkMode ? Colors.white60 : Colors.grey[600],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInviteeCard(BuildContext context, Invitee invitee, int index) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Dismissible(
      key: Key('invitee_${invitee.id}'),
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.red[400],
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white, size: 30),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Confirm Delete'),
            content: const Text('Are you sure you want to remove this guest?'),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Get.back(result: true),
                child:
                    const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) => controller.deleteInvitee(invitee.id),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showInviteeDetails(context, invitee),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        invitee.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.teal[800] : Colors.teal[100],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        invitee.gift != null
                            ? '₹${double.tryParse(invitee.gift!)?.toStringAsFixed(2) ?? '0'}'
                            : 'No gift',
                        style: TextStyle(
                          color:
                              isDarkMode ? Colors.teal[100] : Colors.teal[900],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      invitee.phone,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined,
                        size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        invitee.address,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ],
                ),
                if (invitee.add_note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.note, size: 16, color: Colors.amber[800]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          invitee.add_note,
                          style: TextStyle(color: Colors.amber[800]),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showInviteeDetails(BuildContext context, Invitee invitee) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 60,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        invitee.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          Get.back();
                          _showEditInviteeDialog(context, invitee);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildDetailRow(Icons.phone, 'Phone', invitee.phone),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                      Icons.location_on, 'Address', invitee.address),
                  const SizedBox(height: 16),
                  _buildDetailRow(Icons.card_giftcard, 'Nyota / Gift Amount',
                      '₹${invitee.gift}'),
                  if (invitee.add_note.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildDetailRow(Icons.note, 'Note', invitee.add_note),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ],
    );
  }

  void _showAddInviteeDialog(
      BuildContext context, InviteesController controller) {
    _showInviteeFormDialog(
      context: context,
      controller: controller,
      title: 'Add New Guest',
      onSubmit: (invitee) => controller.addInvitee(invitee),
    );
  }

  void _showEditInviteeDialog(BuildContext context, Invitee invitee) {
    final controller = Get.find<InviteesController>();
    _showInviteeFormDialog(
      context: context,
      controller: controller,
      title: 'Edit Guest',
      invitee: invitee,
      onSubmit: (updatedInvitee) => controller.updateInvitee(updatedInvitee),
    );
  }

  void _showInviteeFormDialog({
    required BuildContext context,
    required InviteesController controller,
    required String title,
    Invitee? invitee,
    required Function(Invitee) onSubmit,
  }) {
    final nameController = TextEditingController(text: invitee?.name ?? '');
    final phoneController = TextEditingController(text: invitee?.phone ?? '');
    final addressController =
        TextEditingController(text: invitee?.address ?? '');
    final giftController = TextEditingController(text: invitee?.gift ?? '');
    final noteController = TextEditingController(text: invitee?.add_note ?? '');

    Future<void> showContactsDialog() async {
      final contacts = await FlutterContacts.getContacts(withProperties: true);
      final RxList<Contact> filteredContacts = contacts.obs;
      final TextEditingController searchController = TextEditingController();

      if (contacts.isNotEmpty) {
        showDialog(
          barrierDismissible: false,
          context: context,
          builder: (context) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: 340,
                height: 480,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Select Contact',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: 'Search contacts...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      ),
                      onChanged: (value) {
                        filteredContacts.value = contacts
                            .where((c) => c.displayName
                                .toLowerCase()
                                .contains(value.toLowerCase()))
                            .toList();
                      },
                    ),
                    SizedBox(height: 12),
                    Expanded(
                      child: Obx(() => ListView.builder(
                            itemCount: filteredContacts.length,
                            itemBuilder: (context, index) {
                              final contact = filteredContacts[index];
                              final phone = contact.phones.isNotEmpty
                                  ? contact.phones.first.number.trim()
                                  : '';
                              return ListTile(
                                title: Text(contact.displayName),
                                subtitle: Text(phone),
                                onTap: () {
                                  if (phone.isNotEmpty) {
                                    phoneController.text = phone;
                                    // Auto-fill the name field with the contact's name
                                    nameController.text = contact.displayName;
                                  }
                                  Navigator.of(context).pop();
                                },
                              );
                            },
                          )),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }
    }

    Future<void> pickContactAndSetPhone() async {
      try {
        // Ask for contact permission using permission_handler
        var status = await Permission.contacts.status;

        if (!status.isGranted) {
          status = await Permission.contacts.request();
        }

        if (status.isGranted) {
          // Now it's safe to access contacts
          final granted = await FlutterContacts.requestPermission();

          // if (granted) {
            await showContactsDialog(); // Your contact picking logic
          // } else {
          //   ScaffoldMessenger.of(context).showSnackBar(
          //     const SnackBar(
          //         content: Text(
          //             'Contacts permission denied inside FlutterContacts.')),
          //   );
          // }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Contacts permission denied. Please enable it in settings.')),
          );
          openAppSettings(); // Optional: direct user to app settings
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not pick contact: $e')),
        );
      }
    }

    Future<void> fetchAndSetAddressFromLocation() async {
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          await Geolocator.openLocationSettings();
          return;
        }
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text(
                      'Location permissions are required to autofill the address.')),
            );
            return;
          }
        }
        if (permission == LocationPermission.deniedForever) {
          await Geolocator.openAppSettings();
          return;
        }
        Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.best);
        List<Placemark> placemarks = await placemarkFromCoordinates(
            position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          Placemark place = placemarks.first;
          final addressParts = [
            place.street,
            place.subLocality,
            place.locality,
            place.administrativeArea,
            place.country,
            place.postalCode
          ].where((e) => e != null && e.isNotEmpty).toList();
          final address = addressParts.join(', ');
          addressController.text = address;
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Could not fetch location: \\${e.toString()}')),
        );
      }
    }

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: phoneController,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: const Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.contacts),
                        tooltip: 'Pick from contacts',
                        onPressed: pickContactAndSetPhone,
                      ),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Builder(
                          builder: (context) =>
                              GooglePlacesAutoCompleteTextFormField(
                            textEditingController: addressController,
                            googleAPIKey:
                                'AIzaSyAzBIg0j-B_jOo6Cbzp5XmV6-ZH7r2hVvI',
                            decoration: InputDecoration(
                              labelText: 'Address',
                              prefixIcon:
                                  const Icon(Icons.location_on_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            maxLines: 2,
                            minInputLength: 3,
                            overlayContainerBuilder: (child) => Material(
                              elevation: 8.0,
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(12),
                              child: child,
                            ),
                            onSuggestionClicked: (prediction) {
                              addressController.text =
                                  prediction.description ?? '';
                            },
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter an address';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.my_location),
                        tooltip: 'Use current location',
                        onPressed: fetchAndSetAddressFromLocation,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: giftController,
                    decoration: InputDecoration(
                      labelText: 'Nyota / Gift Amount (₹)',
                      prefixIcon: const Icon(Icons.card_giftcard),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: noteController,
                    decoration: InputDecoration(
                      labelText: 'Add Note (optional)',
                      prefixIcon: const Icon(Icons.note_add_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Get.back(),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () async {
                          final newInvitee = Invitee(
                            id: invitee?.id ?? 0,
                            name: nameController.text,
                            phone: phoneController.text.trim(),
                            address: addressController.text,
                            gift: giftController.text,
                            add_note: noteController.text,
                          );
                          await onSubmit(newInvitee);
                          Get.back();
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterDropdown(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final List<String> filterOptions = ['All', 'Gifted', 'Not Gifted'];
    final RxString selectedFilter = 'All'.obs;

    return Obx(() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.grey[800] : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButton<String>(
            value: selectedFilter.value,
            underline: SizedBox(),
            icon: Icon(Icons.filter_list,
                color: isDarkMode ? Colors.white : Colors.black),
            items: filterOptions.map((option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(option),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                selectedFilter.value = value;
                controller.filterByGiftStatus(value);
              }
            },
          ),
        ));
  }
}
