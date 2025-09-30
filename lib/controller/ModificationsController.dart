import 'package:architrack/model/subtype_model.dart';
import 'package:get/get.dart';


class ModificationsController extends GetxController {
 
  var modifications = <Modification>[].obs;


  void sendModification(String phaseId, String content) {
    if (content.trim().isEmpty) return;

    final modification = Modification(
      phaseId: phaseId,
      content: content.trim(),
      date: DateTime.now(),
    );
    modifications.add(modification);
  }


  List<Modification> getModificationsByPhase(String phaseId) {
    return modifications.where((m) => m.phaseId == phaseId).toList();
  }
}
