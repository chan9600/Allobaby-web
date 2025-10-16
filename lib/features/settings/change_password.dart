import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  bool? _canCreatePassword;
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _checkPasswordExist();
  }

  Future<void> _checkPasswordExist() async {
    setState(() {
      _loading = true;
    });
    try {
      final resp = await Userapi.checkUserPasswordExists();
      print(resp.item);

      setState(() {
        _canCreatePassword = resp.item["can_create"] == true;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _canCreatePassword = false;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final newPassword = _newPasswordController.text;
      final confirmPassword = _confirmPasswordController.text;
      
      if (newPassword != confirmPassword) {
        setState(() {
          _errorMessage = "New password and confirmation don't match".tr;
        });
        return;
      }
      
      // Clear any previous error
      setState(() {
        _errorMessage = null;
      });

      final req = await Userapi.resetPassword(_currentPasswordController.text, newPassword);

      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
          content: Text(req.detail.tr),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    
    final isCreate = _canCreatePassword == true;
    return Skeletonizer(
      enabled: _loading,
      child: Container(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(8.0),
                    margin: const EdgeInsets.only(bottom: 16.0),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      _errorMessage!.tr,
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),
                if (!isCreate)
                  TextFormField(
                    controller: _currentPasswordController,
                    decoration: InputDecoration(
                      labelText: 'Password / MPIN'.tr,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureCurrentPassword ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureCurrentPassword = !_obscureCurrentPassword;
                          });
                        },
                      )
                    ),
                    obscureText: _obscureCurrentPassword,
                    validator: (value) {
                      if (!isCreate && (value == null || value.isEmpty)) {
                        return 'Please enter your current password'.tr;
                      }
                      return null;
                    },
                  ),
                if (!isCreate) const SizedBox(height: 16.0),
                TextFormField(
                  controller: _newPasswordController,
                  decoration: InputDecoration(
                    labelText: 'Create Password / MPIN'.tr,
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureNewPassword = !_obscureNewPassword;
                        });
                      },
                    ),
                  ),
                  obscureText: _obscureNewPassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return isCreate ? 'Please create a password'.tr : 'Please enter a new password'.tr;
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _confirmPasswordController,
                  decoration: InputDecoration(
                    labelText: 'Confirm Password / MPIN'.tr,
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                    ),
                  ),
                  obscureText: _obscureConfirmPassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return isCreate ? 'Please confirm your password'.tr : 'Please confirm your new password'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24.0),
                ElevatedButton(
                  onPressed: _submitForm,
                  child: Text(
                    isCreate ? 'Create Password / MPIN'.tr : 'Change Password'.tr,
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}