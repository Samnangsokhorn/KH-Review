import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';
import 'package:travel_project/features/app/chat/views/widgets/message_list/chat_shimmer_loading_widget.dart';

void main() {
  testWidgets('chat shimmer has a visible white highlight', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light(),
        home: const Scaffold(
          body: ChatShimmerLoadingWidget(width: 120, height: 40),
        ),
      ),
    );

    final gradient = tester.widget<Shimmer>(find.byType(Shimmer)).gradient;
    final base = gradient.colors.first;
    final highlight = gradient.colors[2];

    expect(highlight.r, 1);
    expect(highlight.g, 1);
    expect(highlight.b, 1);
    expect(highlight.computeLuminance(), greaterThan(base.computeLuminance()));
  });
}
