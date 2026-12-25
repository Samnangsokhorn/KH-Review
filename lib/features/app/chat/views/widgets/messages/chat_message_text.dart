import 'dart:math' as math;
import 'package:flutter/rendering.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/message_link_preview_card.dart';
import 'package:travel_project/features/auth/auth.dart';

class ChatMessageTextContent extends StatelessWidget {
  const ChatMessageTextContent({
    super.key,
    required this.data,
    required this.textColor,
    required this.isMine,
    this.inlineMetadataBuilder,
    this.metadataLineGap = 0,
    this.metadataInFooter = false,
  });

  final ChatMessage data;
  final Color textColor;
  final bool isMine;
  final WidgetBuilder? inlineMetadataBuilder;
  final double metadataLineGap;
  final bool metadataInFooter;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (data.content?.trim().isNotEmpty ?? false)
          ChatMessageText(
            text: data.content!,
            color: textColor,
            metadataBuilder: inlineMetadataBuilder,
            metadataLineGap: metadataLineGap,
            metadataInFooter: metadataInFooter,
          ),
        if (data.linkPreview != null) ...[
          if (data.content?.trim().isNotEmpty ?? false)
            const SizedBox(height: 8),
          MessageLinkPreviewCard(preview: data.linkPreview!, isMine: isMine),
        ],
      ],
    );
  }
}

class ChatMessageText extends StatelessWidget {
  const ChatMessageText({
    super.key,
    required this.text,
    required this.color,
    this.metadataBuilder,
    this.metadataLineGap = 0,
    this.metadataInFooter = false,
  });

  final String text;
  final Color color;
  final WidgetBuilder? metadataBuilder;
  final double metadataLineGap;
  final bool metadataInFooter;

  @override
  Widget build(BuildContext context) {
    // Shared by plain messages and media captions.
    final style = TextStyle(
      fontSize: getResponsive(12),
      height: 1.3,
      color: color,
    );
    final message = Text(text, style: style);
    final metadata = metadataBuilder;
    if (metadata == null) return message;

    return _TextWithMetadataLayout(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      metadataLineGap: metadataLineGap,
      metadataInFooter: metadataInFooter,
      children: [message, metadata(context)],
    );
  }
}

class _TextWithMetadataLayout extends MultiChildRenderObjectWidget {
  const _TextWithMetadataLayout({
    required this.text,
    required this.style,
    required this.textDirection,
    required this.textScaler,
    required this.metadataLineGap,
    required this.metadataInFooter,
    required super.children,
  });

  final String text;
  final TextStyle style;
  final TextDirection textDirection;
  final TextScaler textScaler;
  final double metadataLineGap;
  final bool metadataInFooter;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTextWithMetadata(
        text,
        style,
        textDirection,
        textScaler,
        metadataLineGap,
        metadataInFooter,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderTextWithMetadata renderObject,
  ) {
    if (renderObject.text == text &&
        renderObject.style == style &&
        renderObject.textDirection == textDirection &&
        renderObject.textScaler == textScaler &&
        renderObject.metadataLineGap == metadataLineGap &&
        renderObject.metadataInFooter == metadataInFooter) {
      return;
    }
    renderObject
      ..text = text
      ..style = style
      ..textDirection = textDirection
      ..textScaler = textScaler
      ..metadataLineGap = metadataLineGap
      ..metadataInFooter = metadataInFooter
      .._cachedLines = null
      ..markNeedsLayout();
  }
}

class _TextMetadataParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderTextWithMetadata extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  _RenderTextWithMetadata(
    this.text,
    this.style,
    this.textDirection,
    this.textScaler,
    this.metadataLineGap,
    this.metadataInFooter,
  );

  String text;
  TextStyle style;
  TextDirection textDirection;
  TextScaler textScaler;
  double metadataLineGap;
  bool metadataInFooter;

  final TextPainter _painter = TextPainter();
  List<LineMetrics>? _cachedLines;
  double? _cachedMaxWidth;

  @override
  void dispose() {
    _painter.dispose();
    super.dispose();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ContainerBoxParentData<RenderBox>) {
      child.parentData = _TextMetadataParentData();
    }
  }

  @override
  void performLayout() {
    final message = firstChild!;
    final metadata = lastChild!;
    message.layout(constraints.loosen(), parentUsesSize: true);
    metadata.layout(constraints.loosen(), parentUsesSize: true);

    // Cache line metrics across rebuilds and animation frames. Only changes
    // to text, typography, or available width require measuring again.
    if (_cachedLines == null || _cachedMaxWidth != constraints.maxWidth) {
      _painter
        ..text = TextSpan(text: text, style: style)
        ..textDirection = textDirection
        ..textScaler = textScaler
        ..layout(maxWidth: constraints.maxWidth);
      _cachedLines = _painter.computeLineMetrics();
      _cachedMaxWidth = constraints.maxWidth;
    }
    final lines = _cachedLines!;
    final lastLine = lines.isEmpty ? null : lines.last;
    var width = math.max(message.size.width, metadata.size.width);
    final inlineWidth = lastLine == null
        ? double.infinity
        : lastLine.left + lastLine.width + 5 + metadata.size.width;

    if (lines.length == 1 && inlineWidth <= constraints.maxWidth) {
      width = math.max(width, inlineWidth);
    }
    final fitsInline =
        lastLine != null &&
        textDirection == TextDirection.ltr &&
        inlineWidth <= width &&
        metadata.size.height <= lastLine.height;

    size = constraints.constrain(
      Size(
        width,
        message.size.height +
            (fitsInline || metadataInFooter
                ? 0
                : metadata.size.height + metadataLineGap),
      ),
    );
    (message.parentData! as ContainerBoxParentData<RenderBox>).offset =
        Offset.zero;
    (metadata.parentData! as ContainerBoxParentData<RenderBox>).offset = Offset(
      size.width - metadata.size.width,
      size.height - metadata.size.height,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (metadataInFooter) {
      // Keep the inline width without painting a second timestamp.
      context.paintChild(firstChild!, offset);
    } else {
      defaultPaint(context, offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
