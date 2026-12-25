import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mention_tag_text_field/mention_tag_text_field.dart';
import 'package:travel_project/features/moment/models/mention_model.dart';
import 'package:travel_project/features/moment/views/widgets/post/description_text_field.dart';
import 'package:travel_project/core/constant/app_size.dart';

void main() {
  testWidgets('initial mentions are highlighted in description order', (
    tester,
  ) async {
    const description = '#travel with @Mina at @Angkor Wat';
    final controller = MentionTagTextEditingController()..setText = description;
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    final place = MentionModel(
      id: 'place-1',
      displayText: 'Angkor Wat',
      type: .place,
    );
    final hashtag = MentionModel(displayText: 'travel', type: .hashtag);
    final user = MentionModel(id: 'user-1', displayText: 'Mina', type: .user);

    await tester.pumpWidget(
      _TestApp(
        child: DescriptionTextField(
          controller: controller,
          focusNode: focusNode,
          withDelay: false,
          initialMentions: [place, hashtag, user],
          hintText: 'Description',
          overlayBuilder: (_) => const SizedBox.shrink(),
          onMention: (_, _) async {},
        ),
      ),
    );

    expect(controller.getText, description);
    expect(controller.mentions, [hashtag, user, place]);
    expect(_highlightedLabels(tester, controller), [
      '#travel',
      '@Mina',
      '@Angkor Wat',
    ]);
  });

  testWidgets('duplicate initial mentions keep their metadata and text', (
    tester,
  ) async {
    const description = '@Mina met @Mina';
    final controller = MentionTagTextEditingController()..setText = description;
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    final user = MentionModel(id: 'user-1', displayText: 'Mina', type: .user);

    await tester.pumpWidget(
      _TestApp(
        child: DescriptionTextField(
          controller: controller,
          focusNode: focusNode,
          withDelay: false,
          initialMentions: [user],
          hintText: 'Description',
          overlayBuilder: (_) => const SizedBox.shrink(),
          onMention: (_, _) async {},
        ),
      ),
    );

    expect(controller.getText, description);
    expect(controller.mentions, [user, user]);
    expect(_highlightedLabels(tester, controller), ['@Mina', '@Mina']);
  });
}

List<String?> _highlightedLabels(
  WidgetTester tester,
  MentionTagTextEditingController controller,
) {
  final context = tester.element(find.byType(EditableText));
  final textSpan = controller.buildTextSpan(
    context: context,
    style: const TextStyle(),
    withComposing: true,
  );

  return textSpan.children!
      .whereType<WidgetSpan>()
      .map((span) => (span.child as Text).data)
      .toList();
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Builder(
        builder: (context) {
          AppSize.init(context);
          return Scaffold(body: child);
        },
      ),
    );
  }
}
