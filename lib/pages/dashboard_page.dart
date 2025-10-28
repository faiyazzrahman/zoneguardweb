import 'package:flutter/material.dart';
import '../widgets/Sidenav.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;
  String _searchQuery = '';
  String? _selectedCrimeType;
  String? _selectedSeverity;

  // Mock data for frontend
  Map<String, dynamic> _currentUser = {
    'username': 'Eram',
    'profile_picture': 'https://i.pravatar.cc/150?img=12',
  };

  final List<Map<String, dynamic>> _crimeCategories = [
    {'crime_type': 'Theft', 'severity': 'medium'},
    {'crime_type': 'Assault', 'severity': 'high'},
    {'crime_type': 'Fraud', 'severity': 'low'},
  ];

  final List<Map<String, dynamic>> _posts = [
    {
      'title': 'Car Theft at Dhanmondi',
      'description': 'A black car was stolen near Road 27 area.',
      'latitude': 23.7465,
      'longitude': 90.3760,
      'crime_categories': {'crime_type': 'Theft', 'severity': 'medium'},
      'profiles': {'username': 'John', 'profile_picture': 'https://i.pravatar.cc/150?img=5'},
      'is_anonymous': false,
      'evidence_metadata': {
        'files': [
          {'type': 'image/png', 'signed_url': 'https://picsum.photos/300'},
          {'type': 'image/png', 'signed_url': 'https://picsum.photos/301'}
        ]
      }
    },
    {
      'title': 'Street Fight at Mirpur',
      'description': 'Two groups got into a physical fight.',
      'latitude': 23.8103,
      'longitude': 90.4125,
      'crime_categories': {'crime_type': 'Assault', 'severity': 'high'},
      'profiles': {'username': 'Alex', 'profile_picture': 'https://i.pravatar.cc/150?img=11'},
      'is_anonymous': false,
      'evidence_metadata': {
        'files': [
          {'type': 'image/png', 'signed_url': 'https://picsum.photos/302'}
        ]
      }
    },
  ];

  @override
  @override
Widget build(BuildContext context) {
  final isWide = MediaQuery.of(context).size.width > 900;

  return Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 33, 150, 243),
            Color.fromARGB(255, 25, 118, 210),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (isWide)
               SideNav(
        currentIndex: _currentIndex,
        onTabSelected: (i) => setState(() => _currentIndex = i),
      ),
            Expanded(
              child: Column(
                children: [
                  _buildProfileBar(),
                  _buildSearchBar(),
                  _buildFilterRow(),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.only(top: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(30)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      child: _buildPostsList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    bottomNavigationBar:null,
  );
}


  Widget _buildProfileBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: NetworkImage(_currentUser['profile_picture']),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome Back,',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              Text(
                _currentUser['username'],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 26,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.25),
          borderRadius: BorderRadius.circular(35),
        ),
        child: TextField(
          onChanged: (value) => setState(() => _searchQuery = value),
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search reports...',
            hintStyle: TextStyle(color: Colors.white70),
            prefixIcon: Icon(Icons.search, color: Colors.white70),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: _buildFilterDropdown(
              'Crime Type',
              _selectedCrimeType,
              _crimeCategories.map((cat) => cat['crime_type'] as String).toList(),
              (value) => setState(() => _selectedCrimeType = value),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildFilterDropdown(
              'Severity',
              _selectedSeverity,
              ['low', 'medium', 'high', 'critical'],
              (value) => setState(() => _selectedSeverity = value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(
    String label,
    String? value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          hint: Text(label, style: const TextStyle(color: Colors.white70)),
          value: value,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
          dropdownColor: Colors.blue.shade800,
          style: const TextStyle(color: Colors.white),
          items: [
            DropdownMenuItem<String>(value: null, child: Text('All ${label}s')),
            ...items.map(
              (item) => DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              ),
            ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildPostsList() {
    final filtered = _posts.where((post) {
      final title = (post['title'] ?? '').toString().toLowerCase();
      final desc = (post['description'] ?? '').toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return title.contains(query) || desc.contains(query);
    }).toList();

    if (filtered.isEmpty) {
      return const Center(
        child: Text('No posts found', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      itemCount: filtered.length,
      itemBuilder: (context, index) => _buildPostCard(filtered[index]),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    final crimeCategory = post['crime_categories'] as Map<String, dynamic>?;
    final user = post['profiles'] as Map<String, dynamic>?;
    final evidence = post['evidence_metadata']?['files'] ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(user?['profile_picture'] ?? ''),
                radius: 22,
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?['username'] ?? 'User',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.blue.shade900,
                    ),
                  ),
                  if (crimeCategory != null)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getSeverityColor(crimeCategory['severity']),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        crimeCategory['severity'].toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white, fontSize: 10),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            post['title'],
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 6),
          Text(post['description'], style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 12),
          if (evidence.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(evidence[0]['signed_url']),
            ),
        ],
      ),
    );
  }

  Color _getSeverityColor(String? severity) {
    switch (severity?.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'high':
        return Colors.red;
      case 'critical':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }
}
