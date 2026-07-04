// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:supabase_flutter/supabase_flutter.dart' as _i454;

import '../../features/auth/sign_in/domain/usecase/sign_in_usecase.dart'
    as _i461;
import '../../features/auth/sign_in/presentation/provider/sign_in_provider.dart'
    as _i416;
import '../../features/auth/signup/data/datasource/auth_remote_ds.dart'
    as _i251;
import '../../features/auth/signup/data/datasource/auth_remote_ds_imp.dart'
    as _i722;
import '../../features/auth/signup/data/repository/signup_repo_imp.dart'
    as _i1033;
import '../../features/auth/signup/domain/repository/signup_repo.dart' as _i225;
import '../../features/auth/signup/domain/usecase/resend_email_verificaiton_usecase.dart'
    as _i705;
import '../../features/auth/signup/domain/usecase/signup_usecase.dart' as _i44;
import '../../features/auth/signup/presentation/provider/profile_setup_provider.dart'
    as _i352;
import '../../features/auth/signup/presentation/provider/signup_provider.dart'
    as _i262;
import '../../features/home/data/datasource/community_remote_ds.dart' as _i1014;
import '../../features/home/data/datasource/post_remote_ds.dart' as _i214;
import '../../features/home/data/datasource/trending_remote_ds.dart' as _i165;
import '../../features/home/data/repository/comment_repo.dart' as _i702;
import '../../features/home/data/repository/community_repo_imp.dart' as _i764;
import '../../features/home/data/repository/post_repo_imp.dart' as _i114;
import '../../features/home/data/repository/trending_post_repo_imp.dart'
    as _i485;
import '../../features/home/domain/repository/community_repository.dart'
    as _i695;
import '../../features/home/domain/repository/post_repository.dart' as _i14;
import '../../features/home/domain/repository/trending_post_repo.dart' as _i122;
import '../../features/home/domain/usecase/community_usecase.dart' as _i341;
import '../../features/home/domain/usecase/get_comments_usecase.dart' as _i877;
import '../../features/home/domain/usecase/post_usecases.dart' as _i938;
import '../../features/home/domain/usecase/trending_post_usecase.dart'
    as _i1062;
import '../../features/home/presentation/provider/community_provider.dart'
    as _i727;
import '../../features/profile/data/datasource/profile_remote_dss.dart'
    as _i703;
import '../../features/splash/presentation/provider/splash_provider.dart'
    as _i64;
import '../deep_link/deeplink.dart' as _i611;
import 'injection.dart' as _i464;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i64.SplashProvider>(() => _i64.SplashProvider());
    gh.lazySingleton<_i611.DeepLinkService>(() => _i611.DeepLinkService());
    gh.lazySingleton<_i454.SupabaseClient>(() => registerModule.supabaseClient);
    gh.lazySingleton<_i251.AuthRemoteDataSource>(
      () => _i722.AuthRemoteDataSourceImpl(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i485.PostRemoteDataSource>(
      () => _i485.PostRemoteDataSourceImpl(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i703.ProfileRemoteDataSource>(
      () => _i703.ProfileRemoteDataSourceImpl(),
    );
    gh.lazySingleton<_i214.PostRemoteDataSource>(
      () => _i214.PostRemoteDataSourceImpl(),
    );
    gh.lazySingleton<_i1014.CommunityRemoteDataSource>(
      () => _i1014.CommunityRemoteDataSourceImpl(),
    );
    gh.factory<_i165.TrendingRemoteDataSource>(
      () => _i165.TrendingRemoteDataSourceImpl(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i702.CommentRepository>(
      () => _i214.CommentRepositoryImpl(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i14.PostRepository>(
      () => _i114.PostRepositoryImpl(gh<_i214.PostRemoteDataSource>()),
    );
    gh.lazySingleton<_i225.AuthRepository>(
      () => _i1033.AuthRepositoryImpl(gh<_i251.AuthRemoteDataSource>()),
    );
    gh.lazySingleton<_i122.TrendingRepository>(
      () => _i122.TrendingRepositoryImpl(gh<_i165.TrendingRemoteDataSource>()),
    );
    gh.factory<_i705.ResendVerificationEmailUseCase>(
      () => _i705.ResendVerificationEmailUseCase(gh<_i225.AuthRepository>()),
    );
    gh.factory<_i44.SignUpUseCase>(
      () => _i44.SignUpUseCase(gh<_i225.AuthRepository>()),
    );
    gh.factory<_i461.SignInUseCase>(
      () => _i461.SignInUseCase(gh<_i225.AuthRepository>()),
    );
    gh.factory<_i877.GetCommentsUseCase>(
      () => _i877.GetCommentsUseCase(gh<_i702.CommentRepository>()),
    );
    gh.lazySingleton<_i695.CommunityRepository>(
      () =>
          _i764.CommunityRepositoryImpl(gh<_i1014.CommunityRemoteDataSource>()),
    );
    gh.factory<_i352.ProfileSetupProvider>(
      () => _i352.ProfileSetupProvider(
        remoteDataSource: gh<_i703.ProfileRemoteDataSource>(),
      ),
    );
    gh.factory<_i262.SignUpProvider>(
      () => _i262.SignUpProvider(
        gh<_i44.SignUpUseCase>(),
        gh<_i705.ResendVerificationEmailUseCase>(),
        gh<_i454.SupabaseClient>(),
      ),
    );
    gh.factory<_i1062.GetTrendingPostsUseCase>(
      () => _i1062.GetTrendingPostsUseCase(gh<_i122.TrendingRepository>()),
    );
    gh.factory<_i938.GetPostsByCommunityUseCase>(
      () => _i938.GetPostsByCommunityUseCase(gh<_i14.PostRepository>()),
    );
    gh.factory<_i938.CreatePostUseCase>(
      () => _i938.CreatePostUseCase(gh<_i14.PostRepository>()),
    );
    gh.factory<_i938.ToggleLikeUseCase>(
      () => _i938.ToggleLikeUseCase(gh<_i14.PostRepository>()),
    );
    gh.factory<_i938.AddCommentUseCase>(
      () => _i938.AddCommentUseCase(gh<_i14.PostRepository>()),
    );
    gh.factory<_i938.IncrementShareUseCase>(
      () => _i938.IncrementShareUseCase(gh<_i14.PostRepository>()),
    );
    gh.factory<_i416.SignInProvider>(
      () => _i416.SignInProvider(gh<_i461.SignInUseCase>()),
    );
    gh.factory<_i341.GetCommunitiesUseCase>(
      () => _i341.GetCommunitiesUseCase(gh<_i695.CommunityRepository>()),
    );
    gh.factory<_i727.CommunityProvider>(
      () => _i727.CommunityProvider(
        getCommunitiesUseCase: gh<_i341.GetCommunitiesUseCase>(),
        getPostsByCommunityUseCase: gh<_i938.GetPostsByCommunityUseCase>(),
        createPostUseCase: gh<_i938.CreatePostUseCase>(),
        toggleLikeUseCase: gh<_i938.ToggleLikeUseCase>(),
        addCommentUseCase: gh<_i938.AddCommentUseCase>(),
        incrementShareUseCase: gh<_i938.IncrementShareUseCase>(),
        getTrendingPostsUseCase: gh<_i1062.GetTrendingPostsUseCase>(),
        getCommentsUseCase: gh<_i877.GetCommentsUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i464.RegisterModule {}
