import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:travel_project/features/moment/models/mention_model.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class ExpandableDetectableText extends StatefulWidget {
  final String text;
  final List<MentionModel> mentions;
  final int maxLines;
  final TextStyle? textStyle;
  final TextStyle? detectedTextStyle;
  final TextStyle? actionTextStyle;
  final bool isExpanded;
  final void Function(bool isExpanded)? onToggleChanged;
  final void Function(String mentionText, EnumMentionType? type)? onMentionTap;

  const ExpandableDetectableText({
    super.key,
    required this.text,
    required this.mentions,
    this.maxLines = 2,
    this.textStyle,
    this.detectedTextStyle,
    this.actionTextStyle,
    this.isExpanded = false,
    this.onToggleChanged,
    this.onMentionTap,
  }) : assert(maxLines > 0);

  @override
  State<ExpandableDetectableText> createState() =>
      _ExpandableDetectableTextState();
}

class _ExpandableDetectableTextState extends State<ExpandableDetectableText> {
  static final RegExp _emailRegex = RegExp(
    r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
    caseSensitive: false,
  );

  static final RegExp _phoneRegex = RegExp(r'(?:\+?\d{1,3}[ -]?)?\d{8,15}');

  static final RegExp _linkRegex = RegExp(
    r'(?:https?:\/\/|www\.)[^\s]+',
    caseSensitive: false,
  );

  static final RegExp _wordCharacterRegex = RegExp(r'[a-zA-Z0-9_]');

  late bool _isExpanded;
  late final TapGestureRecognizer _toggleRecognizer;
  List<_TextPart> _parts = const [];
  List<TapGestureRecognizer> _partRecognizers = const [];

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isExpanded;
    _toggleRecognizer = TapGestureRecognizer()..onTap = _toggleExpanded;
    _rebuildDetectedParts();
  }

  @override
  void didUpdateWidget(covariant ExpandableDetectableText oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.text != widget.text) {
      _isExpanded = widget.isExpanded;
    } else if (oldWidget.isExpanded != widget.isExpanded) {
      _isExpanded = widget.isExpanded;
    }

    // Rebuild even when the same mutable mentions list instance is reused.
    _rebuildDetectedParts();
  }

  @override
  void dispose() {
    _toggleRecognizer.dispose();
    for (final recognizer in _partRecognizers) {
      recognizer.dispose();
    }
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() => _isExpanded = !_isExpanded);
    widget.onToggleChanged?.call(_isExpanded);
  }

  void _rebuildDetectedParts() {
    for (final recognizer in _partRecognizers) {
      recognizer.dispose();
    }

    _parts = _detectParts();
    _partRecognizers = _parts
        .map((part) {
          return TapGestureRecognizer()
            ..onTap = () {
              widget.onMentionTap?.call(
                widget.text.substring(part.start, part.end),
                part.type,
              );
            };
        })
        .toList(growable: false);
  }

  List<_TextPart> _detectParts() {
    final candidates = <_TextPart>[];

    for (final mention in widget.mentions) {
      final prefix = mention.type == .hashtag ? '#' : '@';
      final mentionText = '$prefix${mention.displayText}';

      if (checkNull(mention.displayText).isEmpty) {
        continue;
      }

      var searchFrom = 0;
      while (searchFrom < widget.text.length) {
        final start = widget.text.indexOf(mentionText, searchFrom);
        if (start == -1) {
          break;
        }

        final end = start + mentionText.length;
        if (_hasMentionBoundaries(start, end)) {
          candidates.add(
            _TextPart(
              start: start,
              end: end,
              type: mention.type ?? .email,
              priority: 2,
            ),
          );
        }

        searchFrom = end;
      }
    }

    _addRegexMatches(candidates, _emailRegex, EnumMentionType.email);
    _addRegexMatches(candidates, _phoneRegex, EnumMentionType.phone);

    for (final match in _linkRegex.allMatches(widget.text)) {
      var end = match.end;
      const trailingPunctuation = '.,!?;:)]}';

      while (end > match.start &&
          trailingPunctuation.contains(widget.text[end - 1])) {
        end--;
      }

      if (end > match.start) {
        candidates.add(
          _TextPart(
            start: match.start,
            end: end,
            type: EnumMentionType.link,
            priority: 1,
          ),
        );
      }
    }

    candidates.sort((a, b) {
      final positionComparison = a.start.compareTo(b.start);
      if (positionComparison != 0) {
        return positionComparison;
      }

      final priorityComparison = b.priority.compareTo(a.priority);
      if (priorityComparison != 0) {
        return priorityComparison;
      }

      return b.end.compareTo(a.end);
    });

    final result = <_TextPart>[];
    for (final candidate in candidates) {
      if (result.isEmpty || candidate.start >= result.last.end) {
        result.add(candidate);
      }
    }

    return result;
  }

  void _addRegexMatches(
    List<_TextPart> candidates,
    RegExp regex,
    EnumMentionType type,
  ) {
    for (final match in regex.allMatches(widget.text)) {
      candidates.add(
        _TextPart(start: match.start, end: match.end, type: type, priority: 1),
      );
    }
  }

  bool _hasMentionBoundaries(int start, int end) {
    final hasValidStart =
        start == 0 || !_wordCharacterRegex.hasMatch(widget.text[start - 1]);
    final hasValidEnd =
        end == widget.text.length ||
        !_wordCharacterRegex.hasMatch(widget.text[end]);
    return hasValidStart && hasValidEnd;
  }

  @override
  Widget build(BuildContext context) {
    final normalStyle =
        widget.textStyle ??
        (Theme.of(context).textTheme.displayMedium ?? const TextStyle())
            .copyWith(
              fontSize: getResponsive(12),
              color: Theme.of(
                context,
              ).textTheme.displayMedium?.color?.withValues(alpha: 0.8),
            );

    final detectedStyle =
        widget.detectedTextStyle ??
        normalStyle.copyWith(color: AppColors.blueDarker);

    final actionStyle =
        widget.actionTextStyle ??
        normalStyle.copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(
            context,
          ).textTheme.displayMedium?.color?.withValues(alpha: 0.37),
        );

    return GestureDetector(
      onTap: _toggleExpanded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textDirection = Directionality.of(context);

          final fullTextPainter = TextPainter(
            text: TextSpan(
              style: normalStyle,
              children: _buildContentSpans(
                end: widget.text.length,
                normalStyle: normalStyle,
                detectedStyle: detectedStyle,
                includeRecognizers: false,
              ),
            ),
            maxLines: widget.maxLines,
            textDirection: textDirection,
            textScaler: TextScaler.noScaling,
          )..layout(maxWidth: constraints.maxWidth);

          final isTextOverflowing = fullTextPainter.didExceedMaxLines;

          if (!isTextOverflowing) {
            return RichText(
              textScaler: TextScaler.noScaling,
              text: TextSpan(
                style: normalStyle,
                children: _buildContentSpans(
                  end: widget.text.length,
                  normalStyle: normalStyle,
                  detectedStyle: detectedStyle,
                  includeRecognizers: true,
                ),
              ),
            );
          }

          final trimEnd = _findTrimEnd(
            maxWidth: constraints.maxWidth,
            normalStyle: normalStyle,
            detectedStyle: detectedStyle,
            actionStyle: actionStyle,
            textDirection: textDirection,
          );

          return AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.fastOutSlowIn,
            alignment: Alignment.topCenter,
            clipBehavior: Clip.hardEdge,
            child: RichText(
              textScaler: TextScaler.noScaling,
              maxLines: _isExpanded ? null : widget.maxLines,
              overflow: TextOverflow.clip,
              text: TextSpan(
                style: normalStyle,
                children: _isExpanded
                    ? [
                        ..._buildContentSpans(
                          end: widget.text.length,
                          normalStyle: normalStyle,
                          detectedStyle: detectedStyle,
                          includeRecognizers: true,
                        ),
                        TextSpan(
                          text: ' See less',
                          style: actionStyle,
                          recognizer: _toggleRecognizer,
                        ),
                      ]
                    : [
                        ..._buildContentSpans(
                          end: trimEnd,
                          normalStyle: normalStyle,
                          detectedStyle: detectedStyle,
                          includeRecognizers: true,
                        ),
                        TextSpan(text: '... ', style: normalStyle),
                        TextSpan(
                          text: 'See more',
                          style: actionStyle,
                          recognizer: _toggleRecognizer,
                        ),
                      ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<InlineSpan> _buildContentSpans({
    required int end,
    required TextStyle normalStyle,
    required TextStyle detectedStyle,
    required bool includeRecognizers,
  }) {
    final spans = <InlineSpan>[];
    var currentIndex = 0;

    for (var index = 0; index < _parts.length; index++) {
      final part = _parts[index];
      if (part.start >= end) {
        break;
      }

      if (part.start > currentIndex) {
        spans.add(
          TextSpan(
            text: widget.text.substring(currentIndex, part.start),
            style: normalStyle,
          ),
        );
      }

      final partEnd = part.end > end ? end : part.end;
      spans.add(
        TextSpan(
          text: widget.text.substring(part.start, partEnd),
          style: detectedStyle,
          recognizer: includeRecognizers ? _partRecognizers[index] : null,
        ),
      );
      currentIndex = partEnd;
    }

    if (currentIndex < end) {
      spans.add(
        TextSpan(
          text: widget.text.substring(currentIndex, end),
          style: normalStyle,
        ),
      );
    }

    return spans;
  }

  int _findTrimEnd({
    required double maxWidth,
    required TextStyle normalStyle,
    required TextStyle detectedStyle,
    required TextStyle actionStyle,
    required TextDirection textDirection,
  }) {
    var start = 0;
    var end = widget.text.length;
    var result = 0;

    while (start <= end) {
      final middle = (start + end) ~/ 2;
      final safeEnd = _avoidSplittingDetectedPart(middle);
      final candidate = widget.text.substring(0, safeEnd).trimRight();
      final candidateEnd = candidate.length;

      final textPainter = TextPainter(
        textScaler: TextScaler.noScaling,
        text: TextSpan(
          style: normalStyle,
          children: [
            ..._buildContentSpans(
              end: candidateEnd,
              normalStyle: normalStyle,
              detectedStyle: detectedStyle,
              includeRecognizers: false,
            ),
            TextSpan(text: '... ', style: normalStyle),
            TextSpan(text: 'See more', style: actionStyle),
          ],
        ),
        maxLines: widget.maxLines,
        textDirection: textDirection,
      )..layout(maxWidth: maxWidth);

      if (textPainter.didExceedMaxLines) {
        end = middle - 1;
      } else {
        result = candidateEnd;
        start = middle + 1;
      }
    }

    return result;
  }

  int _avoidSplittingDetectedPart(int end) {
    for (final part in _parts) {
      if (part.start < end && end < part.end) {
        return part.start;
      }
    }
    return end;
  }
}

class _TextPart {
  final int start;
  final int end;
  final EnumMentionType type;
  final int priority;

  const _TextPart({
    required this.start,
    required this.end,
    required this.type,
    required this.priority,
  });
}
