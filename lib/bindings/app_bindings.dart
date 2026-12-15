import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/income_controller.dart';
import '../controllers/expense_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthController(), permanent: true);
    Get.put(IncomeController(), permanent: true);
    Get.put(ExpenseController(), permanent: true);
  }
}