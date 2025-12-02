import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_theme.dart';
import '../../models/poi.dart';
import '../../models/poi_category.dart';
import '../../models/poi_review.dart';
import '../../widgets/custom_toast.dart';

class WriteReviewScreen extends StatefulWidget {
  final Poi poi;

  const WriteReviewScreen({
    super.key,
    required this.poi,
  });

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _commentController = TextEditingController();
  double _rating = 0;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _submitReview() {
    if (_rating == 0) {
      CustomToast.show(
        context,
        message: 'لطفاً امتیاز خود را انتخاب کنید',
        type: ToastType.error,
      );
      return;
    }

    if (_commentController.text.trim().isEmpty) {
      CustomToast.show(
        context,
        message: 'لطفاً نظر خود را بنویسید',
        type: ToastType.error,
      );
      return;
    }

    // Create review object
    final review = PoiReview(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      poiId: widget.poi.id,
      userId: 'current_user_id', // TODO: Get from AuthBloc
      userName: 'کاربر نزدیکا', // TODO: Get from AuthBloc
      rating: _rating,
      comment: _commentController.text.trim(),
      createdAt: DateTime.now(),
    );

    // Return the review
    Navigator.of(context).pop(review);

    CustomToast.show(
      context,
      message: 'نظر شما با موفقیت ثبت شد',
      type: ToastType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('ثبت نظر'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // POI Info Card
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: widget.poi.category.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: Icon(
                      widget.poi.category.icon,
                      color: widget.poi.category.color,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.poi.nameFarsi,
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.poi.category.name,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppTheme.spacingXl),

            // Rating Section
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingLg),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary.withOpacity(0.05),
                    AppColors.secondary.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(
                  color: _rating > 0 ? AppColors.primary.withOpacity(0.2) : AppColors.surfaceVariant,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'امتیاز شما چقدر است؟',
                    style: AppTheme.titleLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(5, (index) {
                      final ratingValue = (index + 1).toDouble();
                      final isSelected = ratingValue == _rating;
                      final emoji = _getEmojiForRating(ratingValue);
                      final label = _getLabelForRating(ratingValue);

                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _rating = ratingValue;
                            });
                            _animationController.forward().then((_) {
                              _animationController.reverse();
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary.withOpacity(0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ScaleTransition(
                                  scale: isSelected ? _scaleAnimation : const AlwaysStoppedAnimation(1.0),
                                  child: Text(
                                    emoji,
                                    style: TextStyle(
                                      fontSize: isSelected ? 36 : 32,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  label,
                                  style: AppTheme.labelSmall.copyWith(
                                    fontSize: 10,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  if (_rating > 0) ...[
                    const SizedBox(height: AppTheme.spacingMd),
                    AnimatedOpacity(
                      opacity: _rating > 0 ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacingMd,
                          vertical: AppTheme.spacingSm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        ),
                        child: Text(
                          _getRatingText(_rating),
                          style: AppTheme.titleMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: AppTheme.spacingXl),

            // Comment Section
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.edit_note_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      Text(
                        'نظر شما',
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                  TextField(
                    controller: _commentController,
                    maxLines: 6,
                    maxLength: 500,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: AppTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'تجربه خود را با ما به اشتراک بگذارید...',
                      hintStyle: TextStyle(
                        color: AppColors.textTertiary,
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        borderSide: const BorderSide(color: AppColors.primary, width: 2),
                      ),
                      contentPadding: const EdgeInsets.all(AppTheme.spacingMd),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppTheme.spacingXl),

            // Submit Button
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _submitReview,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 24),
                    const SizedBox(width: AppTheme.spacingSm),
                    Text(
                      'ثبت نظر',
                      style: AppTheme.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getEmojiForRating(double rating) {
    if (rating == 5) return '😍';
    if (rating == 4) return '😊';
    if (rating == 3) return '😐';
    if (rating == 2) return '😕';
    return '😞';
  }

  String _getLabelForRating(double rating) {
    if (rating == 5) return 'عالی';
    if (rating == 4) return 'خوب';
    if (rating == 3) return 'متوسط';
    if (rating == 2) return 'ضعیف';
    return 'بد';
  }

  String _getRatingText(double rating) {
    if (rating >= 4.5) return 'تجربه عالی! 🌟';
    if (rating >= 3.5) return 'تجربه خوب 👍';
    if (rating >= 2.5) return 'تجربه معمولی 😐';
    if (rating >= 1.5) return 'تجربه ضعیف 👎';
    return 'تجربه بد 😞';
  }
}
