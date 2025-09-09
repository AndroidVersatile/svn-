import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

import '../constants/app_cache.dart';
import '../providers/loginProvider.dart';
import '../routing/app_pages.dart';



// class _FundTransferScreenState extends State<FundTransferScreen> {
//   final TextEditingController _idNoController = TextEditingController();
//   final TextEditingController _amountController = TextEditingController();
//   final TextEditingController _remarkController = TextEditingController();
//   final ProviderScreen _fundTransferProvider = ProviderScreen();
//   // UI state variables
//   bool _isLoading = false;
//   bool _isIdValidating = false;
//   bool _isIdValid = false;
//   String? _validatedMemName;
//   String? _validatedTransferLimit;
//   String? _validationMessage;
//   Timer? _debounce;
//
//   @override
//   void initState() {
//     super.initState();
//     // Add a listener to the ID field to start validation
//     _idNoController.addListener(_onIdNoChanged);
//   }
//
//   @override
//   void dispose() {
//     _idNoController.removeListener(_onIdNoChanged);
//     _idNoController.dispose();
//     _amountController.dispose();
//     _remarkController.dispose();
//     _debounce?.cancel();
//     super.dispose();
//   }
//
//   void _onIdNoChanged() {
//     if (_debounce?.isActive ?? false) {
//       _debounce!.cancel();
//     }
//
//     // Set a debounce timer to avoid calling the API on every keystroke
//     _debounce = Timer(const Duration(milliseconds: 1000), () async {
//       final idNo = _idNoController.text;
//       if (idNo.length >= 5) {
//         setState(() {
//           _isIdValidating = true;
//           _isIdValid = false;
//           _validatedMemName = null;
//           _validatedTransferLimit = null;
//           _validationMessage = null;
//         });
//         await _validateId(idNo);
//       } else {
//         // If the ID is too short, reset the validation state
//         setState(() {
//           _isIdValidating = false;
//           _isIdValid = false;
//           _validatedMemName = null;
//           _validatedTransferLimit = null;
//           _validationMessage = null;
//         });
//       }
//     });
//   }
//
//   Future<void> _validateId(String idNo) async {
//     final response = await _fundTransferProvider.validateIdNo(idNo: idNo);
//     setState(() {
//       _isIdValidating = false;
//       if (response['Status'] == 'True' && (response['Data'] as List).isNotEmpty) {
//         _isIdValid = true;
//         _validatedMemName = response['Data'][0]['MemFirstName'];
//         _validatedTransferLimit = response['Data'][0]['TransferAmountLimit'].toString();
//         _validationMessage = "ID Validated";
//       } else {
//         _isIdValid = false;
//         _validatedMemName = null;
//         _validatedTransferLimit = null;
//         _validationMessage = response['Message'] ?? "Invalid ID";
//       }
//     });
//   }
//
//   void _handleSubmit() async {
//     final idNo = _idNoController.text;
//     final amount = _amountController.text;
//     final remark = _remarkController.text;
//
//     // Check if ID is valid before submitting
//     if (!_isIdValid) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Please enter a valid ID first.'),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (idNo.isEmpty || amount.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Please fill in all required fields.'),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     setState(() {
//       _isLoading = true;
//     });
//
//     try {
//       final response = await _fundTransferProvider.submitFundtransfer(
//         idNo: idNo,
//         amount: amount,
//         remark: remark,
//       );
//
//       if (response['Status'] == 'True') {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(response['Message'] ?? 'Fund transfer successful!'),
//             backgroundColor: Colors.green,
//           ),
//         );
//         _idNoController.clear();
//         _amountController.clear();
//         _remarkController.clear();
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(response['Message'] ?? 'Fund transfer failed.'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('An error occurred. Please try again.'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'Fund Transfer',
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//         ),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 Color(0xFF8E2DE2),
//                 Color(0xFF4A00E0),
//               ],
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//             ),
//           ),
//         ),
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               Card(
//                 elevation: 8.0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20.0),
//                   child: Column(
//                     children: [
//                       _buildTextField(
//                         controller: _idNoController,
//                         label: 'ID Number',
//                         hint: 'Enter receiver\'s ID number',
//                         icon: Icons.person_outline,
//                         keyboardType: TextInputType.text,
//                       ),
//                       const SizedBox(height: 12),
//                       // UI section for ID validation status
//                       _buildValidationStatus(),
//                       const SizedBox(height: 24),
//                       _buildTextField(
//                         controller: _amountController,
//                         label: 'Amount',
//                         hint: 'Enter amount to transfer',
//                         icon: Icons.currency_rupee,
//                         keyboardType: TextInputType.number,
//                       ),
//                       const SizedBox(height: 24),
//                       _buildTextField(
//                         controller: _remarkController,
//                         label: 'Remark',
//                         hint: 'Add a remark (optional)',
//                         icon: Icons.notes,
//                       ),
//                       const SizedBox(height: 32),
//                       _buildSubmitButton(),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // New widget to display the ID validation status with improved UI
//   Widget _buildValidationStatus() {
//     if (_isIdValidating) {
//       return const Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           SizedBox(
//             height: 16,
//             width: 16,
//             child: CircularProgressIndicator(strokeWidth: 2),
//           ),
//           SizedBox(width: 8),
//           Text('Validating...'),
//         ],
//       );
//     } else if (_isIdValid) {
//       return Card(
//         color: Colors.green.shade50,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//           side: const BorderSide(color: Colors.green, width: 2),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   const Icon(Icons.check_circle, color: Colors.green),
//                   const SizedBox(width: 8),
//                   const Text(
//                     'ID Verified',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       color: Colors.green,
//                       fontSize: 16,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 'Member Name: ${_validatedMemName ?? 'N/A'}',
//                 style: const TextStyle(fontWeight: FontWeight.w500),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 'Transfer Limit: ₹${_validatedTransferLimit ?? '0.00'}',
//                 style: const TextStyle(fontWeight: FontWeight.w500),
//               ),
//             ],
//           ),
//         ),
//       );
//     } else if (_validationMessage != null) {
//       return Text(
//         _validationMessage!,
//         style: const TextStyle(color: Colors.red),
//       );
//     } else {
//       return const SizedBox.shrink(); // Hide the widget initially
//     }
//   }
//
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required IconData icon,
//     TextInputType keyboardType = TextInputType.text,
//   }) {
//     return TextField(
//       controller: controller,
//       keyboardType: keyboardType,
//       inputFormatters: keyboardType == TextInputType.number
//           ? [FilteringTextInputFormatter.digitsOnly]
//           : null,
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         prefixIcon: Icon(icon, color: const Color(0xFF4A00E0)),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Color(0xFFBDBDBD)),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Color(0xFF4A00E0), width: 2),
//         ),
//         filled: true,
//         fillColor: Colors.grey[50],
//       ),
//     );
//   }
//
//   Widget _buildSubmitButton() {
//     return ElevatedButton(
//       onPressed: _isLoading || !_isIdValid ? null : _handleSubmit,
//       style: ElevatedButton.styleFrom(
//         foregroundColor: Colors.white,
//         backgroundColor: const Color(0xFF4A00E0),
//         padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 10),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         elevation: 5,
//         shadowColor: const Color(0xFF4A00E0).withOpacity(0.4),
//       ),
//       child: _isLoading
//           ? const SizedBox(
//         height: 24,
//         width: 24,
//         child: CircularProgressIndicator(
//           color: Colors.white,
//           strokeWidth: 2.0,
//         ),
//       )
//           : const Text(
//         'Submit',
//         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//       ),
//     );
//   }
// }

class FundTransferScreen extends StatefulWidget {
  const FundTransferScreen({super.key});

  @override
  State<FundTransferScreen> createState() => _FundTransferScreenState();
}

class _FundTransferScreenState extends State<FundTransferScreen> {
  final TextEditingController _idNoController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();
  final ProviderScreen _fundTransferProvider = ProviderScreen();

  // UI state variables
  bool _isLoading = false;
  bool _isIdValidating = false;
  bool _isIdValid = false;
  String? _validatedMemName;
  String? _validatedTransferLimit;
  String? _validationMessage;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _idNoController.addListener(_onIdNoChanged);
  }

  @override
  void dispose() {
    _idNoController.removeListener(_onIdNoChanged);
    _idNoController.dispose();
    _amountController.dispose();
    _remarkController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onIdNoChanged() {
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
    }

    _debounce = Timer(const Duration(milliseconds: 1000), () async {
      final idNo = _idNoController.text;
      if (idNo.length >= 5) {
        setState(() {
          _isIdValidating = true;
          _isIdValid = false;
          _validatedMemName = null;
          _validatedTransferLimit = null;
          _validationMessage = null;
        });
        await _validateId(idNo);
      } else {
        setState(() {
          _isIdValidating = false;
          _isIdValid = false;
          _validatedMemName = null;
          _validatedTransferLimit = null;
          _validationMessage = null;
        });
      }
    });
  }

  Future<void> _validateId(String idNo) async {
    final response = await _fundTransferProvider.validateIdNo(idNo: idNo);
    setState(() {
      _isIdValidating = false;
      if (response['Status'] == 'True' && (response['Data'] as List).isNotEmpty) {
        _isIdValid = true;
        _validatedMemName = response['Data'][0]['MemFirstName'];
        _validatedTransferLimit = response['Data'][0]['TransferAmountLimit'].toString();
        _validationMessage = "ID Validated";
      } else {
        _isIdValid = false;
        _validatedMemName = null;
        _validatedTransferLimit = null;
        _validationMessage = response['Message'] ?? "Invalid ID";
      }
    });
  }

  // Updated method to navigate to the MPIN screen
  void _handleSubmit() {
    final idNo = _idNoController.text;
    final amount = _amountController.text;
    final remark = _remarkController.text;

    // Check if ID is valid before navigating
    if (!_isIdValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid ID first.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (idNo.isEmpty || amount.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Prepare data to pass to the MPIN screen
    final Map<String, dynamic> transferData = {
      'idNo': idNo,
      'amount': amount,
      'remark': remark,
    };

    // Navigate to the new MPIN verification screen
    context.push(
      AppPages.mpinVerificationFundTransfer,
      extra: transferData,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Fund Transfer',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF8E2DE2),
                Color(0xFF4A00E0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 8.0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: _idNoController,
                        label: 'ID Number',
                        hint: 'Enter receiver\'s ID number',
                        icon: Icons.person_outline,
                        keyboardType: TextInputType.text,
                      ),
                      const SizedBox(height: 12),
                      _buildValidationStatus(),
                      const SizedBox(height: 24),
                      _buildTextField(
                        controller: _amountController,
                        label: 'Amount',
                        hint: 'Enter amount to transfer',
                        icon: Icons.currency_rupee,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 24),
                      _buildTextField(
                        controller: _remarkController,
                        label: 'Remark',
                        hint: 'Add a remark (optional)',
                        icon: Icons.notes,
                      ),
                      const SizedBox(height: 32),
                      _buildSubmitButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildValidationStatus() {
    if (_isIdValidating) {
      return const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 8),
          Text('Validating...'),
        ],
      );
    } else if (_isIdValid) {
      return Card(
        color: Colors.green.shade50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Colors.green, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 8),
                  const Text(
                    'ID Verified',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Member Name: ${_validatedMemName ?? 'N/A'}',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                'Transfer Limit: ₹${_validatedTransferLimit ?? '0.00'}',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      );
    } else if (_validationMessage != null) {
      return Text(
        _validationMessage!,
        style: const TextStyle(color: Colors.red),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: keyboardType == TextInputType.number
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF4A00E0)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFBDBDBD)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF4A00E0), width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isLoading || !_isIdValid ? null : _handleSubmit,
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: const Color(0xFF4A00E0),
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 5,
        shadowColor: const Color(0xFF4A00E0).withOpacity(0.4),
      ),
      child: _isLoading
          ? const SizedBox(
        height: 24,
        width: 24,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2.0,
        ),
      )
          : const Text(
        'Submit',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}
class MpinVerificationScreenFundTransfer extends StatefulWidget {
  final Map<String, dynamic> transferData;

  const MpinVerificationScreenFundTransfer({
    super.key,
    required this.transferData,
  });

  @override
  State<MpinVerificationScreenFundTransfer> createState() =>
      _MpinVerificationScreenFundTransferState();
}

class _MpinVerificationScreenFundTransferState
    extends State<MpinVerificationScreenFundTransfer> {
  final _mpinController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _mpinController.dispose();
    super.dispose();
  }

  void _showResultDialog(String message, bool isSuccess) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(isSuccess ? "Success" : "Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (isSuccess) {
                // Navigate back to the home/main screen or fund transfer screen
                context.go('/');
              }
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<void> _verifyMpinAndSubmit() async {
    final enteredMpin = _mpinController.text;
    if (enteredMpin.length != 4) {
      _showResultDialog("Please enter a 4-digit MPIN.", false);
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
          await _submitFundTransfer();
        } else {
          _showResultDialog("Incorrect MPIN. Please try again.", false);
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        _showResultDialog("An error occurred during verification: $e", false);
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _submitFundTransfer() async {
    final provider = Provider.of<ProviderScreen>(context, listen: false);

    final response = await provider.submitFundtransfer(
      idNo: widget.transferData['idNo'],
      amount: widget.transferData['amount'],
      remark: widget.transferData['remark'],
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    bool isSuccess = response['Status'] == 'True';
    _showResultDialog(response['Message'] ?? 'Something went wrong', isSuccess);
  }

  @override
  Widget build(BuildContext context) {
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
        title: const Text('Confirm Fund Transfer'),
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
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Enter your MPIN to authorize this transaction",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 32),
                Pinput(
                  controller: _mpinController,
                  length: 4,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  defaultPinTheme: defaultPinTheme,
                  onCompleted: (pin) {
                    _verifyMpinAndSubmit();
                  },
                ),
                const SizedBox(height: 48),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                  child: ElevatedButton(
                    onPressed: _verifyMpinAndSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      foregroundColor: Colors.white,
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