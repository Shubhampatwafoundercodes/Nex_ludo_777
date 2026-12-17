import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/notification_model.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/notification_provider.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _selectedTab = 0; // 0: ALERTS, 1: ACTIVITY

  late final ScrollController _alertsScrollController;
  late final ScrollController _activityScrollController;

  @override
  void initState() {
    super.initState();
    _alertsScrollController = ScrollController()..addListener(_onAlertsScroll);
    _activityScrollController = ScrollController()..addListener(_onActivityScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().fetchNotifications();
    });
  }

  @override
  void dispose() {
    _alertsScrollController.removeListener(_onAlertsScroll);
    _activityScrollController.removeListener(_onActivityScroll);
    _alertsScrollController.dispose();
    _activityScrollController.dispose();
    super.dispose();
  }

  void _onAlertsScroll() {
    if (_alertsScrollController.position.pixels >=
        _alertsScrollController.position.maxScrollExtent - 200) {
      final provider = context.read<NotificationProvider>();
      if (provider.hasMoreAlerts && !provider.isLoadingMoreAlerts) {
        provider.fetchMoreAlerts();
      }
    }
  }

  void _onActivityScroll() {
    if (_activityScrollController.position.pixels >=
        _activityScrollController.position.maxScrollExtent - 200) {
      final provider = context.read<NotificationProvider>();
      if (provider.hasMoreActivity && !provider.isLoadingMoreActivity) {
        provider.fetchMoreActivity();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      appBar: AppBar(
        backgroundColor: const Color(0xFF090D16),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const Text(
              'Notifications',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
              ),
            ),
            if (notificationProvider.unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${notificationProvider.unreadCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 22),
            onPressed: () {
              context.read<NotificationProvider>().fetchNotifications();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Pill Selector: ALERTS & ACTIVITY ──────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF131B2E),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    _buildTabItem(
                      label: 'ALERTS',
                      count: notificationProvider.alerts.length,
                      index: 0,
                    ),
                    _buildTabItem(
                      label: 'ACTIVITY',
                      count: notificationProvider.activity.length,
                      index: 1,
                    ),
                  ],
                ),
              ),
            ),

            // ── Tab Content ──────────────────────────────────────────
            Expanded(
              child: notificationProvider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF8B5CF6),
                      ),
                    )
                  : _selectedTab == 0
                      ? _buildAlertsTab(notificationProvider)
                      : _buildActivityTab(notificationProvider),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tab Button Builder ──────────────────────────────────────────────
  Widget _buildTabItem({
    required String label,
    required int count,
    required int index,
  }) {
    final isSelected = _selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF8B5CF6) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF8B5CF6).withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  fontFamily: 'Poppins',
                  letterSpacing: 0.5,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withOpacity(0.25)
                        : const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── ALERTS Tab View ────────────────────────────────────────────────
  Widget _buildAlertsTab(NotificationProvider provider) {
    if (provider.alerts.isEmpty) {
      return _buildEmptyState(
        title: 'NO ALERTS YET',
        subtitle: 'Opponent joins, announcements, and match results will show here.',
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF8B5CF6),
      backgroundColor: const Color(0xFF1E293B),
      onRefresh: () async {
        await provider.fetchNotifications(showLoading: false);
      },
      child: ListView.builder(
        controller: _alertsScrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: provider.alerts.length + (provider.isLoadingMoreAlerts ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == provider.alerts.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFF8B5CF6),
                  ),
                ),
              ),
            );
          }

          final item = provider.alerts[index];
          return _buildNotificationCard(item);
        },
      ),
    );
  }

  // ── ACTIVITY Tab View ──────────────────────────────────────────────
  Widget _buildActivityTab(NotificationProvider provider) {
    if (provider.activity.isEmpty) {
      return _buildEmptyState(
        title: 'NO ACTIVITY YET',
        subtitle: 'Your deposit, withdrawal, and game history activities will appear here.',
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF8B5CF6),
      backgroundColor: const Color(0xFF1E293B),
      onRefresh: () async {
        await provider.fetchNotifications(showLoading: false);
      },
      child: ListView.builder(
        controller: _activityScrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: provider.activity.length + (provider.isLoadingMoreActivity ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == provider.activity.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFF8B5CF6),
                  ),
                ),
              ),
            );
          }

          final item = provider.activity[index];
          return _buildNotificationCard(item);
        },
      ),
    );
  }

  // ── Notification Card Component ─────────────────────────────────────
  Widget _buildNotificationCard(NotificationItemModel item) {
    final styling = _getItemStyling(item);

    return GestureDetector(
      onTap: () => _showNotificationDetailModal(context, item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: item.isRead ? const Color(0xFF1E293B) : const Color(0xFF8B5CF6).withOpacity(0.5),
            width: item.isRead ? 1.0 : 1.5,
          ),
          boxShadow: item.isRead
              ? []
              : [
                  BoxShadow(
                    color: const Color(0xFF8B5CF6).withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Circular Icon Container
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: styling.iconBgColor,
              ),
              child: Icon(styling.icon, color: styling.iconColor, size: 22),
            ),
            const SizedBox(width: 14),

            // Title & Subtitle + Category Tag
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title ?? 'Notification',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                      if (!item.isRead) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF8B5CF6),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.message?.isNotEmpty == true
                        ? item.message!
                        : item.subtitle ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13,
                      height: 1.3,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Status / Category Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: styling.badgeBgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: styling.badgeBorderColor),
                    ),
                    child: Text(
                      styling.badgeText,
                      style: TextStyle(
                        color: styling.badgeTextColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Time Ago
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (item.roomCode != null && item.roomCode!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '#${item.roomCode}',
                      style: const TextStyle(
                        color: Color(0xFF38BDF8),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  item.timeAgo ?? '',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Detail Modal Bottom Sheet ───────────────────────────────────────
  void _showNotificationDetailModal(BuildContext context, NotificationItemModel item) {
    final styling = _getItemStyling(item);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: Color(0xFF1E293B), width: 1.5),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF334155),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Header: Icon + Title
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: styling.iconBgColor,
                    ),
                    child: Icon(styling.icon, color: styling.iconColor, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title ?? 'Notification Detail',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        if (item.timeAgo != null && item.timeAgo!.isNotEmpty)
                          Text(
                            item.timeAgo!,
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                              fontFamily: 'Poppins',
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(color: Color(0xFF1E293B)),
              const SizedBox(height: 14),

              // Full Message Body
              Text(
                item.message?.isNotEmpty == true
                    ? item.message!
                    : item.subtitle ?? 'No details provided.',
                style: const TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 14,
                  height: 1.5,
                  fontFamily: 'Poppins',
                ),
              ),

              // Additional Data section if roomCode / gameId present
              if (item.roomCode != null && item.roomCode!.isNotEmpty) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.meeting_room_rounded, color: Color(0xFF38BDF8), size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Room Code: ${item.roomCode}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded, color: Color(0xFF38BDF8), size: 18),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: item.roomCode!));
                          AppToast.showSuccess(context, 'Room code copied to clipboard!');
                        },
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Close / Action Button
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B5CF6).withOpacity(0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'CLOSE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── EMPTY STATE Builder ─────────────────────────────────────────────
  Widget _buildEmptyState({
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF8B5CF6).withOpacity(0.12),
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 46,
                color: Color(0xFF8B5CF6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: 1.1,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 14,
                height: 1.4,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B5CF6).withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Text(
                  'START PLAYING',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── HELPER: Item Styling Resolver ────────────────────────────────────
  _ItemStyling _getItemStyling(NotificationItemModel item) {
    final cat = (item.category ?? item.type ?? '').toLowerCase();

    if (cat.contains('announcement')) {
      return _ItemStyling(
        icon: Icons.campaign_rounded,
        iconBgColor: const Color(0xFFFEF3C7),
        iconColor: const Color(0xFFD97706),
        badgeText: 'ANNOUNCEMENT',
        badgeBgColor: const Color(0xFF78350F).withOpacity(0.5),
        badgeBorderColor: const Color(0xFFF59E0B),
        badgeTextColor: const Color(0xFFFBBF24),
      );
    }

    if (cat.contains('match_result')) {
      final isWon = item.isWon == true;
      return _ItemStyling(
        icon: isWon ? Icons.emoji_events_rounded : Icons.sports_esports_rounded,
        iconBgColor: isWon ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
        iconColor: isWon ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        badgeText: isWon ? 'MATCH WON' : 'MATCH RESULT',
        badgeBgColor: isWon
            ? const Color(0xFF064E3B).withOpacity(0.6)
            : const Color(0xFF7F1D1D).withOpacity(0.6),
        badgeBorderColor: isWon ? const Color(0xFF059669) : const Color(0xFFDC2626),
        badgeTextColor: isWon ? const Color(0xFF10B981) : const Color(0xFFFCA5A5),
      );
    }

    if (cat.contains('match_start')) {
      return _ItemStyling(
        icon: Icons.play_circle_filled_rounded,
        iconBgColor: const Color(0xFFEFF6FF),
        iconColor: const Color(0xFF3B82F6),
        badgeText: 'MATCH STARTED',
        badgeBgColor: const Color(0xFF1E3A8A).withOpacity(0.6),
        badgeBorderColor: const Color(0xFF2563EB),
        badgeTextColor: const Color(0xFF60A5FA),
      );
    }

    if (cat.contains('deposit') || cat.contains('credit')) {
      return _ItemStyling(
        icon: Icons.arrow_downward_rounded,
        iconBgColor: const Color(0xFFECFDF5),
        iconColor: const Color(0xFF10B981),
        badgeText: 'DEPOSIT',
        badgeBgColor: const Color(0xFF064E3B).withOpacity(0.6),
        badgeBorderColor: const Color(0xFF059669),
        badgeTextColor: const Color(0xFF10B981),
      );
    }

    // Default styling
    return _ItemStyling(
      icon: Icons.notifications_rounded,
      iconBgColor: const Color(0xFFF3E8FF),
      iconColor: const Color(0xFF8B5CF6),
      badgeText: item.type?.toUpperCase() ?? 'NOTIFICATION',
      badgeBgColor: const Color(0xFF581C87).withOpacity(0.5),
      badgeBorderColor: const Color(0xFF9333EA),
      badgeTextColor: const Color(0xFFC084FC),
    );
  }
}

class _ItemStyling {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String badgeText;
  final Color badgeBgColor;
  final Color badgeBorderColor;
  final Color badgeTextColor;

  _ItemStyling({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.badgeText,
    required this.badgeBgColor,
    required this.badgeBorderColor,
    required this.badgeTextColor,
  });
}
