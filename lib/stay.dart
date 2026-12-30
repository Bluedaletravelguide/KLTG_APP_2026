import 'package:flutter/material.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/widgets/api_future_view.dart';
import 'package:kltheguide/widgets/place_list_view.dart';
import 'generated/l10n.dart';
import 'widgets/content_safe_area.dart';

class Stay extends StatefulWidget {
  const Stay({super.key});

  @override
  _StayState createState() => _StayState();
}

class _StayState extends State<Stay> {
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
          title: Text(
            S.of(context).placesToStay,
            style: TextStyle(
              fontFamily: 'Raleway',
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: palette.textPrimary,
            ),
          ),
          actions: [AppBarMore(iconColor: palette.accent)],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(50),
            child: Container(
              color: palette.card,
              child: TabBar(
                isScrollable: true,
                indicatorColor: palette.accent,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: palette.textPrimary,
                unselectedLabelColor: palette.textSecondary,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 14,
                ),
                tabs: [
                  Tab(text: S.of(context).topPlacesToStay),
                  Tab(text: S.of(context).hotels),
                  Tab(text: S.of(context).budgetHotels),
                  Tab(text: S.of(context).backpackersLodge),
                ],
              ),
            ),
          ),
        ),
        body: ContentSafeArea(child: TopBannerAdLayout(
        child: Container(
          color: palette.background,
          child: TabBarView(
            children: [
              _StayTab(action: 'appStay_top'),
              _StayTab(action: 'appStay_h'),
              _StayTab(action: 'appStay_bh'),
              _StayTab(action: 'appStay_bks'),
            ],
          ),
        ),
      )),
      ),
    );
  }
}

class _StayTab extends StatelessWidget {
  final String action;
  const _StayTab({required this.action});

  @override
  Widget build(BuildContext context) {
    return ApiFutureView<List<Map<String, dynamic>>>(
      load: () => fetchList(action),
      isEmpty: (data) => data.isEmpty,
      builder: (context, data) {
        final items = data
            .map((e) => PlaceItem(
                  title: field(e, 'title'),
                  imageUrl: field(e, 'image'),
                  description: field(e, 'content'),
                  location: field(e, 'location'),
                  locationUrl: field(e, 'locationurl'),
                  phone: field(e, 'phone'),
                  website: field(e, 'website'),
                ))
            .toList();
        return PlaceListView(items: items, tripCategory: 'Stay');
      },
    );
  }
}
