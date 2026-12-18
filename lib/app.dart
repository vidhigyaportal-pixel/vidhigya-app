import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/app_config.dart';
import 'core/config/brand_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/theme.dart';
import 'core/widgets/offline_banner.dart';
import 'package:vidhigya/core/theme/colors.dart';

class VidhigyaApp extends ConsumerWidget {
  const VidhigyaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: BrandConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      routerConfig: router,
      builder: (context, child) {
        final content = OfflineBanner(child: child ?? const SizedBox.shrink());
        if (!AppConfig.isDevelopmentMode) return content;
        // Small corner ribbon so a development build is never mistaken for
        // a production one.
        return Banner(
          message: 'DEV',
          location: BannerLocation.topEnd,
          color: AppColors.primary,
          child: content,
        );
      },
    );
  }
}
