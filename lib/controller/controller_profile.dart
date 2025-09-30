import 'dart:io';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileController extends GetxController {
  var name = ''.obs;
  var email = ''.obs;
  var phone = ''.obs;
  var city = ''.obs;
  var type = ''.obs;
  var address = ''.obs;
  var profileImage = Rxn<File>();

  var isEditing = false.obs;
  var showProjects = false.obs;
  var deliveredProjects = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    name.value = prefs.getString('user_name') ?? '';
    email.value = prefs.getString('user_email') ?? '';
    phone.value = prefs.getString('user_mobile') ?? '';
    city.value = prefs.getString('user_city') ?? '';
    type.value = prefs.getString('user_type') ?? '';
    address.value = prefs.getString('user_address') ?? '';

    final imagePath = prefs.getString('profile_image');
    if (imagePath != null && imagePath.isNotEmpty) {
      profileImage.value = File(imagePath);
    }

    deliveredProjects.value = prefs.getStringList('delivered_projects') ?? [];
  }

  void toggleEdit() {
    isEditing.value = !isEditing.value;
  }

  Future<void> saveProfile({
    required String newName,
    required String newEmail,
    required String newPhone,
    required String newCity,
    required String newType,
    required String newAddress,
    required File? newImage,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('user_name', newName);
    await prefs.setString('user_email', newEmail);
    await prefs.setString('user_mobile', newPhone);
    await prefs.setString('user_city', newCity);
    await prefs.setString('user_type', newType);
    await prefs.setString('user_address', newAddress);

    if (newImage != null) {
      await prefs.setString('profile_image', newImage.path);
      profileImage.value = newImage;
    }

    name.value = newName;
    email.value = newEmail;
    phone.value = newPhone;
    city.value = newCity;
    type.value = newType;
    address.value = newAddress;

    isEditing.value = false;
  }

  void setProfileImage(File image) async {
    profileImage.value = image;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image', image.path);
  }
}
