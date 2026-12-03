import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../models/call_list.dart';
import '../../models/list_details.dart';
import '../../providers/auth_provider.dart';
import '../../providers/list_provider.dart';
import '../../widgets/calley_drawer.dart';
import '../../widgets/calling_lists_sheet.dart';
import '../../widgets/greeting_banner.dart';
import '../../widgets/list_stats_chart.dart';
import '../../widgets/primary_button.dart';
import '../settings/settings_screen.dart';

/// Frames 06 & 08: Main Dashboard (Load Number empty state & Calling List stats).
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _navIndex = 2;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncLists());
  }

  Future<void> _syncLists() async {
    final userId = ref.read(authProvider).user?.id ?? '';
    if (userId.isNotEmpty) {
      await ref.read(listProvider.notifier).refresh(userId);
    }
  }

  void _openCallingLists() {
    CallingListsSheet.show(context);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final listState = ref.watch(listProvider);

    return Scaffold(
      drawer: CalleyDrawer(onSyncData: _syncLists),
      appBar: AppBar(
        leading: Builder(
          builder: (ctx) => IconButton(
            tooltip: 'Menu',
            onPressed: () => Scaffold.of(ctx).openDrawer(),
            icon: Image.asset(
              'assets/images/icons/icon_menu.png',
              width: 20,
              height: 20,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Support',
            icon: Image.asset(
              'assets/images/icons/icon_support.png',
              width: 20,
              height: 20,
              fit: BoxFit.contain,
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Support team is online.')),
              );
            },
          ),
          IconButton(
            tooltip: 'Notifications',
            icon: Image.asset(
              'assets/images/icons/icon_bell.png',
              width: 20,
              height: 20,
              fit: BoxFit.contain,
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No new notifications.')),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _syncLists,
        child: listState.selectedList == null
            ? _EmptyDashboardBody(
                userName: user?.username ?? 'User',
                onStartCalling: _openCallingLists,
              )
            : _StatsDashboardBody(
                selectedList: listState.selectedList!,
                details: listState.details,
                isLoading: listState.isDetailsLoading,
                errorMessage: listState.errorMessage,
                onRetry: () => ref
                    .read(listProvider.notifier)
                    .selectList(listState.selectedList!),
                onChangeList: _openCallingLists,
              ),
      ),
      bottomNavigationBar: listState.selectedList == null
          ? _DashboardBottomNav(
              selectedIndex: _navIndex,
              onTap: (index) {
                setState(() => _navIndex = index);
                if (index == 1 || index == 2) {
                  _openCallingLists();
                } else if (index == 4) {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                }
              },
            )
          : null,
    );
  }
}

class _EmptyDashboardBody extends StatelessWidget {
  final String userName;
  final VoidCallback onStartCalling;

  const _EmptyDashboardBody({
    required this.userName,
    required this.onStartCalling,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        GreetingBanner(
          userName: userName,
          subtitle: 'Welcome to Calley!',
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: const BoxDecoration(
                  color: AppColors.navyHeader,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
                ),
                child: const Text(
                  'LOAD NUMBER TO CALL',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
                child: Column(
                  children: [
                    RichText(
                      textAlign: TextAlign.center,
                      text: const TextSpan(
                        text: 'Visit ',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                        children: [
                          TextSpan(
                            text: 'https://app.getcalley.com',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(
                            text:
                                ' to upload numbers that you wish to call using Calley Mobile App.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Image.asset(
                        'assets/images/load_number_illustration.png',
                        height: 215,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.doneText,
                  width: 1.5,
                ),
              ),
              child: IconButton(
                icon: Image.asset(
                  'assets/images/whatsapp_icon.png',
                  width: 28,
                  height: 28,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('WhatsApp support selected.')),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: 'Start Calling Now',
                onPressed: onStartCalling,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatsDashboardBody extends StatelessWidget {
  final CallList selectedList;
  final ListDetails? details;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final VoidCallback onChangeList;

  const _StatsDashboardBody({
    required this.selectedList,
    required this.details,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.onChangeList,
  });

  @override
  Widget build(BuildContext context) {
    final badgeLetter = selectedList.name.trim().isNotEmpty
        ? selectedList.name.trim()[0].toUpperCase()
        : 'L';

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onChangeList,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedList.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${details?.totalCalls ?? 0}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'CALLS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badgeLetter,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 36),
            child: Column(
              children: [
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.error, fontSize: 14),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Retry'),
                ),
              ],
            ),
          )
        else if (details != null) ...[
          const SizedBox(height: 16),
          ListStatsChart(details: details!),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: _StatusCountCard(
                  label: 'Pending',
                  count: details!.pending,
                  bgColor: AppColors.pendingBg,
                  accentColor: AppColors.pendingChart,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatusCountCard(
                  label: 'Done',
                  count: details!.called,
                  bgColor: AppColors.doneBg,
                  accentColor: AppColors.doneText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatusCountCard(
                  label: 'Schedule',
                  count: details!.rescheduled,
                  bgColor: AppColors.scheduleBg,
                  accentColor: AppColors.scheduleText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Star Calling Now',
            onPressed: onChangeList,
          ),
        ],
      ],
    );
  }
}

class _StatusCountCard extends StatelessWidget {
  final String label;
  final int count;
  final Color bgColor;
  final Color accentColor;

  const _StatusCountCard({
    required this.label,
    required this.count,
    required this.bgColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 48,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    text: count.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    children: const [
                      TextSpan(
                        text: ' Calls',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _DashboardBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _DashboardBottomNav({
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavIcon(
              assetPath: 'assets/images/icons/nav_home.png',
              selected: selectedIndex == 0,
              onTap: () => onTap(0),
            ),
            _NavIcon(
              assetPath: 'assets/images/icons/nav_card.png',
              selected: selectedIndex == 1,
              onTap: () => onTap(1),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onTap(2),
              child: Container(
                width: 64,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  'assets/images/icons/nav_play.png',
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            _NavIcon(
              assetPath: 'assets/images/icons/nav_phone.png',
              selected: selectedIndex == 3,
              onTap: () => onTap(3),
            ),
            _NavIcon(
              assetPath: 'assets/images/icons/nav_calendar.png',
              selected: selectedIndex == 4,
              onTap: () => onTap(4),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final String assetPath;
  final bool selected;
  final VoidCallback onTap;

  const _NavIcon({
    required this.assetPath,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Opacity(
        opacity: selected ? 1.0 : 0.78,
        child: Image.asset(
          assetPath,
          width: 22,
          height: 22,
          fit: BoxFit.contain,
        ),
      ),
      onPressed: onTap,
    );
  }
}
