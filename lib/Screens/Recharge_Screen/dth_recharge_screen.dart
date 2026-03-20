import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import '../../constants/app_cache.dart';
import '../../models/recharge_model.dart';
import '../../models/user_model.dart'; // Assuming this is the correct path for OperatorModel
import '../../providers/loginProvider.dart';
import '../../routing/app_pages.dart';
import '../../theme/app_theme.dart';
import '../../widgets/button.dart';

class DthRechargeScreen extends StatefulWidget {
  const DthRechargeScreen({super.key});

  @override
  State<DthRechargeScreen> createState() => _DthRechargeScreenState();
}

// class _DthRechargeScreenState extends State<DthRechargeScreen> {
//   OperatorModel? operator;
//
//   @override
//   void initState() {
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       var provider = context.read<ProviderScreen>();
//       await provider.getRechargeOperator();
//       if (provider.operatorModel.isNotEmpty) {
//         setState(() {
//           operator = provider.operatorModel.first;
//         });
//       }
//     });
//     super.initState();
//   }
//
//   bool isLoading = false;
//   String amount = '';
//   String number = '';
//
//   final formKey = GlobalKey<FormState>();
//
//   @override
//   Widget build(BuildContext context) {
//     var provider = Provider.of<ProviderScreen>(context);
//     if (provider.operatorModel.isEmpty) {
//       return Scaffold(
//         appBar: AppBar(
//           title: const Text('Recharge your DTH'),
//         ),
//         body: const Center(
//           child: CircularProgressIndicator(),
//         ),
//       );
//     }
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Recharge your DTH'),
//       ),
//       body: SingleChildScrollView(
//         padding: AppTheme.screenPadding,
//         child: Form(
//           key: formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               Card(
//                 elevation: 1,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     children: [
//                       _buildDropdownField(
//                         label: 'Operator',
//                         value: operator!.operatorName,
//                         items: provider.operatorModel.map((e) => e.operatorName).toList(),
//                         onChanged: (val) {
//                           setState(() {
//                             operator = provider.operatorModel.firstWhere(
//                                   (e) => e.operatorName == val,
//                             );
//                           });
//                         },
//                       ),
//                       const SizedBox(height: 16),
//                       _buildTextField(
//                         label: 'Enter DTH No.',
//                         value: number,
//                         keyboardType: TextInputType.number,
//                         maxLength: 10,
//                         onChanged: (val) {
//                           setState(() {
//                             number = val;
//                           });
//                         },
//                         validator: (val) {
//                           if (val == null || val.length != 10) {
//                             return 'Enter a valid 10-digit number';
//                           }
//                           return null;
//                         },
//                       ),
//                       const SizedBox(height: 16),
//                       _buildTextField(
//                         label: 'Enter Amount',
//                         value: amount,
//                         keyboardType: TextInputType.number,
//                         maxLength: 10,
//                         onChanged: (val) {
//                           setState(() {
//                             amount = val;
//                           });
//                         },
//                         validator: (val) {
//                           if (val == null || double.tryParse(val) == null) {
//                             return 'Enter a valid amount';
//                           }
//                           return null;
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               AppTheme.verticalSpacing(mul: 2),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 50),
//                 child: CustomElevatedBtn(
//                   isBigSize: true,
//                   onPressed: isLoading
//                       ? null
//                       : () async {
//                     if (!formKey.currentState!.validate()) return;
//                     setState(() {
//                       isLoading = true;
//                     });
//
//                     // FIX: Pass the operator code directly from the state variable.
//                     var res = await provider.dthRecharge(
//                       number: number,
//                       amount: amount,
//                       operator: operator!.operatorCode.toString(),
//                     );
//
//                     setState(() {
//                       isLoading = false;
//                     });
//
//                     bool isSuccess = res['success'] == true;
//                     String message = res['message'] ?? 'Something went wrong.';
//
//                     showDialog(
//                       context: context,
//                       builder: (context) => Dialog(
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(20)),
//                         child: Container(
//                           constraints: const BoxConstraints(
//                             maxHeight: 260,
//                           ),
//                           padding: const EdgeInsets.all(16),
//                           child: Column(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               CircleAvatar(
//                                 radius: 30,
//                                 backgroundColor: isSuccess
//                                     ? Colors.green.shade100
//                                     : Colors.red.shade100,
//                                 child: Icon(
//                                   isSuccess ? Icons.check_circle : Icons.error,
//                                   color: isSuccess ? Colors.green : Colors.red,
//                                   size: 40,
//                                 ),
//                               ),
//                               const SizedBox(height: 10),
//                               Text(
//                                 isSuccess ? 'Recharge Successful' : 'Recharge Failed',
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                   color: isSuccess ? Colors.green : Colors.red,
//                                 ),
//                               ),
//                               const SizedBox(height: 10),
//                               Text(
//                                 message,
//                                 textAlign: TextAlign.center,
//                               ),
//                               const SizedBox(height: 20),
//                               TextButton(
//                                 onPressed: () => Navigator.pop(context),
//                                 child: const Text(
//                                   'OK',
//                                   style: TextStyle(
//                                     fontSize: 14,
//                                     color: Colors.blueAccent,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                   text: isLoading ? 'Please Wait...' : 'Proceed to Recharge',
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ... (Your helper methods `_buildDropdownField` and `_buildTextField` are fine as is)
//   Widget _buildDropdownField({
//     required String label,
//     required String value,
//     required List<String> items,
//     required void Function(String?) onChanged,
//   }) {
//     return DropdownButtonFormField<String>(
//       decoration: InputDecoration(
//         labelText: label,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//       ),
//       value: value,
//       items: items
//           .map((item) => DropdownMenuItem(value: item, child: Text(item)))
//           .toList(),
//       onChanged: onChanged,
//       style: const TextStyle(
//         color: Colors.black,
//         fontWeight: FontWeight.normal,
//       ),
//     );
//   }
//
//   Widget _buildTextField({
//     required String label,
//     String? hint,
//     required String value,
//     required TextInputType keyboardType,
//     required int maxLength, // maxLength को फ़ंक्शन में जोड़ें
//     required Function(String) onChanged,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       initialValue: value,
//       decoration: InputDecoration(
//         labelText: label,
//         counterText: '', // इससे 1/10 जैसा टेक्स्ट हट जाएगा
//         labelStyle: TextStyle(fontWeight: FontWeight.normal),
//         hintText: hint,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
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
//       maxLength: maxLength, // यहां maxLength को पास करें
//       onChanged: onChanged,
//       validator: validator,
//       style: TextStyle(
//         color: Colors.black,
//         fontWeight: FontWeight.normal,
//       ),
//     );
//   }
// }

// class _DthRechargeScreenState extends State<DthRechargeScreen> {
//   OperatorModel? operator;

//   @override
//   void initState() {
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       var provider = context.read<ProviderScreen>();
//       await provider.getRechargeOperator();
//       if (provider.operatorModel.isNotEmpty) {
//         setState(() {
//           operator = provider.operatorModel.first;
//         });
//       }
//     });
//     super.initState();
//   }

//   bool isLoading = false;
//   String amount = '';
//   String number = '';

//   final formKey = GlobalKey<FormState>();

//   @override
//   Widget build(BuildContext context) {
//     var provider = Provider.of<ProviderScreen>(context);
//     if (provider.operatorModel.isEmpty) {
//       return Scaffold(
//         appBar: AppBar(
//           title: const Text('Recharge your DTH'),
//         ),
//         body: const Center(
//           child: CircularProgressIndicator(),
//         ),
//       );
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Recharge your DTH'),
//       ),
//       body: SingleChildScrollView(
//         padding: AppTheme.screenPadding,
//         child: Form(
//           key: formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               Card(
//                 elevation: 1,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     children: [
//                       _buildDropdownField(
//                         label: 'Operator',
//                         value: operator!.operatorName,
//                         items: provider.operatorModel.map((e) => e.operatorName).toList(),
//                         onChanged: (val) {
//                           setState(() {
//                             operator = provider.operatorModel.firstWhere(
//                                   (e) => e.operatorName == val,
//                             );
//                           });
//                         },
//                       ),
//                       const SizedBox(height: 16),
//                       _buildTextField(
//                         label: 'Enter DTH No.',
//                         value: number,
//                         keyboardType: TextInputType.number,
//                         maxLength: 10,
//                         onChanged: (val) {
//                           setState(() {
//                             number = val;
//                           });
//                         },
//                         validator: (val) {
//                           if (val == null || val.length != 10) {
//                             return 'Enter a valid 10-digit number';
//                           }
//                           return null;
//                         },
//                       ),
//                       const SizedBox(height: 16),
//                       _buildTextField(
//                         label: 'Enter Amount',
//                         value: amount,
//                         keyboardType: TextInputType.number,
//                         maxLength: 10,
//                         onChanged: (val) {
//                           setState(() {
//                             amount = val;
//                           });
//                         },
//                         validator: (val) {
//                           if (val == null || double.tryParse(val) == null) {
//                             return 'Enter a valid amount';
//                           }
//                           return null;
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               AppTheme.verticalSpacing(mul: 2),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 50),
//                 child: CustomElevatedBtn(
//                   isBigSize: true,
//                   onPressed: isLoading
//                       ? null
//                       : () {
//                     // Step 1: Validate the form.
//                     if (!formKey.currentState!.validate()) return;

//                     // Step 2: Navigate to the MPIN verification screen.
//                     context.push(
//                       AppPages.mpinVerification,
//                       extra: {
//                         'mobile': number, // Use 'mobile' as the key for consistency with the other screen
//                         'amount': amount,
//                         'operatorCode': operator!.operatorCode.toString(),
//                       },
//                     );
//                   },
//                   text: 'Proceed to Recharge',
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDropdownField({
//     required String label,
//     required String value,
//     required List<String> items,
//     required void Function(String?) onChanged,
//   }) {
//     return DropdownButtonFormField<String>(
//       decoration: InputDecoration(
//         labelText: label,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//       ),
//       value: value,
//       items: items
//           .map((item) => DropdownMenuItem(value: item, child: Text(item)))
//           .toList(),
//       onChanged: onChanged,
//       style: const TextStyle(
//         color: Colors.black,
//         fontWeight: FontWeight.normal,
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required String label,
//     String? hint,
//     required String value,
//     required TextInputType keyboardType,
//     required int maxLength,
//     required Function(String) onChanged,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       initialValue: value,
//       decoration: InputDecoration(
//         labelText: label,
//         counterText: '',
//         labelStyle: const TextStyle(fontWeight: FontWeight.normal),
//         hintText: hint,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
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
//       maxLength: maxLength,
//       onChanged: onChanged,
//       validator: validator,
//       style: const TextStyle(
//         color: Colors.black,
//         fontWeight: FontWeight.normal,
//       ),
//     );
//   }
// }

// class MpinVerificationScreenDth extends StatefulWidget {
//   final String number;
//   final String amount;
//   final String operatorCode;

//   const MpinVerificationScreenDth({
//     super.key,
//     required this.number,
//     required this.amount,
//     required this.operatorCode,
//   });

//   @override
//   State<MpinVerificationScreenDth> createState() => _MpinVerificationScreenDthState();
// }

// class _MpinVerificationScreenDthState extends State<MpinVerificationScreenDth> {
//   final _mpinController = TextEditingController();
//   bool _isLoading = false;

//   @override
//   void dispose() {
//     _mpinController.dispose();
//     super.dispose();
//   }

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

//   Future<void> _verifyMpinAndRecharge() async {
//     final enteredMpin = _mpinController.text;
//     if (enteredMpin.length != 4) {
//       _showErrorDialog("Please enter a 4-digit MPIN.");
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final appCache = AppCache();
//       final String? savedMpin = await appCache.getLoginPin();

//       if (mounted) {
//         if (enteredMpin == savedMpin) {
//           await _performRecharge();
//         } else {
//           _showErrorDialog("Incorrect MPIN. Please try again.");
//           setState(() {
//             _isLoading = false;
//           });
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         _showErrorDialog("An error occurred during verification: $e");
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> _performRecharge() async {
//     final provider = Provider.of<ProviderScreen>(context, listen: false);

//     // This is the key change: calling the DTH specific recharge function.
//     final response = await provider.dthRecharge(
//       number: widget.number,
//       amount: widget.amount,
//       operator: widget.operatorCode,
//     );

//     if (!mounted) return;

//     setState(() {
//       _isLoading = false;
//     });

//     final bool isSuccess = response['success'] ?? false;

//     if (isSuccess) {
//       final RechargeResponse rechargeData = response['data'] as RechargeResponse;
//       context.go(AppPages.rechargesuccessscreen, extra: rechargeData);
//     } else {
//       final String message = response['message'] ?? 'Something went wrong';
//       _showErrorDialog(message);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final defaultPinTheme = PinTheme(
//       width: 50,
//       height: 50,
//       textStyle: const TextStyle(
//         fontSize: 24,
//         color: Color.fromRGBO(30, 60, 87, 1),
//         fontWeight: FontWeight.w600,
//       ),
//       decoration: BoxDecoration(
//         color: const Color.fromRGBO(240, 240, 240, 1),
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: Colors.transparent),
//       ),
//     );

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Confirm DTH Payment'),
//         centerTitle: true,
//         backgroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 24.0),
//           child: Container(
//             padding: const EdgeInsets.all(24.0),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(15),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.2),
//                   spreadRadius: 2,
//                   blurRadius: 5,
//                   offset: const Offset(0, 3),
//                 ),
//               ],
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const Text(
//                   "Enter your MPIN to authorize this transaction",
//                   textAlign: TextAlign.center,
//                   style: TextStyle(fontSize: 16, color: Colors.grey),
//                 ),
//                 const SizedBox(height: 32),
//                 Pinput(
//                   controller: _mpinController,
//                   length: 4,
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   defaultPinTheme: defaultPinTheme,
//                   focusedPinTheme: defaultPinTheme.copyWith(
//                     decoration: defaultPinTheme.decoration!.copyWith(
//                       border: Border.all(color: const Color(0xFFA05FF0)),
//                     ),
//                   ),
//                   submittedPinTheme: defaultPinTheme.copyWith(
//                     decoration: defaultPinTheme.decoration!.copyWith(
//                       color: const Color.fromRGBO(234, 239, 243, 1),
//                     ),
//                   ),
//                   errorPinTheme: defaultPinTheme.copyWith(
//                     decoration: defaultPinTheme.decoration!.copyWith(
//                       border: Border.all(color: Colors.red),
//                     ),
//                   ),
//                   onCompleted: (pin) {
//                     _verifyMpinAndRecharge();
//                   },
//                 ),
//                 const SizedBox(height: 48),
//                 _isLoading
//                     ? const Center(child: CircularProgressIndicator())
//                     : Container(
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFFA05FF0), Color(0xFF6A40F0)],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: BorderRadius.circular(15.0),
//                   ),
//                   child: ElevatedButton(
//                     onPressed: _verifyMpinAndRecharge,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.transparent,
//                       shadowColor: Colors.transparent,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(15),
//                       ),
//                       padding: const EdgeInsets.symmetric(vertical: 10),
//                       foregroundColor: Colors.white,
//                     ),
//                     child: const Text(
//                       'Confirm & Pay',
//                       style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

class _DthRechargeScreenState extends State<DthRechargeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: AppBar(
        title: const Text(
          'DTH Recharge',
          style: TextStyle(color: Colors.white),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF8E2DE2), // ऊपर का हल्का बैंगनी
                Color(0xFF4A00E0), // नीचे का गहरा बैंगनी
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // कॉलम के बच्चों को सेंटर में लाएं
          children: [
            Image.asset(
              'assets/comingsoon.png', // आपकी "no data found" इमेज
              height: 350, // इमेज की ऊंचाई
              width: 350, // इमेज की चौड़ाई
              fit: BoxFit.contain, // इमेज को कंटेनर में फिट करें
            ),
            const SizedBox(height: 16), // इमेज और टेक्स्ट के बीच स्पेस

          ],
        ),
      ),
    );
  }
}