
import 'package:get/get.dart';

class BuildingDetailsController extends GetxController {
  var editMode = true.obs; // true = تعديل، false = عرض فقط

  var ceilingHeightType = 'عادي'.obs;
  var customHeight = ''.obs;

  var roomCounts = <String, RxInt>{
    'غرفة نوم': 3.obs,
    'دورة مياه': 3.obs,
    'صالة': 2.obs,
    'مطبخ': 1.obs,
  };

  var selectedRooms = <String, RxBool>{
    'مجلس رجال': false.obs,
    'مجلس نساء': false.obs,
    'غرفة ألعاب': false.obs,
    'غرفة سينما': false.obs,
    'غرفة غسيل': false.obs,
    'غرفة خادمة': false.obs,
    'كاميرات مراقبة': false.obs,
    'نظام صوتي داخلي': false.obs,
    'تدفئة': false.obs,
  };

  void increment(String key) {
    if (editMode.value) {
      roomCounts[key]?.value++;
    }
  }

  void decrement(String key) {
    if (editMode.value && roomCounts[key]!.value > 0) {
      roomCounts[key]?.value--;
    }
  }

  void toggleRoom(String key) {
    if (editMode.value) {
      selectedRooms[key]?.toggle();
    }
  }
}
