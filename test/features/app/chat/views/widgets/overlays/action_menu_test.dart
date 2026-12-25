import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/views/widgets/overlays/action_menu.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/locale/app_translation.dart';

void main() {
  testWidgets('save action is shown directly below copy', (tester) async {
    var saved = false;
    var edited = false;
    var selected = false;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return ActionMenu(
                onEdit: () => edited = true,
                onSelect: () => selected = true,
                onCopy: () {},
                onSave: () => saved = true,
                saveTitle: 'Save image',
              );
            },
          ),
        ),
      ),
    );

    final copyPosition = tester.getTopLeft(find.text('Copy'));
    final savePosition = tester.getTopLeft(find.text('Save image'));
    final forwardPosition = tester.getTopLeft(find.text('Forward'));

    expect(copyPosition.dy, lessThan(savePosition.dy));
    expect(savePosition.dy, lessThan(forwardPosition.dy));

    await tester.tap(find.text('Select'));
    expect(selected, isTrue);

    await tester.tap(find.text('Edit'));
    expect(edited, isTrue);

    await tester.tap(find.text('Save image'));
    expect(saved, isTrue);
  });
}
