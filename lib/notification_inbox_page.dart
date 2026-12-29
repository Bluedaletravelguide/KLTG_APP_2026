import 'package:kltheguide/l10n/app_formats.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/models/notification_record.dart';
import 'package:kltheguide/services/notification_inbox_service.dart';
import 'package:kltheguide/widgets/state_views.dart';
import 'widgets/content_safe_area.dart';

class NotificationInboxPage extends StatefulWidget {
  const NotificationInboxPage({super.key});

  @override
  State<NotificationInboxPage> createState() => _NotificationInboxPageState();
}

class _NotificationInboxPageState extends State<NotificationInboxPage> {
  @override
  void initState() {
    super.initState();
    // Opening the inbox reads everything in it (clears Home's bell dot).
    NotificationInboxService.markAllSeen();
  }

  String _relativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    final l = context.l10n;
    if (diff.inMinutes < 1) return l.timeJustNow;
    if (diff.inMinutes < 60) return l.timeMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l.timeHoursAgo(diff.inHours);
    if (diff.inDays < 7) return l.timeDaysAgo(diff.inDays);
    return AppFormats.date(l, time);
  }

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
          context.l10n.notifications,
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
        actions: [
          ValueListenableBuilder<List<NotificationRecord>>(
            valueListenable: NotificationInboxService.items,
            builder: (context, items, _) => IconButton(
              tooltip: context.l10n.notificationsClear,
              icon: Icon(Icons.delete_sweep_outlined, color: palette.accent),
              onPressed: items.isEmpty ? null : () => NotificationInboxService.clear(),
            ),
          ),
        ],
      ),
      body: ContentSafeArea(child: ValueListenableBuilder<List<NotificationRecord>>(
        valueListenable: NotificationInboxService.items,
        builder: (context, items, _) {
          if (items.isEmpty) {
            return EmptyStateView(
              icon: Icons.notifications_none_rounded,
              message: context.l10n.notificationsEmpty,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: palette.accent.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.notifications_rounded, color: palette.accent, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title.isEmpty ? context.l10n.notificationsNoTitle : item.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                          if (item.body.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              item.body,
                              style: TextStyle(fontSize: 13.5, color: palette.textSecondary),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Text(
                            _relativeTime(item.receivedAt),
                            style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      )),
    );
  }
}
