import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/custom_button.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  void _handleLogout(WidgetRef ref, BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                  (route) => false,
                );
              }
            },
            child: Text(
              'Logout',
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final isSmallScreen = context.isSmallScreen;
    final isMobilePortrait = context.isPortrait && isSmallScreen;

    return Scaffold(
      backgroundColor: AppTheme.lightGray,
      appBar: AppBar(
        title: Text(user?.fullName ?? 'User'),
        elevation: 0,
        actions: [
          PopupMenuButton(
            onSelected: (value) {
              if (value == 'logout') {
                _handleLogout(ref, context);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person_outline),
                    const SizedBox(width: 12),
                    const Text('Profile'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    const Icon(Icons.settings_outline),
                    const SizedBox(width: 12),
                    const Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(Icons.logout),
                    const SizedBox(width: 12),
                    Text(
                      'Logout',
                      style: TextStyle(color: AppTheme.error),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobilePortrait ? 16 : 24,
              vertical: isMobilePortrait ? 16 : 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section
                Container(
                  padding: EdgeInsets.all(isMobilePortrait ? 16 : 24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.primaryBlue, AppTheme.primaryBlue.withOpacity(0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome, ${user?.firstName}! 👋',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppTheme.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You are logged in as ${user?.role ?? 'User'}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.white.withOpacity(0.9),
                            ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: isMobilePortrait ? 24 : 32),

                // User Info Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Account Information',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow('Email', user?.email ?? 'N/A'),
                        const SizedBox(height: 12),
                        _buildInfoRow('Full Name', user?.fullName ?? 'N/A'),
                        const SizedBox(height: 12),
                        _buildInfoRow('Role', user?.role ?? 'N/A'),
                        if (user?.department != null) ...[
                          const SizedBox(height: 12),
                          _buildInfoRow('Department', user!.department!),
                        ],
                        if (user?.phone != null) ...[
                          const SizedBox(height: 12),
                          _buildInfoRow('Phone', user!.phone!),
                        ],
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          'MFA Status',
                          user?.mfaEnabled ?? false ? '✓ Enabled' : 'Not Enabled',
                          statusColor: (user?.mfaEnabled ?? false)
                              ? AppTheme.success
                              : AppTheme.warning,
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: isMobilePortrait ? 24 : 32),

                // Quick Actions Section
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),

                // Grid of action cards
                if (isSmallScreen)
                  Column(
                    children: [
                      _buildActionCard(
                        context,
                        'Patients',
                        Icons.people_outline,
                        () {
                          // TODO: Navigate to patients
                          context.showSnackBar('Patients feature coming soon');
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildActionCard(
                        context,
                        'Appointments',
                        Icons.calendar_today,
                        () {
                          // TODO: Navigate to appointments
                          context.showSnackBar('Appointments feature coming soon');
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildActionCard(
                        context,
                        'Vitals',
                        Icons.favorite_outline,
                        () {
                          // TODO: Navigate to vitals
                          context.showSnackBar('Vitals feature coming soon');
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildActionCard(
                        context,
                        'Reports',
                        Icons.description_outlined,
                        () {
                          // TODO: Navigate to reports
                          context.showSnackBar('Reports feature coming soon');
                        },
                      ),
                    ],
                  )
                else
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildActionCard(
                        context,
                        'Patients',
                        Icons.people_outline,
                        () {
                          context.showSnackBar('Patients feature coming soon');
                        },
                      ),
                      _buildActionCard(
                        context,
                        'Appointments',
                        Icons.calendar_today,
                        () {
                          context.showSnackBar('Appointments feature coming soon');
                        },
                      ),
                      _buildActionCard(
                        context,
                        'Vitals',
                        Icons.favorite_outline,
                        () {
                          context.showSnackBar('Vitals feature coming soon');
                        },
                      ),
                      _buildActionCard(
                        context,
                        'Reports',
                        Icons.description_outlined,
                        () {
                          context.showSnackBar('Reports feature coming soon');
                        },
                      ),
                    ],
                  ),

                SizedBox(height: isMobilePortrait ? 24 : 32),

                // Logout Button
                CustomButton(
                  label: 'Sign Out',
                  onPressed: () => _handleLogout(ref, context),
                  buttonType: ButtonType.secondary,
                ),

                SizedBox(height: isMobilePortrait ? 16 : 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? statusColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Color(0xFF666666),
            fontSize: 14,
          ),
        ),
        if (statusColor != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: statusColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        else
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 32,
                color: AppTheme.primaryBlue,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
