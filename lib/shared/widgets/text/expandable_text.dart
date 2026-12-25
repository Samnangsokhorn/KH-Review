import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class ExpandableText extends StatefulWidget {
  final String text;
  final int maxLines;
  final TextStyle? textStyle;
  final TextStyle? actionTextStyle;
  final void Function(bool isExpanded)? onToggleChanged;
  final bool isExpanded;

  const ExpandableText({
    super.key,
    required this.text,
    this.maxLines = 3,
    this.textStyle,
    this.actionTextStyle,
    this.onToggleChanged,
    this.isExpanded = false,
  });

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _isExpanded = false;

  late final TapGestureRecognizer _toggleRecognizer;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isExpanded;
    _toggleRecognizer = TapGestureRecognizer()..onTap = _toggleExpanded;
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
    widget.onToggleChanged?.call(_isExpanded);
  }

  @override
  void didUpdateWidget(covariant ExpandableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _isExpanded = false;
    } else {
      if (oldWidget.isExpanded != widget.isExpanded) {
        _isExpanded = widget.isExpanded;
      }
    }
  }

  @override
  void dispose() {
    _toggleRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = widget.textStyle ?? AppTextStyle(color: AppColors.black);

    final actionStyle =
        widget.actionTextStyle ??
        AppTextStyle(color: AppColors.blueDarker, fontWeight: FontWeight.w600);

    return GestureDetector(
      onTap: _toggleExpanded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textDirection = Directionality.of(context);

          final fullTextPainter = TextPainter(
            text: TextSpan(text: widget.text, style: textStyle),
            maxLines: widget.maxLines,
            textDirection: textDirection,
            textScaler: .noScaling,
          )..layout(maxWidth: constraints.maxWidth);

          final isTextOverflowing = fullTextPainter.didExceedMaxLines;

          if (!isTextOverflowing) {
            return Text(widget.text, style: textStyle, textScaler: .noScaling);
          }

          final trimmedText = _findTrimmedText(
            maxWidth: constraints.maxWidth,
            textStyle: textStyle,
            actionStyle: actionStyle,
            textDirection: textDirection,
            textScaler: .noScaling,
          );

          return AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.fastOutSlowIn,
            alignment: Alignment.topCenter,
            clipBehavior: Clip.hardEdge,
            child: Container(
              child: _isExpanded
                  ? Text.rich(
                      textScaler: .noScaling,
                      TextSpan(
                        style: textStyle,
                        children: [
                          TextSpan(text: widget.text),
                          TextSpan(
                            text: ' See less',
                            style: actionStyle,
                            recognizer: _toggleRecognizer,
                          ),
                        ],
                      ),
                    )
                  : Text.rich(
                      textScaler: .noScaling,
                      TextSpan(
                        style: textStyle,
                        children: [
                          TextSpan(text: '$trimmedText... '),
                          TextSpan(
                            text: 'See more',
                            style: actionStyle,
                            recognizer: _toggleRecognizer,
                          ),
                        ],
                      ),
                      maxLines: widget.maxLines,
                      overflow: .clip,
                    ),
            ),
          );
        },
      ),
    );
  }

  String _findTrimmedText({
    required double maxWidth,
    required TextStyle textStyle,
    required TextStyle actionStyle,
    required TextDirection textDirection,
    required TextScaler textScaler,
  }) {
    int start = 0;
    int end = widget.text.length;
    String result = '';

    while (start <= end) {
      final middle = (start + end) ~/ 2;
      final candidate = widget.text.substring(0, middle).trimRight();

      final textPainter = TextPainter(
        textScaler: .noScaling,
        text: TextSpan(
          style: textStyle,
          children: [
            TextSpan(text: '$candidate... '),
            TextSpan(text: 'See more', style: actionStyle),
          ],
        ),
        maxLines: widget.maxLines,
        textDirection: textDirection,
      )..layout(maxWidth: maxWidth);

      if (textPainter.didExceedMaxLines) {
        end = middle - 1;
      } else {
        result = candidate;
        start = middle + 1;
      }
    }

    return result;
  }
}
