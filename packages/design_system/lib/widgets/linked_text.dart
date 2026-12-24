import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/links.dart';
import '../theme/tokens.g.dart';
import 'package:bigshor_localization/words.dart';

/// A piece of text, with the web address it points to when it is one.
typedef TextPart = ({String text, String? url});

/// Splits text into plain parts and web addresses. A full stop or bracket after an address isn't part of it.
/// Plain http is upgraded, because only https is ever opened.
List<TextPart> splitLinks(String text) {
  final parts = <TextPart>[];
  var at = 0;
  for (final m in RegExp(r'(https?://|www\.)[^\s<>"]+', caseSensitive: false).allMatches(text)) {
    final raw = m[0]!.replaceFirst(RegExp(r'[.,;:!?)\]}]+$'), '');
    if (raw.length < 8) continue;
    if (m.start > at) parts.add((text: text.substring(at, m.start), url: null));
    parts.add((text: raw, url: 'https://${raw.replaceFirst(RegExp(r'^https?://', caseSensitive: false), '')}'));
    at = m.start + raw.length;
  }
  if (at < text.length) parts.add((text: text.substring(at), url: null));
  return parts;
}

/// Text whose web addresses can be tapped. Long text can be folded with [foldAfter].
class LinkedText extends StatefulWidget {
  const LinkedText(this.text, {super.key, this.style, this.linkColor, this.foldAfter});
  final String text;
  final TextStyle? style;
  final Color? linkColor;

  /// Shows about this many lines and a More button when the text is longer.
  final int? foldAfter;

  @override
  State<LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends State<LinkedText> {
  final _taps = <TapGestureRecognizer>[];
  bool _open = false;

  void _clear() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _clear();
    final color = widget.linkColor ?? Theme.of(context).colorScheme.primary;
    final span = TextSpan(style: widget.style, children: [
      for (final p in splitLinks(widget.text))
        if (p.url == null)
          TextSpan(text: p.text)
        else
          TextSpan(
            text: p.text,
            style: TextStyle(color: color, decoration: TextDecoration.underline, decorationColor: color),
            recognizer: (_taps..add(TapGestureRecognizer()..onTap = () => openLink(context, p.url!))).last,
          ),
    ]);
    final fold = widget.foldAfter;
    if (fold == null) return Text.rich(span);
    return LayoutBuilder(builder: (context, box) {
      final measure = TextPainter(
        text: TextSpan(style: DefaultTextStyle.of(context).style.merge(widget.style), text: widget.text),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: fold,
      )..layout(maxWidth: box.maxWidth);
      final long = measure.didExceedMaxLines;
      measure.dispose();
      if (!long) return Text.rich(span);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(span, maxLines: _open ? null : fold, overflow: _open ? null : TextOverflow.fade),
          TextButton(
            style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: BsSpace.xs)),
            onPressed: () => setState(() => _open = !_open),
            child: Text(_open ? words.linkedTextShowLess : words.linkedTextReadMore),
          ),
        ],
      );
    });
  }
}
