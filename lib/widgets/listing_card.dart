import 'package:flutter/material.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/models/listing_item.dart';
import 'package:kltheguide/models/trip_item.dart';
import 'package:kltheguide/services/url_service.dart';
import 'package:kltheguide/widgets/content_card.dart';
import 'package:kltheguide/widgets/place_actions.dart';

/// A single capability-complete listing card: image, title, optional
/// description/address/hours, and one action button per non-empty contact
/// method (maps/phone/website) — a listing with no website, say, simply
/// has no website button instead of one that does nothing when tapped.
class ListingCard extends StatelessWidget {
  /// 0-based position in the list (alternating background + number badge).
  final int index;
  final String title;
  final String imageUrl;
  final String? description;
  final String? address;
  final String? hours;
  final String? phone;
  final String? website;
  final String? mapsUrl;
  final VoidCallback? onTap;
  // When set, shows an "Add to Trip" action and enables the whole
  // add-to-itinerary flow below. Null (the default) hides the button
  // entirely, so call sites opt in per-page.
  final String? category;

  const ListingCard({
    super.key,
    this.index = 0,
    required this.title,
    required this.imageUrl,
    this.description,
    this.address,
    this.hours,
    this.phone,
    this.website,
    this.mapsUrl,
    this.onTap,
    this.category,
  });

  factory ListingCard.fromItem(
    ListingItem item, {
    Key? key,
    required int index,
    VoidCallback? onTap,
    String? category,
  }) {
    return ListingCard(
      key: key,
      index: index,
      title: item.title,
      imageUrl: item.imageUrl,
      description: item.description,
      address: item.address,
      hours: item.hours,
      phone: item.contact,
      website: item.website,
      mapsUrl: item.mapsUrl,
      onTap: onTap,
      category: category,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);
    final hasMaps = mapsUrl != null && mapsUrl!.isNotEmpty;
    final hasPhone = phone != null && phone!.isNotEmpty;
    final hasWebsite = website != null && website!.isNotEmpty;

    final actions = <Widget>[
      if (hasMaps)
        PlaceActionButton(
          icon: Icons.map_outlined,
          label: S.of(context).maps,
          filled: true,
          palette: palette,
          onTap: () => UrlService.launchURL(mapsUrl!),
        ),
      if (hasPhone)
        PlaceActionButton(
          icon: Icons.phone_outlined,
          label: S.of(context).phone,
          filled: !hasMaps,
          palette: palette,
          onTap: () => UrlService.callPhone(context, phone!),
        ),
      if (hasWebsite)
        PlaceActionButton(
          icon: Icons.language_outlined,
          label: S.of(context).website,
          filled: !hasMaps && !hasPhone,
          palette: palette,
          onTap: () => UrlService.launchURL(website!),
        ),
      if (category != null)
        PlaceActionButton(
          icon: Icons.card_travel,
          label: 'Add to Trip',
          filled: !hasMaps && !hasPhone && !hasWebsite,
          palette: palette,
          onTap: () => addPlaceToTrip(
            context,
            TripItem(
              title: title,
              imageUrl: imageUrl,
              description: description ?? '',
              address: address ?? '',
              mapsUrl: mapsUrl ?? '',
              hours: hours ?? '',
              contact: phone ?? '',
              website: website ?? '',
              category: category!,
            ),
          ),
        ),
    ];

    return ContentCard(
      index: index,
      title: title,
      imageUrl: imageUrl,
      borderRadius: 20,
      contentPadding: const EdgeInsets.all(18),
      description: description ?? '',
      onTap: onTap,
      imageOverlays: [
        PlaceShareButton(title: title, address: address, mapsUrl: mapsUrl),
      ],
      details: [
        ContentDetail(
          icon: Icons.location_on_outlined,
          label: S.of(context).location,
          value: address ?? '',
        ),
        ContentDetail(
          icon: Icons.access_time_outlined,
          label: S.of(context).operatingHours,
          value: hours ?? '',
        ),
      ],
      footer: actions.isEmpty
          ? null
          : Row(
              children: [
                for (int i = 0; i < actions.length; i++) ...[
                  if (i != 0) const SizedBox(width: 10),
                  Expanded(child: actions[i]),
                ],
              ],
            ),
    );
  }
}
