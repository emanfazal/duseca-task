import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../../core/app_components/widgets/custom_field.dart';
import '../../../../../core/app_components/widgets/primary_button.dart';
import '../../../../../core/theme/appcolors.dart';
import '../widgets/gender_dropdown.dart';
import '../widgets/section_tile.dart';
import '../provider/profile_setup_provider.dart';

// --- MAIN SETUP PROFILE SCREEN ---
class SetupProfileScreen extends StatefulWidget {
  const SetupProfileScreen({super.key});

  @override
  State<SetupProfileScreen> createState() => _SetupProfileScreenState();
}

class _SetupProfileScreenState extends State<SetupProfileScreen> {
  final PageController _pageController = PageController();
  int _currentPageIndex = 0;
  final int _totalSetupPages = 6;

  // Local state parameters mapped directly to your Supabase structural attributes
  // Set to string keys matching the internal sanitization map strings
  String _selectedGender = '';
  bool _isOthersExpanded = false;
  DateTime? _selectedBirthday;
  String _selectedEthnicity = '';
  String _selectedRelationshipStatus = '';
  String _selectedEducation = '';

  // MBTI Personality Metrics Matrix State splits
  String _personalityEi = 'I'; // Default to Introvert
  String _personalitySn = 'S'; // Default to Sensing
  String _personalityFt = 'T'; // Default to Thinking
  String _personalityPj = 'J'; // Default to Judging

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Handles step progression and ultimate provider layout submission tracking
  void _handleNavigationAndSubmit() async {
    if (_currentPageIndex < _totalSetupPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      final currentUser = Supabase.instance.client.auth.currentSession?.user;

      if (_selectedGender.isEmpty || _selectedBirthday == null || _selectedRelationshipStatus.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill out all mandatory fields before continuing.')),
        );
        return;
      }

      final formattedBirthday = DateFormat('yyyy-MM-dd').format(_selectedBirthday!);
      final defaultUsername = currentUser?.userMetadata?['username'] ?? 'user_${currentUser?.id.substring(0, 8)}';
      final defaultEmail = currentUser?.email ?? '';

      await context.read<ProfileSetupProvider>().updateProfileSetup(
        context: context,
        username: defaultUsername,
        email: defaultEmail,
        gender: _selectedGender,
        relationshipStatus: _selectedRelationshipStatus,
        birthday: formattedBirthday,
        ethnicity: _selectedEthnicity.isEmpty ? null : _selectedEthnicity,
        personalityEi: _personalityEi,
        personalitySn: _personalitySn,
        personalityFt: _personalityFt,
        personalityPj: _personalityPj,
        highestEducation: _selectedEducation.isEmpty ? null : _selectedEducation,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to current processing state changes upstream from the data controller
    final providerState = context.watch<ProfileSetupProvider>();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Setup Your Profile",
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark, size: 20),
          onPressed: () {
            if (_currentPageIndex == 0) {
              context.pop();
            } else {
              _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
          },
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (_currentPageIndex + 1) / _totalSetupPages,
            color: AppColors.primaryBlue,
            backgroundColor: Colors.black12,
            minHeight: 3.h,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (providerState.error != null)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12.w),
                color: Colors.red.shade50,
                child: Text(
                  providerState.error!,
                  style: TextStyle(color: Colors.red.shade700, fontSize: 13.sp),
                  textAlign: TextAlign.center,
                ),
              ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: providerState.isLoading ? const NeverScrollableScrollPhysics() : const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentPageIndex = index;
                  });
                },
                children: [
                  _buildGenderPage(),
                  _buildBirthdayPage(),
                  _buildEthnicityPage(),
                  _buildPersonalityPage(),
                  _buildRelationshipPage(),
                  _buildEducationPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageLayout({
    required String title,
    String? subtitle,
    required Widget content,
    bool showSkip = false,
  }) {
    final isLoading = context.watch<ProfileSetupProvider>().isLoading;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 24.h),
          Text(
            title,
            style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold, color: AppColors.textDark, letterSpacing: -0.5),
          ),
          if (subtitle != null) ...[
            SizedBox(height: 10.h),
            Text(subtitle, style: TextStyle(fontSize: 15.sp, color: AppColors.textLight, height: 1.4)),
          ],
          SizedBox(height: 24.h),
          Expanded(child: content),
          if (title.contains('birthday?'))
            Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: Text(
                "Your age will be used as a filter for matching.\nYour profile will show your age, not your date of\nbirth. This cannot be changed later.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.sp, color: AppColors.textLight, height: 1.4),
              ).center(),
            ),
          CustomButton(
            text: isLoading ? "Saving Settings..." : (_currentPageIndex == _totalSetupPages - 1 ? "Complete Setup" : "Continue"),
            onPressed: () {
              if (!isLoading) {
                _handleNavigationAndSubmit();
              }
            },
          ),
          if (showSkip && !isLoading)
            TextButton(
              onPressed: _handleNavigationAndSubmit,
              child: Text("Skip", style: TextStyle(color: AppColors.textLight, fontSize: 16.sp)).center(),
            ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  // PAGE 1: Gender Setup
  Widget _buildGenderPage() {
    return _pageLayout(
      title: "What gender do you identify as?",
      content: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          if (!_isOthersExpanded) ...[
            SelectionTile(
              text: "Male",
              isSelected: _selectedGender == "male" || _selectedGender == "Male",
              onTap: () => setState(() {
                _selectedGender = "male"; // Stored clean to match database lowercase constraints
              }),
            ),
            SelectionTile(
              text: "Female",
              isSelected: _selectedGender == "female" || _selectedGender == "Female",
              onTap: () => setState(() {
                _selectedGender = "female"; // Stored clean to match database lowercase constraints
              }),
            ),
          ],
          GenderDropdown(
            isExpanded: _isOthersExpanded,
            selectedValue: _selectedGender,
            onToggleExpand: () {
              setState(() {
                _isOthersExpanded = !_isOthersExpanded;
              });
            },
            onValueSelected: (value) {
              setState(() {
                _selectedGender = value; // Receives selected item from dropdown configuration mapping
                _isOthersExpanded = false;
              });
            },
          ),
        ],
      ),
    );
  }

  // PAGE 2: Birthday Selection
  Widget _buildBirthdayPage() {
    return _pageLayout(
      title: "When's your birthday?",
      content: CustomTextField(
        controller: TextEditingController(
          text: _selectedBirthday == null ? '' : DateFormat('MMMM dd, yyyy').format(_selectedBirthday!),
        ),
        hintText: "December 23, 2005",
        prefixIcon: const Icon(Icons.date_range_outlined, color: Colors.black26),
        readOnly: true,
        onTap: () async {
          final DateTime? pickedDate = await showDatePicker(
            context: context,
            initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
            firstDate: DateTime(1920),
            lastDate: DateTime.now(),
          );
          if (pickedDate != null && pickedDate != _selectedBirthday) {
            setState(() {
              _selectedBirthday = pickedDate;
            });
          }
        },
      ),
    );
  }

  // PAGE 3: Ethnicity Configuration
  Widget _buildEthnicityPage() {
    return _pageLayout(
      title: "What's your ethnicity?",
      content: ListView(
        physics: const BouncingScrollPhysics(),
        children: ["Asian", "Arab", "Black/African-descent", "Hispanic/Latino", "Others"].map((item) {
          return SelectionTile(
            text: item,
            isSelected: _selectedEthnicity == item,
            onTap: () => setState(() => _selectedEthnicity = item),
          );
        }).toList(),
      ),
    );
  }

  // PAGE 4: Personality (Interactive Multi-Axis Split Matrix Selection)
  Widget _buildPersonalityPage() {
    return _pageLayout(
      title: "What’s your personality type?",
      subtitle: "The personality type used follows the 16 Personalities. It will be used as a filter for more accurate matching.",
      content: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          // Axis 1: Introvert vs Extrovert
          Row(
            children: [
              Expanded(
                child: SelectionTile(
                  text: "Introvert (I)",
                  isSelected: _personalityEi == "I",
                  onTap: () => setState(() => _personalityEi = "I"),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: SelectionTile(
                  text: "Extrovert (E)",
                  isSelected: _personalityEi == "E",
                  onTap: () => setState(() => _personalityEi = "E"),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Axis 2: Intuitive vs Sensing
          Row(
            children: [
              Expanded(
                child: SelectionTile(
                  text: "Intuitive (N)",
                  isSelected: _personalitySn == "N",
                  onTap: () => setState(() => _personalitySn = "N"),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: SelectionTile(
                  text: "Sensing (S)",
                  isSelected: _personalitySn == "S",
                  onTap: () => setState(() => _personalitySn = "S"),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Axis 3: Thinking vs Feeling (Maps to personality_ft)
          Row(
            children: [
              Expanded(
                child: SelectionTile(
                  text: "Thinking (T)",
                  isSelected: _personalityFt == "T",
                  onTap: () => setState(() => _personalityFt = "T"),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: SelectionTile(
                  text: "Feeling (F)",
                  isSelected: _personalityFt == "F",
                  onTap: () => setState(() => _personalityFt = "F"),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Axis 4: Judging vs Perceiving (Maps to personality_pj)
          Row(
            children: [
              Expanded(
                child: SelectionTile(
                  text: "Judging (J)",
                  isSelected: _personalityPj == "J",
                  onTap: () => setState(() => _personalityPj = "J"),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: SelectionTile(
                  text: "Perceiving (P)",
                  isSelected: _personalityPj == "P",
                  onTap: () => setState(() => _personalityPj = "P"),
                ),
              ),
            ],
          ),
        ],
      ),
      showSkip: true,
    );
  }

  // PAGE 5: Relationship Metrics Data
  Widget _buildRelationshipPage() {
    return _pageLayout(
      title: "What’s your relationship status?",
      subtitle: "Your relationship status will be used as a filter for more accurate matching.",
      content: ListView(
        physics: const BouncingScrollPhysics(),
        children: ["Single", "Dating/Romantic Relationship", "Married", "Divorced", "Others"].map((item) {
          return SelectionTile(
            text: item,
            isSelected: _selectedRelationshipStatus == item,
            onTap: () => setState(() => _selectedRelationshipStatus = item),
          );
        }).toList(),
      ),
      showSkip: true,
    );
  }

  // PAGE 6: Education Level Checklist
  Widget _buildEducationPage() {
    return _pageLayout(
      title: "What’s your highest education level?",
      subtitle: "Your education level will be used as a filter for more accurate matching.",
      content: ListView(
        physics: const BouncingScrollPhysics(),
        children: ["Middle School", "High School", "Bachelor’s", "Master’s/MBA/JD", "PhD", "Others"].map((item) {
          return SelectionTile(
            text: item,
            isSelected: _selectedEducation == item,
            onTap: () => setState(() => _selectedEducation = item),
          );
        }).toList(),
      ),
      showSkip: true,
    );
  }
}

extension CenterWidgetExtension on Widget {
  Widget center() => Center(child: this);
}