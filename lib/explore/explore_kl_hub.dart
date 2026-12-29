// ignore_for_file: camel_case_types

import 'package:kltheguide/core/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:kltheguide/widgets/responsive_grid.dart';
import '../widgets/content_safe_area.dart';

class ExploreKL extends StatelessWidget {
  const ExploreKL({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    final List<Map<String, dynamic>> dataList = [
      {
        "name": AppLocalizations.of(context).whatToDo,
        "image": "https://www.kltheguide.com.my/assets/img/explorekl/wtd.webp"
      },
      {
        "name": AppLocalizations.of(context).historicalSites,
        "image": "https://www.kltheguide.com.my/assets/img/explorekl/hs.webp"
      },
      {
        "name": AppLocalizations.of(context).placesOfWorship,
        "image": "https://www.kltheguide.com.my/assets/img/explorekl/pwor.webp"
      },
      {
        "name": AppLocalizations.of(context).whatToEat,
        "image": "https://www.kltheguide.com.my/assets/img/explorekl/wte.webp"
      },
      {
        "name": AppLocalizations.of(context).nightLife,
        "image": "https://www.kltheguide.com.my/assets/img/explorekl/nl.webp"
      },
      {
        "name": AppLocalizations.of(context).cityKids(AppConfig.cityShort),
        "image":
            "https://www.kltheguide.com.my/assets/img/explorekl/kl4kids.webp"
      },
      {
        "name": AppLocalizations.of(context).sightseeing,
        "image": "https://www.kltheguide.com.my/assets/img/explorekl/ss.webp"
      },
      {
        "name": AppLocalizations.of(context).parks,
        "image": "https://www.kltheguide.com.my/assets/img/explorekl/parks.jpg"
      },
    ];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.accent),
        title: Text(
          AppLocalizations.of(context).cityExplore(AppConfig.cityShort),
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
        actions: [AppBarMore(iconColor: palette.accent)],
      ),
      body: ContentSafeArea(child: TopBannerAdLayout(
        child: Container(
        color: palette.background,
        // 2 / 3 / 4 columns by available width; re-lays out live on
        // fold/unfold and rotation.
        child: ResponsiveGrid(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          spacing: 12,
          childAspectRatio: 0.85,
          itemCount: dataList.length,
          itemBuilder: (context, index, tileWidth) {
            final item = dataList[index];
            return _ExploreKLGridTile(
                name: item["name"],
                image: item["image"],
                index: index,
                palette: palette,
                titleFontSize: ResponsiveGrid.scaledFontSize(tileWidth, 15));
          },
        ),
      ),
      )),
    );
  }
}

class _ExploreKLGridTile extends StatelessWidget {
  final String name;
  final String image;
  final int index;
  final HomePalette palette;
  final double titleFontSize;

  const _ExploreKLGridTile({
    required this.name,
    required this.image,
    required this.index,
    required this.palette,
    this.titleFontSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          pushNamedWithAd(context, '/explorekl-$index',
              arguments: {'index': index});
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              cacheManager: AppImageCache.instance,
              imageUrl: image,
              fit: BoxFit.cover,
              memCacheWidth: 400,
              placeholder: (context, url) => Container(
                color: palette.card,
                child: Center(
                  child: CircularProgressIndicator(color: palette.accent),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: palette.card,
                child: Icon(Icons.image_not_supported_outlined,
                    color: palette.textSecondary),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.75)
                  ],
                  stops: const [0.4, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Raleway',
                  color: Colors.white,
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  shadows: const [
                    Shadow(
                        offset: Offset(0, 1),
                        blurRadius: 3.0,
                        color: Colors.black45),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
