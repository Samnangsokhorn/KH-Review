import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:travel_project/features/moment/models/mention_model.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';

// enum EnumMentionType { place, user, hashtag, phone, email, link }    available detection

class DetectableText extends StatelessWidget {
  final String text;
  final List<MentionModel> mentions;
  final void Function(String mentionText, EnumMentionType? type)? onMentionTap;

  const DetectableText({
    super.key,
    required this.text,
    required this.mentions,
    this.onMentionTap,
  });

  @override
  Widget build(BuildContext context) {
    final List<TextSpan> spans = [];
    int currentIndex = 0;

    final List<_TextPart> parts = [];

    for (final mention in mentions) {
      final prefix = mention.type == .hashtag ? '#' : '@';
      final mentionText = "$prefix${mention.displayText}";

      final start = text.indexOf(mentionText);

      if (start != -1) {
        parts.add(
          _TextPart(
            start: start,
            end: start + mentionText.length,
            text: mentionText,
            isClickable: true,
            type: mention.type,
          ),
        );
      }
    }

    final regex = RegExp(
      r'([a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})|' // email
      r'((?:\+?\d{1,3})?[ -]?\d{8,15})|' //  phone
      r'((https?:\/\/|www\.)[^\s]+)', //  link
      caseSensitive: false,
    );

    for (final match in regex.allMatches(text)) {
      parts.add(
        _TextPart(
          start: match.start,
          end: match.end,
          text: match.group(0)!,
          isClickable: true,
        ),
      );
    }

    /// Sort by position
    parts.sort((a, b) => a.start.compareTo(b.start));

    for (final part in parts) {
      if (part.start > currentIndex) {
        spans.add(
          TextSpan(
            text: text.substring(currentIndex, part.start),
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontSize: getResponsive(12),
              color: AppColors.whiteDarker,
            ),
          ),
        );
      }

      spans.add(
        TextSpan(
          text: part.text,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            fontSize: getResponsive(12),
            color: AppColors.blueDarker,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              final emailRegex = RegExp(
                r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                caseSensitive: false,
              );

              final phoneRegex = RegExp(
                r'^(?:\+?\d{1,3})?[ -]?\d{8,15}$',
                caseSensitive: false,
              );

              final linkRegex = RegExp(
                r'^((https?:\/\/|www\.)[^\s]+)$',
                caseSensitive: false,
              );

              bool isEmail = emailRegex.hasMatch(part.text);

              EnumMentionType? type;

              if ((part.text.contains('@') & !isEmail) ||
                  part.text.contains('#')) {
                type = part.type;
              }
              //phone
              else if (phoneRegex.hasMatch(part.text)) {
                type = .phone;
              }
              //  link
              else if (linkRegex.hasMatch(part.text)) {
                type = .link;
              }
              //  email
              else if (emailRegex.hasMatch(part.text)) {
                type = .email;
              }

              onMentionTap?.call(part.text, type);
            },
        ),
      );

      currentIndex = part.end;
    }

    if (currentIndex < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(currentIndex),
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            fontSize: getResponsive(13),
            color: AppColors.whiteDarker,
          ),
        ),
      );
    }

    return RichText(
      textScaler: .noScaling,
      text: TextSpan(children: spans),
    );
  }
}

class _TextPart {
  final int start;
  final int end;
  final String text;
  final bool isClickable;

  EnumMentionType? type;

  _TextPart({
    required this.start,
    required this.end,
    required this.text,
    required this.isClickable,
    this.type,
  });
}
