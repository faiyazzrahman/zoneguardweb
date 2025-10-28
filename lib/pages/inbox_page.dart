import 'package:flutter/material.dart';
import '../widgets/Sidenav.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> with SingleTickerProviderStateMixin {
  int _currentIndex = 3;
  late TabController _tabController;
  
  List<Map<String, dynamic>> _notifications = [];
  List<Map<String, dynamic>> _crimeAlerts = [];
  List<Map<String, dynamic>> _communityUpdates = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadDummyNotifications();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDummyNotifications() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      await Future.wait([
        _loadDummyGeneralNotifications(),
        _loadDummyCrimeAlerts(),
        _loadDummyCommunityUpdates(),
      ]);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadDummyGeneralNotifications() async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final dummyNotifications = [
      {
        'id': 'notif_1',
        'title': 'Welcome to SafeZone',
        'subtitle': 'Your community safety app is ready to use.',
        'time': _formatTime(DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String()),
        'type': 'welcome',
        'icon': Icons.waving_hand,
        'isRead': false,
        'priority': 'medium',
      },
      {
        'id': 'notif_2',
        'title': 'Safety Tip',
        'subtitle': 'Be aware of surroundings at night.',
        'time': _formatTime(DateTime.now().subtract(const Duration(hours: 2)).toIso8601String()),
        'type': 'safety_tip',
        'icon': Icons.lightbulb,
        'isRead': false,
        'priority': 'low',
      },
    ];

    setState(() => _notifications = dummyNotifications);
  }

  Future<void> _loadDummyCrimeAlerts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final dummyCrimeAlerts = [
      {
        'id': 'crime_1',
        'title': 'Theft Alert',
        'subtitle': 'Reported near Mirpur - Bicycle stolen',
        'time': _formatTime(DateTime.now().subtract(const Duration(minutes: 15)).toIso8601String()),
        'type': 'alert',
        'icon': Icons.shopping_bag,
        'isRead': false,
        'priority': 'high',
      },
      {
        'id': 'crime_2',
        'title': 'Assault Alert',
        'subtitle': 'Reported near Dhanmondi - Bar fight',
        'time': _formatTime(DateTime.now().subtract(const Duration(hours: 1)).toIso8601String()),
        'type': 'alert',
        'icon': Icons.person,
        'isRead': true,
        'priority': 'high',
      },
    ];

    setState(() => _crimeAlerts = dummyCrimeAlerts);
  }

  Future<void> _loadDummyCommunityUpdates() async {
    await Future.delayed(const Duration(milliseconds: 400));
    
    final dummyCommunityUpdates = [
      {
        'id': 'community_1',
        'title': 'Community Safety Meeting',
        'subtitle': 'Join us this Saturday at 3 PM.',
        'time': _formatTime(DateTime.now().subtract(const Duration(hours: 2)).toIso8601String()),
        'type': 'community',
        'icon': Icons.group,
        'isRead': false,
        'priority': 'medium',
      },
      {
        'id': 'community_2',
        'title': 'Police Patrol Update',
        'subtitle': 'Increased presence in Mirpur area.',
        'time': _formatTime(DateTime.now().subtract(const Duration(hours: 6)).toIso8601String()),
        'type': 'info',
        'icon': Icons.local_police,
        'isRead': true,
        'priority': 'low',
      },
    ];

    setState(() => _communityUpdates = dummyCommunityUpdates);
  }

  String _formatTime(String? timestamp) {
    if (timestamp == null) return 'Unknown';
    try {
      final dateTime = DateTime.parse(timestamp);
      final diff = DateTime.now().difference(dateTime);
      if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
      if (diff.inHours < 24) return '${diff.inHours} hrs ago';
      return '${diff.inDays} days ago';
    } catch (_) {
      return 'Unknown';
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'alert': return Colors.red;
      case 'info': return Colors.blue;
      case 'community': return Colors.green;
      default: return Colors.grey;
    }
  }

  Color _getPriorityColor(String priority, bool isDark) {
    switch (priority) {
      case 'high': return Colors.red;
      case 'medium': return Colors.orange;
      default: return isDark ? Colors.white70 : Colors.grey[600]!;
    }
  }

  void _markAsRead(String id, String tab) {
    setState(() {
      List<Map<String, dynamic>> target;
      if (tab == 'all') {
        target = _notifications;
      } else if (tab == 'alerts') {
        target = _crimeAlerts;
      } else {
        target = _communityUpdates;
      }
      for (var item in target) {
        if (item['id'] == id) item['isRead'] = true;
      }
    });
  }

  void _onNotificationTap(Map<String, dynamic> notification) {
    _markAsRead(notification['id'], _getCurrentTabName());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opened: ${notification['title']}')),
    );
  }

  String _getCurrentTabName() {
    switch (_tabController.index) {
      case 0: return 'all';
      case 1: return 'alerts';
      case 2: return 'community';
      default: return 'all';
    }
  }

  void _onTabSelected(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    switch (index) {
      case 0: Navigator.pushReplacementNamed(context, '/dashboard'); break;
      case 1: Navigator.pushReplacementNamed(context, '/map'); break;
      case 2: Navigator.pushReplacementNamed(context, '/post'); break;
      case 3: break;
      case 4: Navigator.pushReplacementNamed(context, '/settings'); break;
    }
  }

  Widget _buildNotificationsList(List<Map<String, dynamic>> list, String tabType) {
    if (list.isEmpty) {
      return const Center(child: Text('No notifications'));
    }

    return RefreshIndicator(
      onRefresh: _loadDummyNotifications,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final notif = list[index];
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final isRead = notif['isRead'] ?? false;
          return Card(
            elevation: isRead ? 1 : 3,
            child: ListTile(
              leading: Icon(notif['icon'], color: _getTypeColor(notif['type'])),
              title: Text(
                notif['title'] ?? '',
                style: TextStyle(fontWeight: isRead ? FontWeight.normal : FontWeight.bold),
              ),
              subtitle: Text(notif['subtitle'] ?? ''),
              trailing: Text(notif['time'] ?? ''),
              onTap: () => _onNotificationTap(notif),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalUnread = (_notifications.where((n) => !(n['isRead'] ?? false)).length +
        _crimeAlerts.where((n) => !(n['isRead'] ?? false)).length +
        _communityUpdates.where((n) => !(n['isRead'] ?? false)).length);

    return Scaffold(
      appBar: AppBar(
        title: Text('Inbox ($totalUnread)'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Alerts'),
            Tab(text: 'Community'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildNotificationsList([..._notifications, ..._crimeAlerts, ..._communityUpdates], 'all'),
                    _buildNotificationsList(_crimeAlerts, 'alerts'),
                    _buildNotificationsList(_communityUpdates, 'community'),
                  ],
                ),
      bottomNavigationBar: SideNav(
        currentIndex: _currentIndex,
        onTabSelected: _onTabSelected,
      ),
    );
  }
}
