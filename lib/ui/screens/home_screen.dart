import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shimmer/shimmer.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/poi/poi_bloc.dart';
import '../../bloc/poi/poi_event.dart';
import '../../bloc/poi/poi_state.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../constants/app_theme.dart';
import '../../widgets/minimal_button.dart';
import '../../widgets/suggestion_card.dart';
import '../../widgets/minimal_poi_card.dart';
import '../../widgets/map_search_bar.dart';
import '../../widgets/ai_chat_fab.dart';
import '../../widgets/custom_toast.dart';
import '../../models/poi.dart';
import '../../models/poi_category.dart';
import '../../models/user.dart';
import '../../services/location_service.dart';
import '../../services/mock_data.dart';
import 'ai_chat_screen.dart';
import 'poi_detail_screen.dart';
import 'phone_auth_screen.dart';
import 'location_picker_screen.dart';
import 'profile_screen.dart';
import 'trip_planning_screen.dart';
import '../../widgets/animated_page_route.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService _locationService = LocationService();
  final ScrollController _scrollController = ScrollController();
  final MapController _mapController = MapController();
  double? _userLat;
  double? _userLon;
  User? _currentUser;
  final bool _showMap = false;
  String? _selectedCategory;
  bool _isManualLocation = false; // Track if user manually selected location

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeLocation() async {
    try {
      final position = await _locationService.getCurrentLocation();

      if (position != null) {
        setState(() {
          _userLat = position.latitude;
          _userLon = position.longitude;
        });
      } else {
        setState(() {
          _userLat = MockData.mockLatitude;
          _userLon = MockData.mockLongitude;
        });
      }

      if (mounted) {
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthAuthenticated) {
          _currentUser = authState.user;
        }

        if (_userLat != null && _userLon != null) {
          context.read<PoiBloc>().add(
                PoiLoadRequested(
                  latitude: _userLat!,
                  longitude: _userLon!,
                  user: _currentUser,
                ),
              );
        }
      }
    } catch (e) {
      setState(() {
        _userLat = MockData.mockLatitude;
        _userLon = MockData.mockLongitude;
      });

      if (mounted) {
        context.read<PoiBloc>().add(
              PoiLoadRequested(
                latitude: _userLat!,
                longitude: _userLon!,
                user: _currentUser,
              ),
            );
      }
    }
  }

  void _openProfile() {
    Navigator.of(context).push(
      AnimatedPageRoute(
        child: const ProfileScreen(),
      ),
    );
  }

  Future<void> _openLocationPicker() async {
    if (_userLat == null || _userLon == null) return;

    final result = await Navigator.of(context).push<Map<String, double>?>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initialLatitude: _userLat!,
          initialLongitude: _userLon!,
        ),
      ),
    );

    if (result == null) {
      // User chose to use current GPS location
      setState(() {
        _isManualLocation = false;
      });
      _initializeLocation();
    } else {
      // User selected a custom location
      setState(() {
        _userLat = result['latitude'];
        _userLon = result['longitude'];
        _isManualLocation = true;
      });
      // Reload POIs with new location
      context.read<PoiBloc>().add(PoiLoadRequested(
            latitude: _userLat!,
            longitude: _userLon!,
            user: _currentUser,
          ));
    }
  }

  void _moveToLocation(double lat, double lon, String displayName) {
    setState(() {
      _userLat = lat;
      _userLon = lon;
      _isManualLocation = true;
    });

    // Move map to location
    _mapController.move(LatLng(lat, lon), 15.0);

    // Reload POIs with new location
    context.read<PoiBloc>().add(PoiLoadRequested(
          latitude: lat,
          longitude: lon,
          user: _currentUser,
        ));

    // Show success message
    CustomToast.show(
      context,
      message: 'منتقل شدید به: $displayName',
      type: ToastType.success,
      duration: const Duration(seconds: 2),
    );
  }

  void _handleCategoryFilter(String? category) {
    setState(() {
      _selectedCategory = category;
    });
    context.read<PoiBloc>().add(
          PoiFilterByCategory(category: category),
        );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    // شب دیر (00:00 - 05:00): ماه سیاه
    if (hour < 5) {
      return '🌑';
    // صبح (05:00 - 12:00): خورشید کامل
    } else if (hour < 12) {
      return '🌞';
    // ظهر (12:00 - 17:00): خورشید با ابر
    } else if (hour < 17) {
      return '⛅';
    // عصر (17:00 - 20:00): غروب
    } else if (hour < 20) {
      return '🌇';
    // شب (20:00 - 00:00): ماه هلال
    } else {
      return '🌙';
    }
  }

  String _getGreetingText() {
    final hour = DateTime.now().hour;
    if (hour < 5) {
      return 'شب بخیر';
    } else if (hour < 12) {
      return 'صبح بخیر';
    } else if (hour < 17) {
      return 'ظهر بخیر';
    } else if (hour < 20) {
      return 'عصر بخیر';
    } else {
      return 'شب بخیر';
    }
  }

  String _getSuggestionReason(Poi poi) {
    // Create friendly suggestion reasons
    final reasons = [
      'نزدیک شماست و امتیاز عالی دارد',
      'بسیاری از کاربران از اینجا راضی بوده‌اند',
      'مناسب برای امروز عصر',
      'یکی از بهترین‌های منطقه',
      'پیشنهاد ویژه برای شما',
    ];
    return reasons[poi.id.hashCode % reasons.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          BlocBuilder<PoiBloc, PoiState>(
            builder: (context, state) {
              return SafeArea(
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                // Header Section
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(AppTheme.spacingXl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Bar - New Design
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // لوگو - سمت راست
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.near_me_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            // سلام و امروز کجا می‌ری - وسط
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        _getGreeting(),
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _getGreetingText(),
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'امروز کجا می‌ری؟',
                                    style: AppTheme.titleLarge.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // دکمه‌های GPS و پروفایل - سمت چپ
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // GPS button
                                IconButton(
                                  icon: Icon(
                                    _isManualLocation ? Icons.location_on : Icons.my_location,
                                    color: _isManualLocation ? AppColors.secondary : AppColors.textSecondary,
                                    size: 24,
                                  ),
                                  onPressed: _openLocationPicker,
                                  tooltip: _isManualLocation ? 'موقعیت انتخابی' : 'موقعیت فعلی',
                                ),
                                // Profile button
                                IconButton(
                                  icon: const Icon(
                                    Icons.person_rounded,
                                    color: AppColors.textSecondary,
                                    size: 24,
                                  ),
                                  onPressed: _openProfile,
                                  tooltip: 'پروفایل',
                                ),
                              ],
                            ),
                          ],
                        ),

                      ],
                    ),
                  ),
                ),

                // Quick Categories
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.only(
                      left: AppTheme.spacingXl,
                      right: AppTheme.spacingXl,
                      bottom: AppTheme.spacingLg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'دنبال چی می‌گردی؟',
                          style: AppTheme.titleLarge.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingMd),
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: PoiCategory.values.length,
                            itemBuilder: (context, index) {
                              final category = PoiCategory.values[index];
                              final isSelected = _selectedCategory == category.name;

                              return GestureDetector(
                                onTap: () => _handleCategoryFilter(
                                  isSelected ? null : category.name,
                                ),
                                child: Container(
                                  width: 80,
                                  margin: EdgeInsets.only(
                                    right: index == 0 ? 0 : AppTheme.spacingSm,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                            ? AppColors.primary
                                            : AppColors.white,
                                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                          boxShadow: [
                                            BoxShadow(
                                              color: isSelected
                                                ? AppColors.primary.withOpacity(0.3)
                                                : Colors.black.withOpacity(0.05),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          category.icon,
                                          color: isSelected
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        category.name,
                                        style: AppTheme.labelSmall.copyWith(
                                          color: isSelected
                                            ? AppColors.primary
                                            : AppColors.textSecondary,
                                          fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Trip Planning Feature Card
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingXl,
                      vertical: AppTheme.spacingMd,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          AnimatedPageRoute(
                            child: const TripPlanningScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary.withOpacity(0.1),
                              AppColors.secondary.withOpacity(0.15),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [AppColors.primary, AppColors.secondary],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.card_travel_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'برنامه‌ریزی سفر',
                                    style: AppTheme.titleMedium.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'با هوش مصنوعی سفر خودت رو برنامه‌ریزی کن',
                                    style: AppTheme.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_back_ios_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Map Section (Small and Secondary)
                if (_showMap) ...[
                  SliverToBoxAdapter(
                    child: Container(
                      height: 200,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingXl,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        child: _userLat != null && _userLon != null
                            ? Stack(
                                children: [
                                  FlutterMap(
                                    mapController: _mapController,
                                    options: MapOptions(
                                      initialCenter: LatLng(_userLat!, _userLon!),
                                      initialZoom: 17.5,
                                      minZoom: 13.0,
                                      maxZoom: 19.0,
                                    ),
                                    children: [
                                      // OpenStreetMap Standard Tile Layer
                                      TileLayer(
                                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                        userAgentPackageName: 'com.nearby.nearby',
                                        maxZoom: 19,
                                        tileDisplay: const TileDisplay.fadeIn(),
                                      ),
                                  // POI Markers
                                  if (state is PoiLoaded)
                                    MarkerLayer(
                                      markers: state.filteredPois.map((poi) {
                                        return Marker(
                                          point: LatLng(poi.latitude, poi.longitude),
                                          width: 40,
                                          height: 40,
                                          child: GestureDetector(
                                            onTap: () {
                                              Navigator.of(context).push(
                                                AnimatedPageRoute(
                                                  child: PoiDetailScreen(
                                                    poi: poi,
                                                    userLatitude: _userLat,
                                                    userLongitude: _userLon,
                                                  ),
                                                ),
                                              );
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: poi.category.color,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 2,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withOpacity(0.2),
                                                    blurRadius: 4,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: Icon(
                                                poi.category.icon,
                                                color: Colors.white,
                                                size: 20,
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  // User Location Marker
                                  MarkerLayer(
                                    markers: [
                                      Marker(
                                        point: LatLng(_userLat!, _userLon!),
                                        width: 50,
                                        height: 50,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withOpacity(0.3),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Container(
                                              width: 16,
                                              height: 16,
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 2,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              // Custom Zoom Controls
                                  Positioned(
                                    bottom: 16,
                                    right: 16,
                                    child: Column(
                                      children: [
                                        // Zoom In
                                        Container(
                                          decoration: BoxDecoration(
                                            color: AppColors.white,
                                            borderRadius: const BorderRadius.only(
                                              topLeft: Radius.circular(AppTheme.radiusSm),
                                              topRight: Radius.circular(AppTheme.radiusSm),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.1),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: IconButton(
                                            icon: const Icon(Icons.add, size: 20),
                                            color: AppColors.textPrimary,
                                            onPressed: () {
                                              final currentZoom = _mapController.camera.zoom;
                                              _mapController.move(
                                                _mapController.camera.center,
                                                currentZoom + 1,
                                              );
                                            },
                                            padding: const EdgeInsets.all(8),
                                            constraints: const BoxConstraints(),
                                          ),
                                        ),
                                        Container(
                                          height: 1,
                                          width: 40,
                                          color: AppColors.surfaceVariant,
                                        ),
                                        // Zoom Out
                                        Container(
                                          decoration: BoxDecoration(
                                            color: AppColors.white,
                                            borderRadius: const BorderRadius.only(
                                              bottomLeft: Radius.circular(AppTheme.radiusSm),
                                              bottomRight: Radius.circular(AppTheme.radiusSm),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.1),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: IconButton(
                                            icon: const Icon(Icons.remove, size: 20),
                                            color: AppColors.textPrimary,
                                            onPressed: () {
                                              final currentZoom = _mapController.camera.zoom;
                                              _mapController.move(
                                                _mapController.camera.center,
                                                currentZoom - 1,
                                              );
                                            },
                                            padding: const EdgeInsets.all(8),
                                            constraints: const BoxConstraints(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Search Bar
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    child: MapSearchBar(
                                      onLocationSelected: _moveToLocation,
                                    ),
                                  ),
                                ],
                              )
                            : Shimmer.fromColors(
                                baseColor: AppColors.surfaceVariant,
                                highlightColor: AppColors.surface,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.map_outlined,
                                        size: 48,
                                        color: AppColors.textTertiary.withOpacity(0.3),
                                      ),
                                      const SizedBox(height: AppTheme.spacingSm),
                                      Text(
                                        'در حال یافتن موقعیت...',
                                        style: AppTheme.bodyMedium.copyWith(
                                          color: AppColors.textTertiary.withOpacity(0.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppTheme.spacingXl),
                  ),
                ],

                // Suggestions Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: AppTheme.spacingXl,
                      right: AppTheme.spacingXl,
                      bottom: AppTheme.spacingMd,
                    ),
                    child: Text(
                      'نزدیک‌ترین‌ها به تو',
                      style: AppTheme.titleLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                // Suggestion Cards
                if (state is PoiLoaded && state.filteredPois.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 240,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(
                          right: AppTheme.spacingMd,
                          bottom: AppTheme.spacingMd,
                        ),
                        itemCount: state.filteredPois.length > 5 ? 5 : state.filteredPois.length,
                        itemBuilder: (context, index) {
                          final poi = state.filteredPois[index];
                          return SuggestionCard(
                            poi: poi,
                            reason: _getSuggestionReason(poi),
                            onTap: () {
                              Navigator.of(context).push(
                                AnimatedPageRoute(
                                  child: PoiDetailScreen(
                                    poi: poi,
                                    userLatitude: _userLat,
                                    userLongitude: _userLon,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],

                // All Places Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: AppTheme.spacingXl,
                      right: AppTheme.spacingXl,
                      top: AppTheme.spacingMd,
                      bottom: AppTheme.spacingMd,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'همه مکان‌ها',
                          style: AppTheme.titleLarge.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (state is PoiLoaded)
                          Text(
                            '${state.filteredPois.length} مکان',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // All Places List
                if (state is PoiLoading)
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return Shimmer.fromColors(
                          baseColor: AppColors.surfaceVariant,
                          highlightColor: AppColors.white,
                          child: Container(
                            margin: const EdgeInsets.only(
                              left: AppTheme.spacingLg,
                              right: AppTheme.spacingLg,
                              bottom: AppTheme.spacingMd,
                            ),
                            padding: const EdgeInsets.all(AppTheme.spacingMd),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                  ),
                                ),
                                const SizedBox(width: AppTheme.spacingMd),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        height: 16,
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceVariant,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        width: 100,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceVariant,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: 5,
                    ),
                  )
                else if (state is PoiLoaded)
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final poi = state.filteredPois[index];
                        return MinimalPoiCard(
                          poi: poi,
                          userLat: _userLat,
                          userLon: _userLon,
                          onTap: () {
                            Navigator.of(context).push(
                              AnimatedPageRoute(
                                child: PoiDetailScreen(
                                  poi: poi,
                                  userLatitude: _userLat,
                                  userLongitude: _userLon,
                                ),
                              ),
                            );
                          },
                        );
                      },
                      childCount: state.filteredPois.length,
                    ),
                  )
                else if (state is PoiError)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: AppTheme.spacingMd),
                          Text(
                            state.message,
                            style: AppTheme.bodyLarge.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // آیکون
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.location_off_rounded,
                              size: 40,
                              color: AppColors.primary.withOpacity(0.6),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // عنوان
                          Text(
                            'مکانی یافت نشد',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // توضیح
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 48),
                            child: Text(
                              'فیلترها را تغییر دهید یا مکان دیگری را انتخاب کنید',
                              textAlign: TextAlign.center,
                              style: AppTheme.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Bottom padding
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppTheme.spacing4xl),
                ),
              ],
            ),
          );
            },
          ),
          // ویجت چت شناور - گوشه پایین سمت چپ
          AiChatFab(
            userLatitude: _userLat,
            userLongitude: _userLon,
          ),
        ],
      ),
    );
  }
}