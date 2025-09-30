import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/InternatDetails_controller.dart';

class InternalSpecsPage extends StatelessWidget {
  final InternalSpecsController controller = Get.put(InternalSpecsController());

  InternalSpecsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          'internal specifications'.tr,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.amber.shade600, Colors.amber.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.amber));
        }
        if (controller.categories.isEmpty) {
          return  Center(child: Text('there is no data to display'.tr));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ...controller.categories.asMap().entries.map((categoryEntry) {
                int categoryIndex = categoryEntry.key;
                SpecificationCategory category = categoryEntry.value;

                return _animatedCard(
                  index: categoryIndex,
                  child: _buildCardWithTap(
                    title: category.nameAr,
                    child: Column(
                      children: category.items.asMap().entries.map((entry) {
                        int itemIndex = entry.key;
                        SpecificationItem item = entry.value;

                        return _animatedItem(
                          index: itemIndex,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: _buildDynamicField(item),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              }).toList(),

              const SizedBox(height: 20),
              _buildNextButton(),
            ],
          ),
        );
      }),
    );
  }

  // ======================= Next Button =======================
  Widget _buildNextButton() {
    return TweenAnimationBuilder(
      tween: Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, offset, child) {
        return Transform.translate(
          offset: offset * 50,
          child: Opacity(
            opacity: 1.0 - offset.dy,
            child: child,
          ),
        );
      },
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber[600],
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            elevation: 8,
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
          onPressed: () {
            controller.navigateToPricingPage();
          },
          icon: const Icon(Icons.arrow_forward_ios, size: 20),
          label:  Text('next'.tr, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
    );
  }

  // ======================= Animated Card/Item =======================
  Widget _animatedItem({required Widget child, required int index}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.8, end: 1.0),
      duration: Duration(milliseconds: 400 + index * 100),
      curve: Curves.easeOutBack,
      builder: (context, value, childWidget) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value.clamp(0.0, 1.0),


            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }

  Widget _animatedCard({required Widget child, required int index}) {
    return TweenAnimationBuilder<Offset>(
      tween: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero),
      duration: Duration(milliseconds: 400 + index * 150),
      curve: Curves.easeOutBack,
      builder: (context, offset, childWidget) {
        return Transform.translate(
          offset: offset * 100,
          child: Opacity(opacity: (1 - offset.dy).clamp(0.0, 1.0), child: childWidget),
        );
      },
      child: child,
    );
  }

  // ======================= Card with Tap Effect =======================
  Widget _buildCardWithTap({required String title, required Widget child}) {
    final tapped = false.obs;
    return Obx(() => GestureDetector(
      onTapDown: (_) => tapped.value = true,
      onTapUp: (_) => tapped.value = false,
      onTapCancel: () => tapped.value = false,
      child: AnimatedScale(
        scale: tapped.value ? 0.97 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: _buildCard(title: title, child: child),
      ),
    ));
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 8,
      shadowColor: Colors.grey.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title.isNotEmpty) ...[
              Text(
                title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const Divider(height: 25, thickness: 1.5, color: Colors.grey),
            ],
            child,
          ],
        ),
      ),
    );
  }

  // ======================= Dynamic Field =======================
  Widget _buildDynamicField(SpecificationItem item) {
    switch (item.inputType) {
      case 'dropdown':
        return _buildDynamicDropdown(item);
      case 'text':
        return _buildDynamicTextField(item);
      case 'checkbox':
        return _buildDynamicCheckbox(item);
      default:
        return const SizedBox.shrink();
    }
  }

  // ======================= Dynamic Dropdown =======================
  Widget _buildDynamicDropdown(SpecificationItem item) {
    Rx<ItemData?>? selectedValue = controller.selectedDropdownValues[item.id];
    if (selectedValue == null) return const SizedBox.shrink();

    return Obx(() => DropdownButtonFormField<ItemData>(
      decoration: InputDecoration(
        labelText: item.nameAr,
        labelStyle: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.amber.shade600, width: 2)),
        filled: true,
        fillColor: Colors.amber.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      value: selectedValue.value,
      icon: const Icon(Icons.arrow_drop_down, color: Colors.amber),
      onChanged: (val) => selectedValue.value = val,
      dropdownColor: Colors.amber.shade100,
      items: item.options.map((option) {
        return DropdownMenuItem(
          value: option,
          child: Row(
            children: [
              Icon(option.icon, color: Colors.blueGrey),
              const SizedBox(width: 10),
              Expanded(child: Text(option.label)),
              if (option.price != null)
                Text(
                  '${option.price!.toStringAsFixed(2)} SR',
                  style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold),
                ),
            ],
          ),
        );
      }).toList(),
      hint: item.options.isEmpty
          ?  Text('no options'.tr, style: TextStyle(color: Colors.grey))
          :  Text('choose an option'.tr, style: TextStyle(color: Colors.grey)),
      isExpanded: true,
      menuMaxHeight: Get.height * 0.4,
    ));
  }

  // ======================= Dynamic TextField =======================
  Widget _buildDynamicTextField(SpecificationItem item) {
    return TextFormField(
      controller: item.getController(),
      keyboardType: item.nameAr.contains('عدد') ? TextInputType.number : TextInputType.text,
      style: const TextStyle(fontSize: 16, color: Colors.black87),
      decoration: InputDecoration(
        labelText: item.nameAr,
        labelStyle: const TextStyle(fontWeight: FontWeight.w500),
        prefixIcon: Icon(item.itemIcon, color: Colors.grey.shade900),
        filled: true,
        fillColor: Colors.amber.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.amber.shade600, width: 2)),
        suffixIcon: item.price != null
            ? Padding(
          padding: const EdgeInsets.only(right: 12.0),
          child: Text(
            '${item.price!.toStringAsFixed(2)} SR',
            style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold),
          ),
        )
            : null,
      ),
    );
  }

  // ======================= Dynamic Checkbox =======================
  Widget _buildDynamicCheckbox(SpecificationItem item) {
    return Obx(() {
      bool isOn = item.isChecked.value;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isOn ? Colors.amber.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isOn ? Colors.amber.shade600 : Colors.grey.shade300, width: isOn ? 1.5 : 1.0),
          boxShadow: isOn
              ? [BoxShadow(color: Colors.amber.shade100.withOpacity(0.5), blurRadius: 8, offset: const Offset(0, 4))]
              : [],
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: SwitchListTile(
          title: Row(
            children: [
              Icon(item.itemIcon, color: Colors.grey.shade800, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(item.nameAr, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ),
              if (item.price != null)
                Text(
                  '${item.price!.toStringAsFixed(2)} SR',
                  style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold, fontSize: 14),
                ),
            ],
          ),
          activeColor: Colors.amber.shade600,
          inactiveThumbColor: Colors.grey.shade400,
          inactiveTrackColor: Colors.grey.shade200,
          value: isOn,
          onChanged: (val) => item.isChecked.value = val,
        ),
      );
    });
  }
}
