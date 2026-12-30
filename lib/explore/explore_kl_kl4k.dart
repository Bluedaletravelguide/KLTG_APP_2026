// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/place_list_view.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/widgets/api_future_view.dart';
import '../generated/l10n.dart';
import '../widgets/content_safe_area.dart';

class ExploreKL_KL4K2 extends StatefulWidget {
  const ExploreKL_KL4K2({super.key});
  @override
  _ExploreKL_KL4K2State createState() => _ExploreKL_KL4K2State();
}

class _ExploreKL_KL4K2State extends State<ExploreKL_KL4K2> {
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
          S.of(context).kl4kids,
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
        child: ApiFutureView<List<Map<String, dynamic>>>(
        load: () => fetchList('appExploreKL_KL4K'),
        isEmpty: (data) => data.isEmpty,
        builder: (context, data) {
          final items = data
              .map((e) => PlaceItem(
                    title: field(e, 'title'),
                    imageUrl: field(e, 'image'),
                    description: field(e, 'content'),
                    location: field(e, 'location'),
                    locationUrl: field(e, 'locationurl'),
                    hours: field(e, 'hours'),
                    phone: field(e, 'phone'),
                  ))
              .toList();
          return PlaceListView(items: items, tripCategory: 'KL 4 Kids');
        },
      ),
      )),
    );
  }
}
