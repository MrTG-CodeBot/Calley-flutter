import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/list_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/settings/settings_screen.dart';

/// Frame 09: Navigation drawer with user profile, actions, and logout.
class CalleyDrawer extends ConsumerWidget {
  final VoidCallback? onSyncData;

  const CalleyDrawer({super.key, this.onSyncData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final name = user?.username ?? 'User';
    final email = user?.email ?? '';

    return Drawer(
      backgroundColor: AppColors.drawerSectionBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 22),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(topRight: Radius.circular(20)),
            ),
            child: Row(
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/images/avatar.png',
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          children: const [
                            TextSpan(
                              text: '  •  Personal',
                              style: TextStyle(
                                color: Color(0xFFFDE047),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_getting_started.png',
                  label: 'Getting Started',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const OnboardingScreen(),
                      ),
                    );
                  },
                ),
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_sync_data.png',
                  label: 'Sync Data',
                  onTap: () {
                    Navigator.pop(context);
                    onSyncData?.call();
                  },
                ),
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_gamification.png',
                  label: 'Gamification',
                  onTap: () => _showComingSoon(context, 'Gamification'),
                ),
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_send_logs.png',
                  label: 'Send Logs',
                  onTap: () => _showComingSoon(context, 'Send Logs'),
                ),
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_settings.png',
                  label: 'Settings',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_help.png',
                  label: 'Help?',
                  onTap: () => _showComingSoon(context, 'Help & Support'),
                ),
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_cancel_sub.png',
                  label: 'Cancel Subscription',
                  onTap: () => _showComingSoon(context, 'Cancel Subscription'),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(color: AppColors.cardBorder, height: 1),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 6, 20, 6),
                  child: Text(
                    'App Info',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_about.png',
                  label: 'About Us',
                  onTap: () => _showComingSoon(context, 'About Us'),
                ),
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_privacy.png',
                  label: 'Privacy Policy',
                  onTap: () => _showComingSoon(context, 'Privacy Policy'),
                ),
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_version.png',
                  label: 'Version 1.01.52',
                  onTap: () {},
                ),
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_share.png',
                  label: 'Share App',
                  onTap: () => _showComingSoon(context, 'Share App'),
                ),
                _DrawerTile(
                  assetPath: 'assets/images/icons/drawer_logout.png',
                  label: 'Logout',
                  onTap: () async {
                    Navigator.pop(context);
                    await ref.read(authProvider.notifier).logout();
                    ref.read(listProvider.notifier).reset();
                    if (!context.mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String title) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$title will be available in the next update.')),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final String assetPath;
  final String label;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.assetPath,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(9),
        child: Image.asset(assetPath, fit: BoxFit.contain),
      ),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
    );
  }
}
