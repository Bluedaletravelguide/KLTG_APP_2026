import 'package:flutter/material.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/widgets/api_future_view.dart';
import 'package:kltheguide/widgets/place_list_view.dart';
import 'generated/l10n.dart';
import 'widgets/content_safe_area.dart';

class MedicalT extends StatefulWidget {
  const MedicalT({super.key});

  @override
  _MedicalTState createState() => _MedicalTState();
}

class _MedicalTState extends State<MedicalT> {
  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return DefaultTabController(
      length: 5,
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
                  Tab(
                    child: Row(
                      children: [
                        const Icon(Icons.local_hospital, size: 18),
                        const SizedBox(width: 6),
                        Text(S.of(context).healthcare),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      children: [
                        const Icon(Icons.medical_services, size: 18),
                        const SizedBox(width: 6),
                        Text(S.of(context).dental),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      children: [
                        const Icon(Icons.face, size: 18),
                        const SizedBox(width: 6),
                        Text(S.of(context).dermatologist),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      children: [
                        const Icon(Icons.visibility, size: 18),
                        const SizedBox(width: 6),
                        Text(S.of(context).ophthalmologist),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      children: [
                        const Icon(Icons.healing, size: 18),
                        const SizedBox(width: 6),
                        Text(S.of(context).plasticSurgery),
                      ],
                    ),
                  ),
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
            S.of(context).medicalTourism,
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
              _MedicalTab(action: 'appMedicalT_hc'),
              _MedicalTab(action: 'appMedicalT_dtl'),
              _MedicalTab(action: 'appMedicalT_der'),
              _MedicalTab(action: 'appMedicalT_oph'),
              _MedicalTab(action: 'appMedicalT_ps'),
            ],
          ),
        ),
      )),
      ),
    );
  }
}

class _MedicalTab extends StatelessWidget {
  final String action;
  const _MedicalTab({required this.action});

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
                  hours: field(e, 'hours'),
                  locationUrl: field(e, 'locationurl'),
                ))
            .toList();
        return PlaceListView(items: items, tripCategory: 'Medical Tourism');
      },
    );
  }
}
