import 'package:flutter/material.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/models/trip_item.dart';
import 'package:kltheguide/services/place_text.dart';
import 'package:kltheguide/services/url_service.dart';
import 'package:kltheguide/widgets/content_card.dart';
import 'package:kltheguide/widgets/content_end_marker.dart';
import 'package:kltheguide/widgets/location_detail_row.dart';
import 'package:kltheguide/widgets/place_actions.dart';

/// One place on a listing page. Holds the raw API values; [PlaceListView]
/// cleans them (see [PlaceText]) when it shows them. Leave a field out to
/// hide it.
class PlaceItem {
  final String title;
  final String imageUrl;
  final String description;

  /// Human-readable address / area (API `location`).
  final String location;

  /// Direct maps link (API `locationurl`), if the row has one.
  final String locationUrl;
  final String hours;
  final String phone;
  final String website;

  /// Whole-card tap. Null = card not tappable.
  final VoidCallback? onTap;

  /// Opens a detail page. When null, "Read more" expands the text in place.
  final VoidCallback? onReadMore;

  const PlaceItem({
    required this.title,
    required this.imageUrl,
    this.description = '',
    this.location = '',
    this.locationUrl = '',
    this.hours = '',
    this.phone = '',
    this.website = '',
    this.onTap,
    this.onReadMore,
  });
}

/// The shared list for every place-listing page: photo, title, description,
/// address box, then hours / phone / website boxes, ending with "-END-".
class PlaceListView extends StatelessWidget {
  final List<PlaceItem> items;

  /// When set, every card gets a Share button and an "Add to Trip" button
  /// that saves the place under this category.
  final String? tripCategory;

  /// Set to false to hide "Add to Trip" but keep the Share button.
  final bool showAddToTrip;

  const PlaceListView({
    super.key,
    required this.items,
    this.tripCategory,
    this.showAddToTrip = true,
  });

  // Scales the photo with screen width (16:9-ish), clamped for tiny phones
  // and tablets.
  static double _imageHeight(BuildContext context) =>
      (MediaQuery.sizeOf(context).width * 0.5).clamp(160.0, 320.0);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: HomePalette.of(context).background,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        // One extra slot for the "-END-" marker after the last entry.
        itemCount: items.length + 1,
        itemBuilder: (context, index) {
          if (index == items.length) return const ContentEndMarker();
          final item = items[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ContentCard(
              index: index,
              title: PlaceText.display(item.title),
              imageUrl: item.imageUrl,
              imageHeight: _imageHeight(context),
              borderRadius: 16,
              contentPadding: const EdgeInsets.all(14),
              description: PlaceText.display(item.description),
              imageOverlays: [
                if (tripCategory != null)
                  PlaceShareButton(
                    title: PlaceText.display(item.title),
                    address: PlaceText.display(item.location),
                    mapsUrl: PlaceText.link(item.locationUrl),
                  ),
              ],
              onTap: item.onTap,
              onReadMore: item.onReadMore,
              footer: _buildFooter(context, item),
            ),
          );
        },
      ),
    );
  }

  Widget? _buildFooter(BuildContext context, PlaceItem item) {
    final address = PlaceText.display(item.location);
    final mapsUrl = PlaceText.link(item.locationUrl);
    final hours = PlaceText.display(item.hours);
    final phone = PlaceText.display(item.phone);
    final website = PlaceText.link(item.website);

    final boxes = <Widget>[
      if (address.isNotEmpty || mapsUrl.isNotEmpty)
        LocationDetailRow(
          title: PlaceText.display(item.title),
          address: address,
          mapsUrl: mapsUrl,
        ),
      if (hours.isNotEmpty)
        _InfoBox(
          icon: Icons.access_time,
          label: S.of(context).operatingHours,
          value: hours,
        ),
      if (phone.isNotEmpty)
        _InfoBox(
          icon: Icons.phone,
          label: S.of(context).contact,
          value: phone,
          actionIcon: Icons.chevron_right,
          onTap: () => UrlService.callPhone(context, phone),
        ),
      if (website.isNotEmpty)
        _InfoBox(
          icon: Icons.language,
          label: S.of(context).website,
          value: website,
          actionIcon: Icons.open_in_new,
          onTap: () => UrlService.launchURL(website),
        ),
      if (tripCategory != null && showAddToTrip)
        PlaceActionButton(
          icon: Icons.card_travel,
          label: 'Add to Trip',
          filled: false,
          palette: HomePalette.of(context),
          // Raw values: the planner spots duplicates by raw title.
          onTap: () => addPlaceToTrip(
            context,
            TripItem(
              title: item.title,
              imageUrl: item.imageUrl,
              description: item.description,
              address: item.location,
              mapsUrl: item.locationUrl,
              hours: item.hours,
              contact: item.phone,
              website: item.website,
              category: tripCategory!,
            ),
          ),
        ),
    ];
    if (boxes.isEmpty) return null;
    return Column(
      children: [
        for (final (i, box) in boxes.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          box,
        ],
      ],
    );
  }
}

/// Hours / phone / website box, styled like [LocationDetailRow].
class _InfoBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final IconData? actionIcon;
  final VoidCallback? onTap;

  const _InfoBox({
    required this.icon,
    required this.label,
    required this.value,
    this.actionIcon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);
    return Semantics(
      button: onTap != null,
      label: label,
      child: Material(
        color: palette.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: palette.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.3,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  if (actionIcon != null) ...[
                    const SizedBox(width: 6),
                    Icon(actionIcon, size: 18, color: palette.accent),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
