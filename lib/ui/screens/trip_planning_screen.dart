import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_theme.dart';
import '../../models/trip_plan.dart';
import '../../services/trip_planning_service.dart';
import '../../widgets/custom_toast.dart';
import 'trip_detail_screen.dart';

/// صفحه برنامه‌ریزی سفر - دیزاین مینیمال
class TripPlanningScreen extends StatefulWidget {
  const TripPlanningScreen({super.key});

  @override
  State<TripPlanningScreen> createState() => _TripPlanningScreenState();
}

class _TripPlanningScreenState extends State<TripPlanningScreen> {
  final TripPlanningService _tripService = TripPlanningService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  int _currentStep = 0;
  bool _isLoading = false;
  final Map<String, dynamic> _tripData = {};
  final List<ChatStep> _chatHistory = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startConversation();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startConversation() {
    _addBotMessage(
      'سلام 👋\n\nمن دستیار برنامه‌ریزی سفر شما هستم.\nبا هم برنامه سفرتون رو می‌چینیم.',
      QuestionType.greeting,
    );

    Future.delayed(const Duration(milliseconds: 1000), () {
      _addBotMessage(
        'کجا میخوای بری؟',
        QuestionType.destination,
        suggestions: ['شیراز', 'اصفهان', 'مازندران', 'کیش'],
      );
    });
  }

  void _addBotMessage(String message, QuestionType type, {List<String>? suggestions}) {
    if (!mounted) return;
    setState(() {
      _chatHistory.add(ChatStep(
        message: message,
        isUser: false,
        questionType: type,
        timestamp: DateTime.now(),
        suggestions: suggestions,
      ));
    });
    _scrollToBottom();
  }

  void _addUserMessage(String message) {
    if (!mounted) return;
    setState(() {
      _chatHistory.add(ChatStep(
        message: message,
        isUser: true,
        timestamp: DateTime.now(),
      ));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleUserInput(String input) {
    if (input.trim().isEmpty) return;
    _addUserMessage(input);
    _messageController.clear();
    setState(() => _isLoading = true);
    Future.delayed(const Duration(milliseconds: 600), () {
      _processInput(input);
    });
  }

  void _handleSuggestionTap(String suggestion) {
    _handleUserInput(suggestion);
  }

  void _processInput(String input) {
    setState(() => _isLoading = false);

    switch (_currentStep) {
      case 0:
        _tripData['destination'] = input;
        _addBotMessage(
          'عالیه! چند روز میخوای بری؟',
          QuestionType.duration,
          suggestions: ['3 روز', '5 روز', '7 روز'],
        );
        setState(() => _currentStep++);
        break;

      case 1:
        final days = _extractNumber(input);
        if (days == null || days < 1) {
          _addBotMessage('لطفاً تعداد روزها رو به عدد بگو.', QuestionType.duration);
          return;
        }
        _tripData['numberOfDays'] = days;
        _addBotMessage(
          'چه جایی رو ترجیح میدی؟',
          QuestionType.preference,
          suggestions: ['کوهستان', 'ساحل', 'شهری', 'تاریخی'],
        );
        setState(() => _currentStep++);
        break;

      case 2:
        _tripData['preferences'] = input;
        _addBotMessage(
          'چه آب و هوایی دوست داری؟',
          QuestionType.weather,
          suggestions: ['گرم', 'سرد', 'معتدل'],
        );
        setState(() => _currentStep++);
        break;

      case 3:
        _tripData['weatherPreference'] = input;
        _addBotMessage(
          'در مورد غذا چی؟',
          QuestionType.food,
          suggestions: ['سنتی', 'فست‌فود', 'غذاهای محلی'],
        );
        setState(() => _currentStep++);
        break;

      case 4:
        _tripData['foodPreferences'] = _extractFoodPreferences(input);
        _addBotMessage(
          'بودجت چقدره؟',
          QuestionType.budget,
          suggestions: ['اقتصادی', 'متوسط', 'لوکس'],
        );
        setState(() => _currentStep++);
        break;

      case 5:
        _tripData['budget'] = _extractBudget(input);
        _addBotMessage(
          'علاقه‌مندی‌هات چیه؟',
          QuestionType.interests,
          suggestions: ['طبیعت', 'تاریخ', 'غذا', 'خرید'],
        );
        setState(() => _currentStep++);
        break;

      case 6:
        _tripData['interests'] = _extractInterests(input);
        _generateTripPlan();
        setState(() => _currentStep++);
        break;

      default:
        _addBotMessage('برنامه سفر آماده شد!', QuestionType.complete);
    }
  }

  Future<void> _generateTripPlan() async {
    setState(() => _isLoading = true);
    _addBotMessage('دارم برنامه رو میچینم...', QuestionType.generating);

    try {
      final request = TripRequest(
        destination: _tripData['destination'],
        numberOfDays: _tripData['numberOfDays'],
        preferences: _tripData['preferences'],
        weatherPreference: _tripData['weatherPreference'],
        foodPreferences: _tripData['foodPreferences'],
        budget: _tripData['budget'],
        interests: _tripData['interests'],
      );

      final tripPlan = await _tripService.generateTripPlan(request);
      setState(() => _isLoading = false);

      _addBotMessage(
        'برنامه سفر آماده شد!\n\n📍 ${tripPlan.destination}\n📅 ${tripPlan.numberOfDays} روز',
        QuestionType.complete,
      );

      setState(() {
        _chatHistory.add(ChatStep(
          message: '',
          isUser: false,
          questionType: QuestionType.complete,
          timestamp: DateTime.now(),
          tripPlan: tripPlan,
        ));
      });
      _scrollToBottom();
    } catch (e) {
      setState(() => _isLoading = false);
      CustomToast.show(context, message: 'خطا در ساخت برنامه سفر', type: ToastType.error);
    }
  }

  int? _extractNumber(String text) {
    final numbers = RegExp(r'\d+').allMatches(text);
    if (numbers.isEmpty) return null;
    return int.tryParse(numbers.first.group(0)!);
  }

  List<String> _extractFoodPreferences(String text) {
    final prefs = <String>[];
    final lower = text.toLowerCase();
    if (lower.contains('سنتی')) prefs.add('سنتی');
    if (lower.contains('فست') || lower.contains('فود')) prefs.add('فست‌فود');
    if (lower.contains('محلی')) prefs.add('غذاهای محلی');
    return prefs.isEmpty ? ['غذاهای محلی'] : prefs;
  }

  String _extractBudget(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('اقتصادی') || lower.contains('کم')) return 'اقتصادی';
    if (lower.contains('لوکس') || lower.contains('گران')) return 'لوکس';
    return 'متوسط';
  }

  List<String> _extractInterests(String text) {
    final interests = <String>[];
    final lower = text.toLowerCase();
    if (lower.contains('طبیعت')) interests.add('طبیعت');
    if (lower.contains('تاریخ')) interests.add('تاریخ');
    if (lower.contains('غذا')) interests.add('غذا');
    if (lower.contains('خرید')) interests.add('خرید');
    if (lower.contains('ورزش')) interests.add('ورزش');
    return interests.isEmpty ? ['طبیعت'] : interests;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('برنامه‌ریزی سفر'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
      ),
      body: Column(
        children: [
          // Progress
          if (_currentStep > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _currentStep / 7,
                            backgroundColor: AppColors.surface,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                            minHeight: 4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '$_currentStep/7',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          const Divider(height: 1),

          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              itemCount: _chatHistory.length,
              itemBuilder: (context, index) {
                final chat = _chatHistory[index];
                return _buildMessage(chat);
              },
            ),
          ),

          // Typing
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (i) {
                        return Container(
                          margin: EdgeInsets.only(left: i < 2 ? 4 : 0),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColors.textSecondary.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),

          // Input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: AppColors.border.withOpacity(0.3)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      hintText: 'پیام شما...',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    onSubmitted: _handleUserInput,
                    textInputAction: TextInputAction.send,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () => _handleUserInput(_messageController.text),
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(ChatStep chat) {
    if (chat.tripPlan != null) {
      return _buildTripCard(chat.tripPlan!);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: chat.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: chat.isUser ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              chat.message,
              style: TextStyle(
                color: chat.isUser ? Colors.white : AppColors.textPrimary,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
          if (chat.suggestions != null && chat.suggestions!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: chat.suggestions!.map((s) {
                return InkWell(
                  onTap: () => _handleSuggestionTap(s),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      s,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTripCard(TripPlan plan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.luggage_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.destination,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${plan.numberOfDays} روزه',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => TripDetailScreen(tripPlan: plan),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('مشاهده جزئیات', style: TextStyle(fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatStep {
  final String message;
  final bool isUser;
  final QuestionType? questionType;
  final DateTime timestamp;
  final TripPlan? tripPlan;
  final List<String>? suggestions;

  ChatStep({
    required this.message,
    required this.isUser,
    this.questionType,
    required this.timestamp,
    this.tripPlan,
    this.suggestions,
  });
}

enum QuestionType {
  greeting,
  destination,
  duration,
  preference,
  weather,
  food,
  budget,
  interests,
  generating,
  complete,
  error,
}
