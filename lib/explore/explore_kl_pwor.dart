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

class _PWOR_Tab extends StatelessWidget {
  final String category;

  /// Fixed English label shown in My Trip. Unique per tab, because the trip
  /// planner identifies a place by category + title.
  final String tripCategory;
  const _PWOR_Tab({required this.category, required this.tripCategory});
  @override
  Widget build(BuildContext context) {
    return ApiFutureView<List<Map<String, dynamic>>>(
      load: () => fetchList('appExploreKL_PWOR', category: category),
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
                  website: field(e, 'website'),
                ))
            .toList();
        return PlaceListView(items: items, tripCategory: tripCategory);
      },
    );
  }
}

class ExploreKL_PWOR2 extends StatefulWidget {
  const ExploreKL_PWOR2({super.key});

  @override
  _ExploreKL_PWOR2State createState() => _ExploreKL_PWOR2State();
}

class _ExploreKL_PWOR2State extends State<ExploreKL_PWOR2> {
  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: palette.background,
        appBar: AppBar(
          backgroundColor: palette.background,
          elevation: 0,
          iconTheme: IconThemeData(color: palette.accent),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              color: palette.card,
              child: TabBar(
                isScrollable: true,
                indicatorColor: palette.accent,
                indicatorWeight: 3,
                tabs: [
                  Tab(text: S.of(context).muslim),
                  Tab(text: S.of(context).buddhistTao),
                  Tab(text: S.of(context).hindu),
                  Tab(text: S.of(context).others),
                ],
                labelColor: palette.textPrimary,
                unselectedLabelColor: palette.textSecondary,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          title: Text(
            S.of(context).placesOfWorship,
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
          child: TabBarView(
            children: [
              _PWOR_Tab(category: 'muslim', tripCategory: 'Muslim Worship'),
              _PWOR_Tab(category: 'tao', tripCategory: 'Buddhist/Tao Worship'),
              _PWOR_Tab(category: 'hindu', tripCategory: 'Hindu Worship'),
              _PWOR_Tab(category: 'other', tripCategory: 'Other Worship'),
            ],
          ),
        ),
      )),
      ),
    );
  }
}
