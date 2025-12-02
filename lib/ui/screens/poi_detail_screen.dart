import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_theme.dart';
import '../../constants/app_strings.dart';
import '../../constants/app_assets.dart';
import '../../models/poi.dart';
import '../../models/poi_category.dart';
import '../../services/poi_analysis_service.dart';
import '../../services/distance_service.dart';
import '../../services/share_service.dart';
import '../../widgets/ai_chat_fab.dart';
import '../../widgets/custom_toast.dart';
import 'write_review_screen.dart';

class PoiDetailScreen extends StatelessWidget {
  final Poi poi;
  final double? userLatitude;
  final double? userLongitude;

  const PoiDetailScreen({
    super.key,
    required this.poi,
    this.userLatitude,
    this.userLongitude,
  });

  String _formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).toInt()} ${AppStrings.meters}';
    }
    return '${distanceKm.toStringAsFixed(1)} ${AppStrings.km}';
  }

  Future<void> _launchNavigation(BuildContext context) async {
    // Use geo: URI scheme which opens system chooser for all navigation apps
    final url = Uri.parse('geo:${poi.latitude},${poi.longitude}?q=${poi.latitude},${poi.longitude}(${Uri.encodeComponent(poi.nameFarsi)})');

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to Google Maps web if no app can handle geo: URI
        final fallbackUrl = Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=${poi.latitude},${poi.longitude}',
        );
        await launchUrl(fallbackUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (context.mounted) {
        CustomToast.show(
          context,
          message: 'خطا در باز کردن برنامه مسیریابی',
          type: ToastType.error,
        );
      }
    }
  }

  Future<void> _makePhoneCall(String phone) async {
    if (phone == '-') return;

    final url = Uri.parse('tel:$phone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final distance = userLatitude != null && userLongitude != null
        ? poi.distanceFromLocation(userLatitude!, userLongitude!)
        : null;

    final analysis = PoiAnalysisService.analyzePlace(poi);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
        slivers: [
          // Modern App Bar with Image
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.primary,
            actions: [
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () async {
                  try {
                    await ShareService.sharePoi(poi);
                  } catch (e) {
                    if (context.mounted) {
                      CustomToast.show(
                        context,
                        message: 'خطا در اشتراک‌گذاری: $e',
                        type: ToastType.error,
                      );
                    }
                  }
                },
                tooltip: 'اشتراک‌گذاری',
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: _getCategoryImage(poi.category),
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Shimmer.fromColors(
                      baseColor: poi.category.color.withOpacity(0.3),
                      highlightColor: poi.category.color.withOpacity(0.1),
                      child: Container(
                        color: poi.category.color.withOpacity(0.3),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            poi.category.color.withOpacity(0.4),
                            poi.category.color.withOpacity(0.8),
                          ],
                        ),
                      ),
                      child: Icon(
                        poi.category.icon,
                        size: 80,
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title and Badges
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingLg),
                  color: AppColors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        poi.nameFarsi,
                        style: AppTheme.headlineMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingMd),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildBadge(
                            icon: poi.category.icon,
                            label: poi.category.name,
                            color: poi.category.color,
                          ),
                          _buildBadge(
                            icon: Icons.star,
                            label: poi.rating.toStringAsFixed(1),
                            color: AppColors.warning,
                          ),
                          _buildBadge(
                            icon: Icons.auto_awesome,
                            label: '${(poi.aiScore * 100).toInt()}%',
                            color: AppColors.primary,
                          ),
                          if (distance != null)
                            _buildBadge(
                              icon: Icons.near_me,
                              label: _formatDistance(distance),
                              color: AppColors.secondary,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppTheme.spacingXs),

                // AI Analysis Section
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
                  padding: const EdgeInsets.all(AppTheme.spacingMd),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withOpacity(0.1),
                        AppColors.secondary.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                            ),
                            child: const Icon(
                              Icons.psychology,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingSm),
                          Text(
                            'تحلیل هوش مصنوعی',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingSm),
                      Text(
                        analysis.insights,
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingMd),
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spacingSm),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                          border: Border.all(
                            color: AppColors.success.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lightbulb_outline,
                              color: AppColors.success,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                analysis.recommendation,
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppTheme.spacingLg),

                // Pros and Cons
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pros
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppTheme.spacingMd),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.add_circle_outline,
                                    color: AppColors.success,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'مزایا',
                                    style: AppTheme.titleSmall.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTheme.spacingSm),
                              ...analysis.pros.map((pro) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          '• ',
                                          style: TextStyle(
                                            color: AppColors.success,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            pro,
                                            style: AppTheme.bodySmall.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      // Cons
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppTheme.spacingMd),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.remove_circle_outline,
                                    color: AppColors.warning,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'معایب',
                                    style: AppTheme.titleSmall.copyWith(
                                      color: AppColors.warning,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTheme.spacingSm),
                              ...analysis.cons.map((con) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          '• ',
                                          style: TextStyle(
                                            color: AppColors.warning,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            con,
                                            style: AppTheme.bodySmall.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppTheme.spacingLg),

                // Quick Info Cards
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.access_time,
                          title: 'بهترین زمان',
                          value: analysis.bestTimeToVisit,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.people_outline,
                          title: 'شلوغی',
                          value: analysis.crowdLevel,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppTheme.spacingLg),

                // زمان تخمینی
                if (distance != null && userLatitude != null && userLongitude != null)
                  _buildDetailSection(
                    title: 'زمان تخمینی رسیدن',
                    icon: Icons.directions_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.directions_car, size: 18, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              'با ماشین: ',
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              DistanceService.formatTime(
                                DistanceService.calculateEstimatedTime(distance, mode: 'driving'),
                              ),
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.directions_walk, size: 18, color: AppColors.textSecondary),
                            const SizedBox(width: 8),
                            Text(
                              'پیاده: ',
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              DistanceService.formatTime(
                                DistanceService.calculateEstimatedTime(distance, mode: 'walking'),
                              ),
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                // Description
                _buildDetailSection(
                  title: 'توضیحات',
                  icon: Icons.description_outlined,
                  child: Text(
                    poi.descriptionFarsi,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ),

                // Address
                _buildDetailSection(
                  title: 'آدرس',
                  icon: Icons.location_on_outlined,
                  child: Text(
                    poi.addressFarsi,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ),

                // Hours
                _buildDetailSection(
                  title: 'ساعات کاری',
                  icon: Icons.schedule_outlined,
                  child: Text(
                    poi.hours,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),

                // Contact
                _buildDetailSection(
                  title: 'تماس',
                  icon: Icons.phone_outlined,
                  child: InkWell(
                    onTap: () => _makePhoneCall(poi.phone),
                    child: Text(
                      poi.phone,
                      style: AppTheme.bodyMedium.copyWith(
                        color: poi.phone == '-'
                            ? AppColors.textSecondary
                            : AppColors.primary,
                        decoration: poi.phone == '-'
                            ? TextDecoration.none
                            : TextDecoration.underline,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
          // ویجت چت شناور - گوشه پایین سمت چپ
          AiChatFab(
            userLatitude: userLatitude,
            userLongitude: userLongitude,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          decoration: BoxDecoration(
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Write Review Button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => WriteReviewScreen(poi: poi),
                      ),
                    );
                    if (result != null && context.mounted) {
                      // TODO: Save review to database
                      CustomToast.show(
                        context,
                        message: 'نظر شما ثبت شد',
                        type: ToastType.success,
                      );
                    }
                  },
                  icon: const Icon(Icons.rate_review, size: 20),
                  label: Text(
                    'ثبت نظر',
                    style: AppTheme.titleSmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.primary, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              // Navigation Button
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => _launchNavigation(context),
                  icon: const Icon(Icons.navigation, size: 20),
                  label: Text(
                    'مسیریابی',
                    style: AppTheme.titleSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTheme.labelMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: AppTheme.spacingXs),
          Text(
            title,
            style: AppTheme.labelSmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.bodySmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.textPrimary),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTheme.titleSmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingSm),
          child,
        ],
      ),
    );
  }

  String _getCategoryImage(PoiCategory category) {
    switch (category) {
      case PoiCategory.cinema:
        return AppAssets.categoryImages['cinema']!;
      case PoiCategory.cafe:
        return AppAssets.categoryImages['cafe']!;
      case PoiCategory.restaurant:
        return AppAssets.categoryImages['restaurant']!;
      case PoiCategory.park:
        return AppAssets.categoryImages['park']!;
      case PoiCategory.viewpoint:
        return AppAssets.categoryImages['viewpoint']!;
      case PoiCategory.other:
        return AppAssets.categoryImages['other']!;
    }
  }
}
