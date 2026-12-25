import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/models/chat_location.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/chat_location_bubble.dart';

void main() {
  testWidgets('renders a tappable location preview on desktop', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChatLocationBubble(
            location: ChatLocation(
              latitude: 11.5564,
              longitude: 104.9282,
              title: 'Current location',
            ),
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
        ),
      ),
    );

    expect(find.text('Current location'), findsOneWidget);
    expect(find.byIcon(Icons.location_on_rounded), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ChatLocationBubble)),
      matchesSemantics(
        label: 'Open Current location in maps',
        isButton: true,
        hasTapAction: true,
      ),
    );
  });
}
