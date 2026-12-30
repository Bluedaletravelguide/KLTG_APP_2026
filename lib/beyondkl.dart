import 'package:flutter/material.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/place_list_view.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/widgets/api_future_view.dart';
import 'package:kltheguide/services/maps_service.dart';
import 'package:kltheguide/services/place_text.dart';

import 'generated/l10n.dart';
import 'package:kltheguide/widgets/responsive_grid.dart';
import 'widgets/content_safe_area.dart';

class BeyondKL extends StatelessWidget {
  final List<Map<String, dynamic>> dataList = [
    {
      "name": S.current.islands,
      "image":
          "https://www.kltheguide.com.my/assets/img/beyondkl/ISLAND-01.jpg",
      "icon": Icons.beach_access,
    },
    {
      "name": S.current.hillStation,
      "image":
          "https://www.kltheguide.com.my/assets/img/beyondkl/HILL-STATION-01.jpg",
      "icon": Icons.landscape,
    },
    {
      "name": S.current.waterfall,
      "image":
          "https://www.kltheguide.com.my/assets/img/beyondkl/WATERFALL-01.jpg",
      "icon": Icons.water,
    },
    {
      "name": S.current.hiking,
      "image": "https://www.kltheguide.com.my/assets/img/beyondkl/HIKING.jpg",
      "icon": Icons.hiking,
    },
    {
      "name": S.current.extremeSports,
      "image":
          "https://www.kltheguide.com.my/assets/img/beyondkl/EXTREME-SPORT-2.webp",
      "icon": Icons.sports_motorsports,
    },
  ];

  BeyondKL({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.accent),
        title: Text(
          S.of(context).beyondKL,
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
      ),
      body: ContentSafeArea(child: TopBannerAdLayout(
        child: Container(
        color: palette.background,
        // 2 / 3 / 4 columns by available width; re-lays out live on
        // fold/unfold and rotation.
        child: ResponsiveGrid(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          spacing: 12,
          childAspectRatio: 0.85,
          itemCount: dataList.length,
          itemBuilder: (context, index, tileWidth) {
            final item = dataList[index];
            return _BeyondKLGridTile(
              name: item["name"],
              image: item["image"],
              icon: item["icon"],
              index: index,
              palette: palette,
              titleFontSize: ResponsiveGrid.scaledFontSize(tileWidth, 15),
            );
          },
        ),
      ),
      )),
    );
  }
}

class _BeyondKLGridTile extends StatelessWidget {
  final String name;
  final String image;
  final IconData icon;
  final int index;
  final HomePalette palette;
  final double titleFontSize;

  const _BeyondKLGridTile({
    required this.name,
    required this.image,
    required this.icon,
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
          pushNamedWithAd(context, '/beyondkl-$index',
              arguments: {'index': index});
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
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
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: palette.accent, size: 18),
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

class _BeyondKLPage extends StatelessWidget {
  final String action;
  final String title;
  const _BeyondKLPage({required this.action, required this.title});

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.accent),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
      ),
      body: ContentSafeArea(child: TopBannerAdLayout(
        child: ApiFutureView<List<Map<String, dynamic>>>(
        load: () => fetchList(action),
        isEmpty: (data) => data.isEmpty,
        builder: (context, data) {
          final items = data.map((e) {
            final title = PlaceText.display(field(e, 'title'));
            // These rows normally keep the map link in `location`.
            final location = field(e, 'location');
            final locationUrl = field(e, 'locationurl');
            final hasMap = location.isNotEmpty || locationUrl.isNotEmpty;
            return PlaceItem(
              title: field(e, 'title'),
              imageUrl: field(e, 'image'),
              description: field(e, 'content'),
              location: location,
              locationUrl: locationUrl,
              onTap: hasMap
                  ? () => MapsService.open(
                        title: title,
                        address: PlaceText.display(location),
                        mapsUrl: PlaceText.link(locationUrl),
                      )
                  : null,
            );
          }).toList();
          return PlaceListView(items: items);
        },
      ),
      )),
    );
  }
}

class BeyondKL_I extends StatelessWidget {
  const BeyondKL_I({super.key});

  @override
  Widget build(BuildContext context) => _BeyondKLPage(
        action: 'appBeyondKL_i',
        title: S.of(context).islands,
      );
}

class BeyondKL_HS extends StatelessWidget {
  const BeyondKL_HS({super.key});

  @override
  Widget build(BuildContext context) => _BeyondKLPage(
        action: 'appBeyondKL_hs',
        title: S.of(context).hillStation,
      );
}

class BeyondKL_W extends StatelessWidget {
  const BeyondKL_W({super.key});

  @override
  Widget build(BuildContext context) => _BeyondKLPage(
        action: 'appBeyondKL_w',
        title: S.of(context).waterfall,
      );
}

class BeyondKL_H extends StatelessWidget {
  const BeyondKL_H({super.key});

  @override
  Widget build(BuildContext context) => _BeyondKLPage(
        action: 'appBeyondKL_h',
        title: S.of(context).hiking,
      );
}

class BeyondKL_ES extends StatelessWidget {
  const BeyondKL_ES({super.key});

  @override
  Widget build(BuildContext context) => _BeyondKLPage(
        action: 'appBeyondKL_es',
        title: S.of(context).extremeSports,
      );
}
