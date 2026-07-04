import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../../../core/app_components/widgets/custom_field.dart';
import '../../../../../../core/theme/appcolors.dart';
import '../provider/community_provider.dart';
import '../widgets/community_card.dart';
import '../widgets/trending_post_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
  }

  Future<void> _loadData() async {
    await Future.wait([
      context.read<CommunityProvider>().loadCommunities(),
      context.read<CommunityProvider>().loadTrendingPosts(),
    ]);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // 1. Header & Search
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    SizedBox(height: 20.h),
                    _buildHeader(),
                    SizedBox(height: 16.h),
                    CustomTextField(
                      controller: _searchController,
                      hintText: "Search for advice...",
                      prefixIcon: const Icon(Icons.search, color: Colors.black38, size: 22),
                    ),
                    SizedBox(height: 24.h),
                    Text("All Communities", style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
                    SizedBox(height: 12.h),
                  ]),
                ),
              ),

              // 2. Community Grid
              _buildCommunitiesGrid(),

              // 3. Trending Posts Section (Appears after communities)
              SliverPadding(
                padding: EdgeInsets.only(top: 24.h, bottom: 24.h),
                sliver: SliverToBoxAdapter(
                  child: _buildTrendingSection(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() => RichText(
    text: TextSpan(
      text: 'Discover ',
      style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.bold, color: AppColors.textDark),
      children: [
        TextSpan(text: 'Communities', style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
      ],
    ),
  );

  Widget _buildCommunitiesGrid() {
    return Consumer<CommunityProvider>(
      builder: (context, provider, _) {
        final filteredList = provider.communities
            .where((c) => c.name.toLowerCase().contains(_searchQuery))
            .toList();

        if (provider.isLoading && provider.communities.isEmpty) {
          return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
        }

        return SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16.w,
              mainAxisSpacing: 16.h,
              childAspectRatio: 0.8,
            ),
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                final community = filteredList[index];
                return CommunityCard(
                  title: community.name,
                  imagePath: community.imageUrl ?? '',
                  onTap: () => context.push('/community-details', extra: community),
                );
              },
              childCount: filteredList.length,
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrendingSection() {
    return Consumer<CommunityProvider>(
      builder: (context, provider, _) {
        if (provider.trendingPosts.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text("Trending Posts", style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 12.h),
            SizedBox(
              height: 160.h,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                scrollDirection: Axis.horizontal,
                itemCount: provider.trendingPosts.length,
                separatorBuilder: (_, __) => SizedBox(width: 12.w),
                itemBuilder: (context, index) {
                  return TrendingPostCard(post: provider.trendingPosts[index]);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}