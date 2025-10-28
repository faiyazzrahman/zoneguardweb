import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/bottom_nav.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with TickerProviderStateMixin {
  int _currentIndex = 1;
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isLoadingPosts = false;
  String _selectedMapStyle = 'standard';
  bool _showCrimeLocations = true;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;

  final MapController _mapController = MapController();
  LatLng? _currentLocation = const LatLng(23.8103, 90.4125);
  String? _errorMessage;

  final List<Map<String, dynamic>> _mockPosts = [
    {
      'title': 'Theft at Banani',
      'latitude': 23.7935,
      'longitude': 90.4042,
      'severity': 'high',
      'crime_type': 'theft'
    },
    {
      'title': 'Vandalism at Dhanmondi',
      'latitude': 23.7465,
      'longitude': 90.3760,
      'severity': 'medium',
      'crime_type': 'vandalism'
    },
    {
      'title': 'Noise Complaint at Gulshan',
      'latitude': 23.7910,
      'longitude': 90.4160,
      'severity': 'low',
      'crime_type': 'noise complaint'
    },
  ];

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fabAnimationController, curve: Curves.easeInOut),
    );
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  Color _getCrimeColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.yellow;
      default:
        return Colors.grey;
    }
  }

  IconData _getCrimeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'theft':
        return Icons.security;
      case 'vandalism':
        return Icons.warning;
      case 'assault':
        return Icons.warning_amber;
      case 'noise complaint':
        return Icons.volume_up;
      default:
        return Icons.report;
    }
  }

  List<Marker> _buildMarkers() {
    final markers = <Marker>[];

    // Current location marker
    if (_currentLocation != null) {
      markers.add(
        Marker(
          point: _currentLocation!,
          width: 60,
          height: 60,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 30),
          ),
        ),
      );
    }

    // Mock crime data
    if (_showCrimeLocations) {
      for (var post in _mockPosts) {
        if (_searchQuery.isNotEmpty &&
            !post['title'].toLowerCase().contains(_searchQuery.toLowerCase())) {
          continue;
        }

        markers.add(
          Marker(
            point: LatLng(post['latitude'], post['longitude']),
            width: 50,
            height: 50,
            child: GestureDetector(
              onTap: () => _showCrimeDetails(post),
              child: Container(
                decoration: BoxDecoration(
                  color: _getCrimeColor(post['severity']),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Icon(
                  _getCrimeIcon(post['crime_type']),
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        );
      }
    }

    return markers;
  }

  void _showCrimeDetails(Map<String, dynamic> post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getCrimeColor(post['severity']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getCrimeIcon(post['crime_type']),
                    color: _getCrimeColor(post['severity']),
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    post['title'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Severity: ${post['severity']}',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  String _getTileUrl() {
    switch (_selectedMapStyle) {
      case 'satellite':
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case 'dark':
        return 'https://tiles.stadiamaps.com/tiles/alidade_smooth_dark/{z}/{x}/{y}{r}.png';
      case 'terrain':
        return 'https://stamen-tiles.a.ssl.fastly.net/terrain/{z}/{x}/{y}.png';
      default:
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crime Map', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(
              _showCrimeLocations ? Icons.visibility : Icons.visibility_off,
              color: Colors.black,
            ),
            onPressed: () =>
                setState(() => _showCrimeLocations = !_showCrimeLocations),
          ),
          IconButton(
            icon: const Icon(Icons.layers, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Search Bar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search crimes...',
                    border: InputBorder.none,
                    prefixIcon:
                        const Icon(Icons.search, color: Colors.grey, size: 22),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon:
                                const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () => setState(() => _searchQuery = ''),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Map
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _currentLocation!,
                          initialZoom: 13,
                          maxZoom: 18,
                          minZoom: 3,
                        ),
                        children: [
                          TileLayer(urlTemplate: _getTileUrl()),
                          MarkerLayer(markers: _buildMarkers()),
                        ],
                      ),
                      if (_isLoading || _isLoadingPosts)
                        const Center(
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.blue),
                          ),
                        ),
                      if (_errorMessage != null)
                        Positioned(
                          top: 16,
                          left: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 14),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabAnimation,
        child: FloatingActionButton(
          onPressed: () {
            setState(() => _currentLocation =
                const LatLng(23.8103, 90.4125)); // mock refresh
          },
          backgroundColor: Colors.blue,
          child: const Icon(Icons.my_location, color: Colors.white),
        ),
      ),
      bottomNavigationBar: SideNav(
        currentIndex: _currentIndex,
        onTabSelected: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
