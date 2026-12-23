import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../features/events/event_models.dart';
import 'format.dart';

/// BIGSHOR's own pages, opened in the browser.
abstract final class BigshorLinks {
  static const terms = 'https://bigshor.com/terms';
  static const privacy = 'https://bigshor.com/privacy';
  static const guidelines = 'https://bigshor.com/community-guidelines';
  static const support = 'https://bigshor.com/support';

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
  if (!ok) messenger?.showSnackBar(const SnackBar(content: Text('Couldn\'t open that link.')));
}

/// What gets sent when someone shares an event. Readable on its own, even without the link.
String shareText(EventSummary e) => [
      e.title,
      [formatEventDate(e.startsAt), if (e.placeLine.isNotEmpty) e.placeLine].join(' · '),
      BigshorLinks.event(e.id),
    ].join('\n');

Future<void> shareEvent(BuildContext context, EventSummary e) async {
  final box = context.findRenderObject() as RenderBox?;
  await SharePlus.instance.share(ShareParams(
    text: shareText(e),
    subject: e.title,
    // iPads need to know where the button was.
    sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
  ));
}

/// Google Calendar's "add event" page, filled in. Times are sent in UTC so the time zone can't go wrong.
String calendarLink(EventSummary e) {
  String utc(DateTime d) => DateFormat("yyyyMMdd'T'HHmmss'Z'").format(d.toUtc());
  return Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': e.title,
    'dates': '${utc(e.startsAt)}/${utc(e.endsAt)}',
    'details': [?e.summary, BigshorLinks.event(e.id)].join('\n\n'),
    if (!e.isOnline) 'location': [?e.venueName, ?e.venueAddress, ?e.city].join(', '),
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
