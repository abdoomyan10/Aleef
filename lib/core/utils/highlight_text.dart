import 'package:flutter/material.dart';

/// Builds a [TextSpan] highlighting case-insensitive occurrences of [query].
InlineSpan highlightQuery({
  required String text,
  required String query,
  required TextStyle baseStyle,
  required TextStyle highlightStyle,
}) {
  final q = query.trim();
  if (q.isEmpty || text.isEmpty) {
    return TextSpan(text: text, style: baseStyle);
  }
  final lower = text.toLowerCase();
  final needle = q.toLowerCase();
  final children = <InlineSpan>[];
  var start = 0;
  while (true) {
    final index = lower.indexOf(needle, start);
    if (index < 0) {
      children.add(TextSpan(text: text.substring(start), style: baseStyle));
      break;
    }
    if (index > start) {
      children.add(TextSpan(text: text.substring(start, index), style: baseStyle));
    }
    children.add(
      TextSpan(text: text.substring(index, index + needle.length), style: highlightStyle),
    );
    start = index + needle.length;
  }
  return TextSpan(children: children);
}
