import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/appcolors.dart';
import '../widgets/profile_share_widgets.dart';

class FAQsScreen extends StatefulWidget {
  const FAQsScreen({super.key});

  @override
  State<FAQsScreen> createState() => _FAQsScreenState();
}

class _FAQsScreenState extends State<FAQsScreen> {
  int? _expandedIndex = 0; // Default open first row matching design reference mockup

  final List<Map<String, String>> _faqItems = const [
    {"q": "What is Dating?", "a": "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua."},
    {"q": "Lorem Ipsum Dolor", "a": "Lorem ipsum dolor sit amet, consectetur adipiscing elit."},
    {"q": "Lorem Ipsum Dolor", "a": "Lorem ipsum dolor sit amet, consectetur adipiscing elit."},
    {"q": "Lorem Ipsum Dolor", "a": "Lorem ipsum dolor sit amet, consectetur adipiscing elit."},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CommonProfileAppBar(title: "FAQs"),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: TextFormField(
                decoration: InputDecoration(
                  hintText: "Search ...",
                  prefixIcon: const Icon(Icons.search, color: Colors.black26),
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  fillColor: const Color(0xFFFAFAFA),
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                itemCount: _faqItems.length,
                separatorBuilder: (_, __) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final isOpen = _expandedIndex == index;
                  return Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black12),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: ExpansionTile(
                      initiallyExpanded: isOpen,
                      key: Key(index.toString()),
                      title: Text(
                        _faqItems[index]["q"]!,
                        style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      trailing: Icon(isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.black38),
                      onExpansionChanged: (expanded) {
                        setState(() => _expandedIndex = expanded ? index : null);
                      },
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                          child: Text(
                            _faqItems[index]["a"]!,
                            style: TextStyle(fontSize: 14.sp, color: Colors.black54, height: 1.4),
                          ),
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}