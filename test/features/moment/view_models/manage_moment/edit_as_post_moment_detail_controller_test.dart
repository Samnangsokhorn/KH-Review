import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/moment/models/moment_model.dart';
import 'package:travel_project/features/moment/view_models/manage_moment/description_controller.dart';
import 'package:travel_project/features/moment/view_models/manage_moment/edit_as_post_moment_detail_controller.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.routing.args = {
      'momentModel': MomentModel(
        momentID: 'moment-1',
        description: '@Mina edited description',
      ),
    };
  });

  tearDown(Get.reset);

  test('closing Edit Post removes only its description controller', () {
    final editController = Get.put(EditAsPostMomentDetailController());
    final editTag = editController.descriptionControllerTag;

    expect(Get.isRegistered<DescriptionController>(tag: editTag), isTrue);
    expect(
      editController.descriptionController.descriptionCtl.getText,
      '@Mina edited description',
    );

    final createController = Get.put(DescriptionController());
    createController.descriptionCtl.setText = 'New post draft';

    Get.delete<EditAsPostMomentDetailController>();

    expect(Get.isRegistered<DescriptionController>(tag: editTag), isFalse);
    expect(Get.isRegistered<DescriptionController>(), isTrue);
    expect(createController.descriptionCtl.getText, 'New post draft');
  });
}
