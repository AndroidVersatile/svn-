import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

import '../../constants/app_cache.dart';
import '../../models/recharge_model.dart';
import '../../models/user_model.dart';

import '../../providers/loginProvider.dart';
import '../../routing/app_pages.dart';
import '../../theme/app_theme.dart';
import '../../widgets/button.dart';


class RechargeDetailScreenSecond extends StatefulWidget {
  final OperatorModel operator;
  final String circle;
  final String mobile;
  final String amount;

  const RechargeDetailScreenSecond({
    required this.operator,
    required this.circle,
    required this.mobile,
    required this.amount,
    super.key,
  });

  @override
  State<RechargeDetailScreenSecond> createState() =>
      _RechargeDetailScreenSecondState();
}

// class _RechargeDetailScreenSecondState
//     extends State<RechargeDetailScreenSecond> {
//   final formKey = GlobalKey<FormState>();
//   bool isLoading = false;
//
//   late TextEditingController _amountController;
//
//   @override
//   void initState() {
//     super.initState();
//     _amountController = TextEditingController(text: widget.amount);
//   }
//
//   @override
//   void dispose() {
//     _amountController.dispose();
//     super.dispose();
//   }
//
//   Widget _buildTextField({
//     required String label,
//     String? hint,
//     required String value,
//     required TextInputType keyboardType,
//     required int maxLength,
//     required Function(String) onChanged,
//     String? Function(String?)? validator,
//     bool enabled = true,
//     bool readOnly = false,
//     TextEditingController? controller,
//   }) {
//     return TextFormField(
//       controller: controller,
//       initialValue: controller == null ? value : null,
//       enabled: enabled,
//       readOnly: readOnly,
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: const TextStyle(color: Colors.grey),
//         hintText: hint,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//       ),
//       keyboardType: keyboardType,
//       onChanged: onChanged,
//       validator: validator,
//       style: const TextStyle(color: Colors.grey),
//       maxLength: maxLength,
//     );
//   }
//
//   void _showErrorDialog(String message) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text("Error"),
//         content: Text(message),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(),
//             child: const Text("OK"),
//           )
//         ],
//       ),
//     );
//   }
//
//   Widget _buildRechargeButton(ProviderScreen provider, String operatorCode) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//       child: Container(
//         width: double.infinity,
//         decoration: BoxDecoration(
//           gradient: const LinearGradient(
//             colors: [Color(0xFFA05FF0), Color(0xFF6A40F0)],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           borderRadius: BorderRadius.circular(15.0),
//         ),
//         child: ElevatedButton(
//           onPressed: isLoading
//               ? null
//               : () async {
//             if (_amountController.text.isEmpty) {
//               _showErrorDialog("Please enter an amount");
//               return;
//             }
//
//             setState(() => isLoading = true);
//
//             final response = await provider.prepaidRecharge(
//               number: widget.mobile,
//               amount: _amountController.text,
//               operator: operatorCode,
//             );
//
//             if (!mounted) return;
//             setState(() => isLoading = false);
//
//             final bool isSuccess = response['success'] ?? false;
//
//             if (isSuccess) {
//               // Cast directly
//               final RechargeResponse rechargeData = response['data'] as RechargeResponse;
//
//               context.go(AppPages.rechargesuccessscreen, extra: rechargeData);
//             } else {
//               final String message =
//                   response['message'] ?? 'Something went wrong';
//               _showErrorDialog(message);
//             }
//           },
//
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Colors.transparent,
//             shadowColor: Colors.transparent,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(15.0),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 14),
//           ),
//           child: isLoading
//               ? const SizedBox(
//             height: 20,
//             width: 20,
//             child: CircularProgressIndicator(
//               strokeWidth: 2,
//               valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//             ),
//           )
//               : const Text(
//             'Confirm & Pay',
//             style: TextStyle(
//               color: Colors.white,
//               fontWeight: FontWeight.bold,
//               fontSize: 16,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<ProviderScreen>(context, listen: false);
//     final cashback = provider.cashback;
//
//     return Scaffold(
//       resizeToAvoidBottomInset: false,
//       appBar: AppBar(title: const Text('Recharge')),
//       body: SingleChildScrollView(
//         child: Container(
//           margin: AppTheme.screenPadding,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.grey.withOpacity(0.2),
//                 spreadRadius: 2,
//                 blurRadius: 5,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Form(
//             key: formKey,
//             child: Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   _buildTextField(
//                     label: 'Operator',
//                     value: widget.operator.operatorName,
//                     enabled: false,
//                     readOnly: true,
//                     keyboardType: TextInputType.text,
//                     maxLength: 50,
//                     onChanged: (_) {},
//                   ),
//                   AppTheme.verticalSpacing(),
//                   _buildTextField(
//                     label: 'Circle',
//                     value: widget.circle,
//                     enabled: false,
//                     readOnly: true,
//                     keyboardType: TextInputType.text,
//                     maxLength: 50,
//                     onChanged: (_) {},
//                   ),
//                   AppTheme.verticalSpacing(),
//                   _buildTextField(
//                     label: 'Mobile No.',
//                     value: widget.mobile,
//                     keyboardType: TextInputType.phone,
//                     maxLength: 15,
//                     onChanged: (_) {},
//                     enabled: true,
//                     readOnly: true,
//                     validator: (val) =>
//                     val == null || val.isEmpty ? 'Enter valid number' : null,
//                   ),
//                   AppTheme.verticalSpacing(),
//                   _buildTextField(
//                     label: 'Amount',
//                     controller: _amountController,
//                     value: '',
//                     keyboardType: TextInputType.number,
//                     maxLength: 10,
//                     onChanged: (_) {},
//                     enabled: true,
//                     readOnly: false,
//                     validator: (val) =>
//                     val == null || val.isEmpty ? 'Enter valid amount' : null,
//                   ),
//                   AppTheme.verticalSpacing(mul: 2),
//
//                   _buildRechargeButton(provider, widget.operator.operatorCode.toString()),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
// The new _RechargeDetailScreenSecondState class
class _RechargeDetailScreenSecondState
    extends State<RechargeDetailScreenSecond> {
  final formKey = GlobalKey<FormState>();
  bool isLoading = false;

  late TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.amount);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required String label,
    String? hint,
    required String value,
    required TextInputType keyboardType,
    required int maxLength,
    required Function(String) onChanged,
    String? Function(String?)? validator,
    bool enabled = true,
    bool readOnly = false,
    TextEditingController? controller,
  }) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? value : null,
      enabled: enabled,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      keyboardType: keyboardType,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(color: Colors.grey),
      maxLength: maxLength,
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  // New function to handle the recharge process after MPIN verification
  void _handleRecharge(String operatorCode) async {
    setState(() => isLoading = true);

    final provider = Provider.of<ProviderScreen>(context, listen: false);

    final response = await provider.prepaidRecharge(
      number: widget.mobile,
      amount: _amountController.text,
      operator: operatorCode,
    );

    if (!mounted) return;
    setState(() => isLoading = false);

    final bool isSuccess = response['success'] ?? false;

    if (isSuccess) {
      final RechargeResponse rechargeData = response['data'] as RechargeResponse;
      context.go(AppPages.rechargesuccessscreen, extra: rechargeData);
    } else {
      final String message =
          response['message'] ?? 'Something went wrong';
      _showErrorDialog(message);
    }
  }

  // New function to show the MPIN verification dialog
  void _showMpinDialog(String operatorCode) {
    final TextEditingController mpinController = TextEditingController();
    final provider = Provider.of<ProviderScreen>(context, listen: false);

    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dialog from closing on outside tap
      builder: (ctx) => AlertDialog(
        title: const Text('Enter MPIN', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Please enter your 4-digit MPIN to confirm the payment.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: mpinController,
              decoration: InputDecoration(
                labelText: 'MPIN',
                hintText: 'e.g., 5299',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: const Text('Cancel', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () async {
              final appCache = AppCache();
              final String? savedMpin = await appCache.getLoginPin();

              if (mpinController.text.isEmpty) {
                _showErrorDialog("Please enter your MPIN.");
              } else if (mpinController.text == savedMpin) {
                Navigator.of(ctx).pop(); // Close the MPIN dialog
                _handleRecharge(operatorCode); // Proceed with recharge
              } else {
                _showErrorDialog("Incorrect MPIN. Please try again.");
              }
            },
            child: const Text('Verify & Pay'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6A40F0),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // The rest of your build method remains the same, with one change in the button onPressed
// Inside _RechargeDetailScreenSecondState
  Widget _buildRechargeButton(ProviderScreen provider, String operatorCode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFA05FF0), Color(0xFF6A40F0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: ElevatedButton(
          onPressed: isLoading
              ? null
              : () async {
            if (_amountController.text.isEmpty) {
              _showErrorDialog("Please enter an amount");
              return;
            }

            // Navigate to the new full-screen MPIN verification page
            // Pass all necessary data to the new screen
            context.push(
              AppPages.mpinVerification, // You need to add this route
              extra: {
                'mobile': widget.mobile,
                'amount': _amountController.text,
                'operatorCode': operatorCode,
              },
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.0),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: isLoading
              ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
              : const Text(
            'Confirm & Pay',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    // ... (Your build method is unchanged)
    final provider = Provider.of<ProviderScreen>(context, listen: false);
    final cashback = provider.cashback;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: const Text('Recharge')),
      body: SingleChildScrollView(
        child: Container(
          margin: AppTheme.screenPadding,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Form(
            key: formKey,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTextField(
                    label: 'Operator',
                    value: widget.operator.operatorName,
                    enabled: false,
                    readOnly: true,
                    keyboardType: TextInputType.text,
                    maxLength: 50,
                    onChanged: (_) {},
                  ),
                  AppTheme.verticalSpacing(),
                  _buildTextField(
                    label: 'Circle',
                    value: widget.circle,
                    enabled: false,
                    readOnly: true,
                    keyboardType: TextInputType.text,
                    maxLength: 50,
                    onChanged: (_) {},
                  ),
                  AppTheme.verticalSpacing(),
                  _buildTextField(
                    label: 'Mobile No.',
                    value: widget.mobile,
                    keyboardType: TextInputType.phone,
                    maxLength: 15,
                    onChanged: (_) {},
                    enabled: true,
                    readOnly: true,
                    validator: (val) =>
                    val == null || val.isEmpty ? 'Enter valid number' : null,
                  ),
                  AppTheme.verticalSpacing(),
                  _buildTextField(
                    label: 'Amount',
                    controller: _amountController,
                    value: '',
                    keyboardType: TextInputType.number,
                    maxLength: 10,
                    onChanged: (_) {},
                    enabled: true,
                    readOnly: false,
                    validator: (val) =>
                    val == null || val.isEmpty ? 'Enter valid amount' : null,
                  ),
                  AppTheme.verticalSpacing(mul: 2),

                  _buildRechargeButton(provider, widget.operator.operatorCode.toString()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}






class MpinVerificationScreen extends StatefulWidget {
  final String mobile;
  final String amount;
  final String operatorCode;

  const MpinVerificationScreen({
    super.key,
    required this.mobile,
    required this.amount,
    required this.operatorCode,
  });

  @override
  State<MpinVerificationScreen> createState() => _MpinVerificationScreenState();
}

class _MpinVerificationScreenState extends State<MpinVerificationScreen> {
  final _mpinController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _mpinController.dispose();
    super.dispose();
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  Future<void> _verifyMpinAndRecharge() async {
    final enteredMpin = _mpinController.text;
    if (enteredMpin.length != 4) {
      _showErrorDialog("Please enter a 4-digit MPIN.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final appCache = AppCache();
      final String? savedMpin = await appCache.getLoginPin();

      if (mounted) {
        if (enteredMpin == savedMpin) {
          await _performRecharge();
        } else {
          _showErrorDialog("Incorrect MPIN. Please try again.");
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog("An error occurred during verification: $e");
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _performRecharge() async {
    final provider = Provider.of<ProviderScreen>(context, listen: false);

    final response = await provider.prepaidRecharge(
      number: widget.mobile,
      amount: widget.amount,
      operator: widget.operatorCode,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    final bool isSuccess = response['success'] ?? false;

    if (isSuccess) {
      final RechargeResponse rechargeData = response['data'] as RechargeResponse;
      context.go(AppPages.rechargesuccessscreen, extra: rechargeData);
    } else {
      final String message = response['message'] ?? 'Something went wrong';
      _showErrorDialog(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Define the style for the MPIN boxes
    final defaultPinTheme = PinTheme(
      width: 50,
      height: 50,
      textStyle: const TextStyle(
        fontSize: 24,
        color: Color.fromRGBO(30, 60, 87, 1),
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(240, 240, 240, 1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.transparent),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Payment'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min, // Use minimum space
              children: [
                const Text(
                  "Enter your MPIN to authorize this transaction",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 32),
                // Pinput Widget for 4-digit input
                Pinput(
                  controller: _mpinController,
                  length: 4,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: defaultPinTheme.copyWith(
                    decoration: defaultPinTheme.decoration!.copyWith(
                      border: Border.all(color: const Color(0xFFA05FF0)),
                    ),
                  ),
                  submittedPinTheme: defaultPinTheme.copyWith(
                    decoration: defaultPinTheme.decoration!.copyWith(
                      color: const Color.fromRGBO(234, 239, 243, 1),
                    ),
                  ),
                  errorPinTheme: defaultPinTheme.copyWith(
                    decoration: defaultPinTheme.decoration!.copyWith(
                      border: Border.all(color: Colors.red),
                    ),
                  ),
                  onCompleted: (pin) {
                    _verifyMpinAndRecharge();
                  },
                ),
                const SizedBox(height: 48),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFA05FF0), Color(0xFF6A40F0)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                  child: ElevatedButton(
                    onPressed: _verifyMpinAndRecharge,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      foregroundColor: Colors.white, // This makes the text color white
                    ),
                    child: const Text(
                      'Confirm & Pay',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
}
