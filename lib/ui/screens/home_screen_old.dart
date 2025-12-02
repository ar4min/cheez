import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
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
import '../../widgets/minimal_card.dart';
import '../../widgets/minimal_poi_card.dart';
import '../../widgets/minimal_category_chip.dart';
import '../../models/poi.dart';
import '../../models/poi_category.dart';
import '../../models/user.dart';
import '../../services/location_service.dart';
import '../../services/mock_data.dart';
import 'ai_chat_screen.dart';
import 'poi_detail_screen.dart';
import 'phone_auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService _locationService = LocationService();
  bool _isMapView = true;
  GoogleMapController? _mapController;
  double? _userLat;
  double? _userLon;
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  @override
  void dispose() {
    _mapController?.dispose();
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

  void _onPoiTap(Poi poi) {
    context.read<PoiBloc>().add(PoiInteractionRecorded(poi.id));
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PoiDetailScreen(poi: poi)),
    );
  }

  void _onCategoryFilterChanged(PoiCategory? category) {
    context.read<PoiBloc>().add(PoiFilterByCategory(category));
  }

  void _toggleView() {
    setState(() {
      _isMapView = !_isMapView;
    });
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        title: Text(
          'خروج از حساب',
          style: AppTheme.titleLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'آیا مطمئن هستید که می‌خواهید خارج شوید؟',
          style: AppTheme.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'انصراف',
              style: AppTheme.titleMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<AuthBloc>().add(AuthLogoutRequested());
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const PhoneAuthScreen()),
                (route) => false,
              );
            },
            child: Text(
              'خروج',
              style: AppTheme.titleMedium.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: BlocBuilder<PoiBloc, PoiState>(
        builder: (context, state) {
          if (state is PoiLoading || _userLat == null || _userLon == null) {
            return _buildLoadingState();
          }

          if (state is PoiError) {
            return _buildErrorState(state.message);
          }

          if (state is PoiLoaded) {
            return Stack(
              children: [
                _isMapView
                    ? _buildMapView(state.pois, state.selectedCategory)
                    : _buildListView(state.pois, state.selectedCategory),
                _buildCategoryFilters(state.selectedCategory),
                _buildViewToggleButton(),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.white,
      elevation: 0,
      title: Text(
        AppStrings.nearbyPlaces,
        style: AppTheme.titleLarge.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.logout_rounded,
            color: AppColors.textSecondary,
          ),
          onPressed: _handleLogout,
        ),
      ],
    );
  }

  Widget _buildCategoryFilters(PoiCategory? selectedCategory) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 56,
        color: AppColors.white,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingMd,
            vertical: AppTheme.spacingXs,
          ),
          children: [
            MinimalCategoryChip.all(
              isSelected: selectedCategory == null,
              onSelected: (_) => _onCategoryFilterChanged(null),
            ),
            const SizedBox(width: 8),
            ...PoiCategory.values.map((category) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: MinimalCategoryChip(
                  category: category,
                  isSelected: selectedCategory == category,
                  onSelected: (_) => _onCategoryFilterChanged(category),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildViewToggleButton() {
    return Positioned(
      bottom: 80,
      right: 16,
      child: MinimalCard(
        padding: const EdgeInsets.all(4),
        borderRadius: AppTheme.radiusFull,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildToggleOption(
              icon: Icons.map_rounded,
              isSelected: _isMapView,
              onTap: () => _toggleView(),
            ),
            _buildToggleOption(
              icon: Icons.list_rounded,
              isSelected: !_isMapView,
              onTap: () => _toggleView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleOption({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
        child: Icon(
          icon,
          color: isSelected ? AppColors.white : AppColors.textSecondary,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AiChatScreen(
              userLatitude: _userLat ?? MockData.mockLatitude,
              userLongitude: _userLon ?? MockData.mockLongitude,
            ),
          ),
        );
      },
      backgroundColor: AppColors.primary,
      elevation: 2,
      child: const Icon(
        Icons.auto_awesome,
        color: Colors.white,
      ),
    );
  }

  Widget _buildMapView(List<Poi> pois, PoiCategory? selectedCategory) {
    if (_userLat == null || _userLon == null) {
      return _buildLoadingState();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 56),
      child: GoogleMap(
        onMapCreated: (controller) => _mapController = controller,
        initialCameraPosition: CameraPosition(
          target: LatLng(_userLat!, _userLon!),
          zoom: 14.0,
        ),
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        markers: _buildMarkers(pois),
      ),
    );
  }

  Set<Marker> _buildMarkers(List<Poi> pois) {
    return pois.map((poi) {
      return Marker(
        markerId: MarkerId(poi.id),
        position: LatLng(poi.latitude, poi.longitude),
        infoWindow: InfoWindow(
          title: poi.nameFarsi,
          snippet: '${poi.category.name} • ${poi.rating} ⭐',
          onTap: () => _onPoiTap(poi),
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueAzure,
        ),
        onTap: () => _showPoiBottomSheet(poi),
      );
    }).toSet();
  }

  void _showPoiBottomSheet(Poi poi) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTheme.radiusLg),
          ),
        ),
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(
                    poi.category.icon,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        poi.nameFarsi,
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        poi.category.name,
                        style: AppTheme.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: AppColors.warning,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        poi.rating.toString(),
                        style: AppTheme.labelLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingLg),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    poi.addressFarsi,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingXl),
            MinimalButton(
              text: 'مشاهده جزئیات',
              onPressed: () {
                Navigator.pop(context);
                _onPoiTap(poi);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListView(List<Poi> pois, PoiCategory? selectedCategory) {
    return Padding(
      padding: const EdgeInsets.only(top: 56),
      child: ListView.builder(
        padding: const EdgeInsets.only(
          top: AppTheme.spacingMd,
          bottom: 80,
        ),
        itemCount: pois.length,
        itemBuilder: (context, index) {
          final poi = pois[index];
          return MinimalPoiCard(
            poi: poi,
            onTap: () => _onPoiTap(poi),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: AppTheme.spacingMd),
            Text(
              'خطا در بارگذاری',
              style: AppTheme.titleLarge.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppTheme.spacingXs),
            Text(
              message,
              style: AppTheme.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spacingXl),
            MinimalButton(
              text: 'تلاش مجدد',
              onPressed: _initializeLocation,
              width: 160,
            ),
          ],
        ),
      ),
    );
  }
}