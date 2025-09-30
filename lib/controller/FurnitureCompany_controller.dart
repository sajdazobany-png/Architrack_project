import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class FurnitureCompany {
  final String name;
  final String image;
  final double rating;
  final String description;
  final String phone;
  final String website;

  FurnitureCompany({
    required this.name,
    required this.image,
    required this.rating,
    required this.description,
    required this.phone,
    required this.website,
  });
}

class FurnitureController extends GetxController {
  var furnitureCompanies = <FurnitureCompany>[
    FurnitureCompany(
      name: 'IKEA',
      image: 'assets/athath1.jpg',
      rating: 4.5,
      description: 'تصاميم عصرية وجودة عالية تناسب جميع الأذواق.',
      phone: '+966123456789',
      website: 'https://modernfurniture.sa',
    ),
    FurnitureCompany(
      name: 'BOCA',
      image: 'assets/athath2.jpg',
      rating: 4.0,
      description: 'أثاث مريح وعصري مع خدمة ما بعد البيع ممتازة.',
      phone: '+966987654321',
      website: 'https://comfortfurniture.sa',
    ),
    FurnitureCompany(
      name: 'HERMAN',
      image:'assets/athath3.jpg',
      rating: 4.0,
      description: 'شركة ناشئة وجودة عالية',
      phone: '+966987654321',
      website: 'https://comfortfurniture.sa',
    ),
    FurnitureCompany(
      name: 'ARMANI',
      image: 'assets/athath4.jpg',
      rating: 4.0,
      description: 'أثاث مريح وعصري مع خدمة ما بعد البيع ممتازة.',
      phone: '+966987654321',
      website: 'https://comfortfurniture.sa',
    ),
  ].obs;


  void callCompany(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      Get.snackbar('خطأ', 'تعذر إجراء الاتصال');
    }
  }

  void openWebsite(String url) async {
    final Uri webUri = Uri.parse(url);
    if (await canLaunchUrl(webUri)) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('خطأ', 'تعذر فتح الموقع');
    }
  }
}
