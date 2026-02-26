import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/auth_controller.dart';
import 'settings_sheet.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final _formKey  = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _obscure  = true.obs;

  @override
  Widget build(BuildContext context) {
    final auth   = Get.find<AuthController>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF151929) : const Color(0xFF1A237E);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              children: [
                Container(
                  width: 90, height: 90,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E2130) : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 16, offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: Icon(Icons.local_pharmacy_rounded,
                      size: 54, color: scheme.primary),
                ),
                const SizedBox(height: 16),
                Text('app_title'.tr,
                    style: const TextStyle(
                      fontSize: 32, fontWeight: FontWeight.w800,
                      color: Colors.white, letterSpacing: 1,
                    )),
                Text('app_subtitle'.tr,
                    style: const TextStyle(color: Colors.white60, fontSize: 13)),
                const SizedBox(height: 32),

                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Text('login_heading'.tr,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: scheme.primary,
                                  )),
                              Tooltip(
                                message: 'settings'.tr,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => showSettingsSheet(context),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: scheme.primary
                                          .withOpacity(0.08),
                                      borderRadius:
                                      BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                        Icons.settings_outlined,
                                        size: 22,
                                        color: scheme.primary),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          TextFormField(
                            controller: _userCtrl,
                            textInputAction: TextInputAction.next,
                            decoration: _deco(
                              'username'.tr,
                              Icons.person_outline_rounded,
                              context,
                            ),
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'enter_username'.tr
                                : null,
                          ),
                          const SizedBox(height: 14),

                          Obx(() => TextFormField(
                            controller: _passCtrl,
                            obscureText: _obscure.value,
                            textInputAction: TextInputAction.done,
                            decoration: _deco(
                              'password'.tr,
                              Icons.lock_outline_rounded,
                              context,
                              suffix: IconButton(
                                icon: Icon(
                                  _obscure.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20, color: Colors.grey,
                                ),
                                onPressed: () =>
                                _obscure.value = !_obscure.value,
                              ),
                            ),
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'enter_password'.tr
                                : null,
                          )),
                          const SizedBox(height: 6),
                          Center(
                            child: Text('demo_hint'.tr,
                                style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 11)),
                          ),
                          const SizedBox(height: 22),

                          SizedBox(
                            width: double.infinity, height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: scheme.primary,
                                foregroundColor: Colors.white,
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  final ok = auth.login(
                                      _userCtrl.text, _passCtrl.text);
                                  if (ok) {
                                    Get.offAllNamed('/sales');
                                  } else {
                                    Get.snackbar(
                                      'wrong_credentials'.tr,
                                      'wrong_cred_body'.tr,
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.red.shade700,
                                      colorText: Colors.white,
                                      icon: const Icon(Icons.error_outline,
                                          color: Colors.white),
                                    );
                                  }
                                }
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.login_rounded, size: 20),
                                  const SizedBox(width: 8),
                                  Text('sign_in'.tr,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1,
                                      )),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

      ),
    );

  }

  InputDecoration _deco(String label, IconData icon, BuildContext context,
      {Widget? suffix}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      suffixIcon: suffix,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary, width: 2),
      ),
      filled: true,
      fillColor: isDark ? const Color(0xFF252840) : Colors.grey.shade50,
      contentPadding:
      const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
    );
  }
}
