import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bigshor_shared_models/event_models.dart';
import 'format.dart';
import 'package:bigshor_localization/words.dart';

/// BIGSHOR's own pages, opened in the browser.
abstract final class BigshorLinks {
  static const terms = 'https://bigshor.com/terms';
  static const privacy = 'https://bigshor.com/privacy';
  static const guidelines = 'https://bigshor.com/community-guidelines';
  static const support = 'https://bigshor.com/support';

  static String profile(String id) => 'https://bigshor.com/p/$id';
  static String event(String id) => 'https://bigshor.com/e/$id';
}

/// Opens an https link in the browser. Anything else is refused, because links can come from
/// organizers and news feeds.
Future<void> openLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final uri = Uri.tryParse(url);
  var ok = false;
  if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
  }
  if (!ok) messenger?.showSnackBar(SnackBar(content: Text(words.linksCouldntOpenThatLink)));
}

/// What gets sent when someone shares an event. Readable on its own, even without the link.
String shareText(EventSummary e) => [
      e.title,
      [formatEventDate(e.startsAt), if (e.placeLine.isNotEmpty) e.placeLine].join(' · '),
      BigshorLinks.event(e.id),
    ].join('\n');

Future<void> shareEvent(BuildContext context, EventSummary e) async {
  await shareTextFrom(context, shareText(e), subject: e.title);
}

/// Google Calendar's "add event" page, filled in. Times are sent in UTC so the time zone can't go wrong.
String calendarLink(EventSummary e) => googleCalendarLink(CalendarEntry.of(e));

String googleCalendarLink(CalendarEntry e) {
  String utc(DateTime d) => DateFormat("yyyyMMdd'T'HHmmss'Z'").format(d.toUtc());
  return Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': e.title,
    'dates': '${utc(e.start)}/${utc(e.end)}',
    'details': [?e.summary, BigshorLinks.event(e.id)].join('\n\n'),
    if ((e.place ?? '').isNotEmpty && e.place != words.linksOnline) 'location': e.place!,
  }).toString();
}

/// Maps search for the venue. Exact coordinates when we have them.
String? directionsLink(EventSummary e) {
  if (e.isOnline) return null;
  final query = e.latitude != null && e.longitude != null
      ? '${e.latitude},${e.longitude}'
      : [?e.venueName, ?e.venueAddress, ?e.city].join(', ');
  if (query.isEmpty) return null;
  return Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query}).toString();
}

/// What a calendar entry needs. Tickets kept offline can fill it without the whole event.
class CalendarEntry {
  const CalendarEntry({required this.id, required this.title, required this.start, required this.end, this.place, this.summary});

  factory CalendarEntry.of(EventSummary e) => CalendarEntry(
        id: e.id,
        title: e.title,
        start: e.startsAt,
        end: e.endsAt,
        place: e.isOnline ? words.linksOnline : [?e.venueName, ?e.venueAddress, ?e.city].join(', '),
        summary: e.summary,
      );

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final String? place;
  final String? summary;
}

/// An iCalendar file (RFC 5545), which Apple Calendar, Outlook and most others open. It reminds a day and two hours before.
String icsFile(CalendarEntry e, {DateTime? now}) {
  String utc(DateTime d) => DateFormat("yyyyMMdd'T'HHmmss'Z'").format(d.toUtc());
  String text(String s) => s.replaceAll(r'\', r'\\').replaceAll(';', r'\;').replaceAll(',', r'\,').replaceAll(RegExp(r'\r?\n'), r'\n');
  final lines = [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//BIGSHOR//Events//EN',
    'CALSCALE:GREGORIAN',
    'BEGIN:VEVENT',
    'UID:${e.id}@bigshor.com',
    'DTSTAMP:${utc(now ?? DateTime.now())}',
    'DTSTART:${utc(e.start)}',
    'DTEND:${utc(e.end)}',
    'SUMMARY:${text(e.title)}',
    if ((e.place ?? '').isNotEmpty) 'LOCATION:${text(e.place!)}',
    'DESCRIPTION:${text([?e.summary, BigshorLinks.event(e.id)].join('\n\n'))}',
    'URL:${BigshorLinks.event(e.id)}',
    for (final before in const ['P1D', 'PT2H']) ...['BEGIN:VALARM', 'ACTION:DISPLAY', 'DESCRIPTION:${text(e.title)}', 'TRIGGER:-$before', 'END:VALARM'],
    'END:VEVENT',
    'END:VCALENDAR',
  ];
  return '${lines.map(_foldLine).join('\r\n')}\r\n';
}

/// Calendar files may not have lines over 75 bytes. Longer ones continue on the next line after a space.
String _foldLine(String line) {
  final out = StringBuffer();
  var used = 0;
  for (final rune in line.runes) {
    final ch = String.fromCharCode(rune);
    final size = utf8.encode(ch).length;
    if (used + size > 74) {
      out.write('\r\n ');
      used = 1;
    }
    out.write(ch);
    used += size;
  }
  return out.toString();
}

/// Lets someone pick their calendar: Google's page, or a file for any other calendar app.
Future<void> showCalendarSheet(BuildContext context, CalendarEntry e, {required String googleLink}) async {
  final choice = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    builder: (c) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.event_available_rounded), title: Text(words.linksGoogleCalendar), onTap: () => Navigator.pop(c, 'google')),
        ListTile(leading: const Icon(Icons.file_download_outlined), title: Text(words.linksCalendarFile), subtitle: Text(words.linksForAppleCalendarOutlookAnd), onTap: () => Navigator.pop(c, 'file')),
      ]),
    ),
  );
  if (!context.mounted) return;
  if (choice == 'google') return openLink(context, googleLink);
  if (choice == 'file') {
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(utf8.encode(icsFile(e)), mimeType: 'text/calendar')],
      fileNameOverrides: ['${slugify(e.title)}.ics'],
      sharePositionOrigin: _originOf(context),
    ));
  }
}

/// iPads need to know where the button was.
Rect? _originOf(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  return box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
}

/// Shares plain text, such as a receipt or a news story.
Future<void> shareTextFrom(BuildContext context, String text, {String? subject}) =>
    SharePlus.instance.share(ShareParams(text: text, subject: subject, sharePositionOrigin: _originOf(context)));

/// Copies [text] and says so.
Future<void> copyText(BuildContext context, String text, String done) async {
  final messenger = ScaffoldMessenger.of(context);
  await Clipboard.setData(ClipboardData(text: text));
  messenger.showSnackBar(SnackBar(content: Text(done)));
}
