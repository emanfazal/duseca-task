import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/app_components/widgets/primary_button.dart';
import '../../../../../core/theme/appcolors.dart';
import '../widgets/cancel_dialogue.dart';
import '../widgets/selectable_tile.dart';

class AskAdvisorFlowScreen extends StatefulWidget {
  const AskAdvisorFlowScreen({super.key});

  @override
  State<AskAdvisorFlowScreen> createState() => _AskAdvisorFlowScreenState();
}

class _AskAdvisorFlowScreenState extends State<AskAdvisorFlowScreen> {
  final PageController _pageController = PageController();
  final _messageController = TextEditingController();
  int _currentStepIndex = 0;
  String _selectedTopic = '';

  final List<String> _topics = const [
    "Single", "Friendship", "Dating", "Romantic Relationship", "Marriage", "Parenthood", "Others"
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _startMatchingProcess() {
    _nextStep(); // Move to initial matching state

    // Simulate progression to the long criteria wait page (Step 2)
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _currentStepIndex == 1) {
        _nextStep();

        // Simulate finding an advisor after the long wait state (Step 3)
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted && _currentStepIndex == 2) {
            _nextStep();
          }
        });
      }
    });
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CancelDialog(
        onStay: () => Navigator.pop(context),
        onLeave: () {
          Navigator.pop(context); // Close dialog
          context.pop(); // Exit matching flow back to main-screen
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Hide default white AppBars during loading, overlay, and incoming cards states
    final bool showHeader = _currentStepIndex == 0;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: showHeader
          ? AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "Topic of Advice",
          style: TextStyle(color: AppColors.textDark, fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
      )
          : null,
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) => setState(() => _currentStepIndex = index),
          children: [
            _buildTopicPage(),
            _buildStandardMatchingPage(),
            _buildLongerMatchingPage(),
            _buildSuccessMatchPage(),
            _buildIncomingRequestPage(),
          ],
        ),
      ),
    );
  }

  // --- STEP 0: TOPIC SELECTION ---
  Widget _buildTopicPage() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("What do you want to talk about?", style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          SizedBox(height: 24.h),
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: _topics.length,
              itemBuilder: (context, index) {
                final item = _topics[index];
                return SelectableTile(
                  text: item,
                  isSelected: _selectedTopic == item,
                  onTap: () => setState(() => _selectedTopic = item),
                );
              },
            ),
          ),
          CustomButton(
            text: "Done",
            onPressed: () {
              if (_selectedTopic.isNotEmpty) {
                _startMatchingProcess();
              }
            },
          ),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }

  // --- STEP 1: STANDARD MATCHING LOADER ---
  Widget _buildStandardMatchingPage() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        _buildAnimatedLinkLogo(),
        SizedBox(height: 40.h),
        Text("Matching you to your perfect advisor...", textAlign: TextAlign.center, style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppColors.textDark)),
        const Spacer(),
      ],
    );
  }

  // --- STEP 2: LONGER CRITERIA MATCHING LOADER ---
  Widget _buildLongerMatchingPage() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          _buildAnimatedLinkLogo(),
          SizedBox(height: 40.h),
          Text(
            "It may take a little longer\nas you selected more\ncriteria...",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppColors.textDark, height: 1.3),
          ),
          const Spacer(),
          CustomButton(
            text: "Cancel request",
            onPressed: _showCancelDialog,
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  // --- STEP 3: YOU FOUND YOUR ADVISOR SCREEN ---
  Widget _buildSuccessMatchPage() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(height: 60.h),
          Container(
            height: 100.r,
            width: 100.r,
            decoration: const BoxDecoration(color: AppColors.primaryBlue, shape: BoxShape.circle),
            child: const Icon(Icons.verified, color: Colors.white, size: 50),
          ),
          SizedBox(height: 24.h),
          Text("You found your advisor!", style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          SizedBox(height: 8.h),
          Text("To start the conversation, share what you need\nadvice for!", textAlign: TextAlign.center, style: TextStyle(fontSize: 14.sp, color: AppColors.textLight, height: 1.3)),
          SizedBox(height: 32.h),
          TextFormField(
            controller: _messageController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: "Send a message...",
              contentPadding: EdgeInsets.all(16.w),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Colors.black12)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Colors.black12)),
            ),
          ),
          const Spacer(),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _messageController,
            builder: (context, value, child) {
              return CustomButton(
                text: "Send",
                onPressed: () {
                  if (value.text.trim().isNotEmpty) {
                    _nextStep();
                  }
                },
              );
            },
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  // --- STEP 4: ADVISOR PORTAL VIEW ---
  Widget _buildIncomingRequestPage() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: Colors.black12),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40.r,
                  backgroundColor: Colors.black12,
                  backgroundImage: const NetworkImage("https://images.unsplash.com/photo-1544005313-94ddf0286df2"),
                ),
                SizedBox(height: 16.h),
                Text("Melissa Needs Your Help!", style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTag(Icons.calendar_today_outlined, "29 years old"),
                    SizedBox(width: 8.w),
                    _buildTag(Icons.female, "Female"),
                    SizedBox(width: 8.w),
                    _buildTag(Icons.chat_bubble_outline, "Friendship"),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 40.h),
          CustomButton(
            text: "Accept",
            onPressed: () => context.pop(),
          ),
          SizedBox(height: 12.h),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: Size(double.infinity, 50.h),
              side: const BorderSide(color: AppColors.primaryBlue),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
            ),
            onPressed: () => context.pop(),
            child: Text("Reject", style: TextStyle(color: AppColors.primaryBlue, fontSize: 16.sp, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.black38),
        SizedBox(width: 4.w),
        Text(text, style: TextStyle(fontSize: 11.sp, color: AppColors.textDark)),
      ],
    );
  }

  Widget _buildAnimatedLinkLogo() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 100.r,
            width: 100.r,
            decoration: const BoxDecoration(color: AppColors.primaryBlue, shape: BoxShape.circle),
            child: const Icon(Icons.link, color: Colors.white, size: 45),
          ),
          Positioned(top: 0, left: 10, child: CircleAvatar(radius: 4, backgroundColor: AppColors.primaryBlue.withOpacity(0.6))),
          Positioned(top: 15, right: 0, child: CircleAvatar(radius: 5, backgroundColor: AppColors.primaryBlue.withOpacity(0.4))),
          Positioned(bottom: 10, left: 0, child: CircleAvatar(radius: 4, backgroundColor: AppColors.primaryBlue.withOpacity(0.5))),
          Positioned(bottom: 0, right: 15, child: CircleAvatar(radius: 3, backgroundColor: AppColors.primaryBlue.withOpacity(0.7))),
        ],
      ),
    );
  }
}