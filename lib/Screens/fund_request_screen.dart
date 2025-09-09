import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import '../constants/app_cache.dart';
import '../models/user_model.dart';
import '../providers/loginProvider.dart';
import '../routing/app_pages.dart';




// class _FundRequestScreenState extends State<FundRequestScreen> {
//   // Controllers for text form fields
//   final TextEditingController _reqAmountController = TextEditingController();
//   final TextEditingController _transNoController = TextEditingController();
//   final TextEditingController _depositDateController = TextEditingController();
//
//   // State variable to hold the selected bank's ID
//   int? _selectedBankId;
//
//   // State variable to hold the selected receipt image file for preview
//   File? _receiptImageFile;
//
//   @override
//   void initState() {
//     super.initState();
//     // Trigger the API call to fetch the bank list when the screen loads
//     Provider.of<ProviderScreen>(context, listen: false).getBankList();
//   }
//
//   @override
//   void dispose() {
//     _reqAmountController.dispose();
//     _transNoController.dispose();
//     _depositDateController.dispose();
//     super.dispose();
//   }
//
//   // Function to show the date picker with the new format
//   Future<void> _selectDate(BuildContext context) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2101),
//     );
//     if (picked != null) {
//       // List of short month names
//       final List<String> shortMonthNames = [
//         'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
//         'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
//       ];
//
//       // Format the date to "dd-MMM-yyyy"
//       final String formattedDate =
//           '${picked.day}-${shortMonthNames[picked.month - 1]}-${picked.year}';
//
//       setState(() {
//         _depositDateController.text = formattedDate;
//       });
//     }
//   }
//
//   // Function to handle image selection
//   Future<void> _pickReceiptImage() async {
//     final ImagePicker picker = ImagePicker();
//     final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
//
//     if (pickedFile != null) {
//       setState(() {
//         _receiptImageFile = File(pickedFile.path);
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Receipt image selected!')),
//       );
//     }
//   }
//
//   // Function to clear all fields
//   void _clearFields() {
//     setState(() {
//       _reqAmountController.clear();
//       _transNoController.clear();
//       _depositDateController.clear();
//       _receiptImageFile = null;
//       _selectedBankId = null;
//     });
//   }
//
//   // Function to handle form submission
//   Future<void> _submitRequest() async {
//     // Basic form validation (Image is now optional)
//     if (_selectedBankId == null ||
//         _reqAmountController.text.isEmpty ||
//         _transNoController.text.isEmpty ||
//         _depositDateController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text('Please fill all required fields.'),
//           backgroundColor: Colors.red[600],
//         ),
//       );
//       return;
//     }
//
//     // Get the provider
//     final provider = Provider.of<ProviderScreen>(context, listen: false);
//
//     // Find the selected bank name from the list using the ID
//     final selectedBank = provider.fundBankListModel.firstWhere(
//           (bank) => bank.bankId == _selectedBankId,
//       orElse: () => throw Exception("Selected bank not found in list"),
//     );
//     final bankName = selectedBank.bankName;
//
//     // Convert the image file to Base64 string for API submission if an image is selected
//     String base64ImageCode = '';
//     if (_receiptImageFile != null) {
//       final imageBytes = await _receiptImageFile!.readAsBytes();
//       base64ImageCode = base64Encode(imageBytes);
//     }
//
//     // Call the provider's API submission method
//     final response = await provider.submitFundRequest(
//       bankName: bankName,
//       amount: _reqAmountController.text,
//       bankID: _selectedBankId.toString(),
//       date: _depositDateController.text,
//       imageCode: base64ImageCode, // Pass the Base64 string (or empty if none)
//       transNo: _transNoController.text,
//     );
//
//     // Handle the response from the API
//     if (response['Status'] == 'True') {
//       // Show success message
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(response['Message']),
//           backgroundColor: Colors.green[600],
//         ),
//       );
//       // Clear the form
//       _clearFields();
//     } else {
//       // Show error message
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(response['Message']),
//           backgroundColor: Colors.red[600],
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Fund Request'),
//         backgroundColor: Colors.deepPurple,
//         foregroundColor: Colors.white, // For title text & actions
//         iconTheme: const IconThemeData(
//           color: Colors.white, // Back arrow color
//         ),
//         titleTextStyle: const TextStyle(
//           color: Colors.white,
//           fontSize: 20,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             // Use a Consumer to listen for changes from the ProviderScreen
//             Consumer<ProviderScreen>(
//               builder: (context, provider, child) {
//                 if (!provider.isLoading &&
//                     provider.fundBankListModel.isNotEmpty &&
//                     _selectedBankId == null) {
//                   _selectedBankId = provider.fundBankListModel.first.bankId;
//                 }
//
//                 return DropdownButtonFormField<int>(
//                   isExpanded: true,
//                   decoration: InputDecoration(
//                     labelText: 'Bank Name',
//                     hintText: 'Select your bank',
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     prefixIcon: const Icon(Icons.account_balance),
//                     suffixIcon: provider.isLoading
//                         ? const Padding(
//                       padding: EdgeInsets.all(8.0),
//                       child: CircularProgressIndicator(strokeWidth: 2),
//                     )
//                         : null,
//                   ),
//                   value: _selectedBankId,
//                   onChanged: (int? newValue) {
//                     setState(() {
//                       _selectedBankId = newValue;
//                     });
//                   },
//                   items: provider.fundBankListModel.map<DropdownMenuItem<int>>((FundBankListModel bank) {
//                     return DropdownMenuItem<int>(
//                       value: bank.bankId,
//                       child: Text(bank.bankName),
//                     );
//                   }).toList(),
//                 );
//               },
//             ),
//             const SizedBox(height: 20),
//
//             // Requested Amount Field
//             TextFormField(
//               controller: _reqAmountController,
//               decoration: InputDecoration(
//                 labelText: 'Requested Amount',
//                 hintText: 'e.g., 5000',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 prefixIcon: const Icon(Icons.currency_rupee),
//               ),
//               keyboardType: TextInputType.number,
//             ),
//             const SizedBox(height: 20),
//
//             // Deposit Date Field
//             TextFormField(
//               controller: _depositDateController,
//               readOnly: true,
//               onTap: () => _selectDate(context),
//               decoration: InputDecoration(
//                 labelText: 'Deposit Date',
//                 hintText: 'Select the date of deposit',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 prefixIcon: const Icon(Icons.calendar_today),
//               ),
//             ),
//             const SizedBox(height: 20),
//
//             // Transaction Number Field
//             TextFormField(
//               controller: _transNoController,
//               decoration: InputDecoration(
//                 labelText: 'Transaction Number',
//                 hintText: 'e.g., UPI, IMPS, NEFT transaction ID',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 prefixIcon: const Icon(Icons.numbers),
//               ),
//             ),
//             const SizedBox(height: 20),
//
//             // Receipt Image Section
//             Card(
//               elevation: 4,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     const Text(
//                       'Receipt Image',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     if (_receiptImageFile == null)
//                       OutlinedButton.icon(
//                         onPressed: _pickReceiptImage,
//                         icon: const Icon(Icons.upload_file),
//                         label: const Text('Upload Receipt'),
//                         style: OutlinedButton.styleFrom(
//                           minimumSize: const Size.fromHeight(50),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                       )
//                     else
//                       Container(
//                         height: 200,
//                         decoration: BoxDecoration(
//                           color: Colors.grey[200],
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(color: Colors.grey),
//                           image: DecorationImage(
//                             image: FileImage(_receiptImageFile!),
//                             fit: BoxFit.cover,
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 30),
//
//             // Submit Button
//             ElevatedButton(
//               onPressed: () {
//                 _submitRequest();
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.deepPurple,
//                 foregroundColor: Colors.white,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 padding: const EdgeInsets.symmetric(vertical: 10),
//               ),
//               child: const Text(
//                 'Submit Request',
//                 style: TextStyle(fontSize: 18),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
class FundRequestScreen extends StatefulWidget {
  const FundRequestScreen({super.key});

  @override
  State<FundRequestScreen> createState() => _FundRequestScreenState();
}

class _FundRequestScreenState extends State<FundRequestScreen> {
  // Controllers for text form fields
  final TextEditingController _reqAmountController = TextEditingController();
  final TextEditingController _transNoController = TextEditingController();
  final TextEditingController _depositDateController = TextEditingController();

  // State variable to hold the selected bank's ID
  int? _selectedBankId;

  // State variable to hold the selected receipt image file for preview
  File? _receiptImageFile;

  @override
  void initState() {
    super.initState();
    // Trigger the API call to fetch the bank list when the screen loads
    Provider.of<ProviderScreen>(context, listen: false).getBankList();
  }

  @override
  void dispose() {
    _reqAmountController.dispose();
    _transNoController.dispose();
    _depositDateController.dispose();
    super.dispose();
  }

  // Function to show the date picker with the new format
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      // List of short month names
      final List<String> shortMonthNames = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];

      // Format the date to "dd-MMM-yyyy"
      final String formattedDate =
          '${picked.day}-${shortMonthNames[picked.month - 1]}-${picked.year}';

      setState(() {
        _depositDateController.text = formattedDate;
      });
    }
  }

  // Function to handle image selection
  Future<void> _pickReceiptImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _receiptImageFile = File(pickedFile.path);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Receipt image selected!')),
      );
    }
  }

  // Function to handle form submission
  void _submitRequest() {
    // Basic form validation (Image is now optional)
    if (_selectedBankId == null ||
        _reqAmountController.text.isEmpty ||
        _transNoController.text.isEmpty ||
        _depositDateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill all required fields.'),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    // Get the provider
    final provider = Provider.of<ProviderScreen>(context, listen: false);

    // Find the selected bank name from the list using the ID
    final selectedBank = provider.fundBankListModel.firstWhere(
          (bank) => bank.bankId == _selectedBankId,
      orElse: () => throw Exception("Selected bank not found in list"),
    );
    final bankName = selectedBank.bankName;

    // Prepare all data to be passed to the next screen
    final Map<String, dynamic> requestData = {
      'bankName': bankName,
      'amount': _reqAmountController.text,
      'bankID': _selectedBankId.toString(),
      'date': _depositDateController.text,
      'transNo': _transNoController.text,
      'imagePath': _receiptImageFile?.path, // Pass the local file path
    };

    // Navigate to the new MPIN verification screen
    context.push(
      AppPages.mpinVerificationFund,
      extra: requestData,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fund Request'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Consumer<ProviderScreen>(
              builder: (context, provider, child) {
                if (!provider.isLoading &&
                    provider.fundBankListModel.isNotEmpty &&
                    _selectedBankId == null) {
                  _selectedBankId = provider.fundBankListModel.first.bankId;
                }
                return DropdownButtonFormField<int>(
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Bank Name',
                    hintText: 'Select your bank',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.account_balance),
                    suffixIcon: provider.isLoading
                        ? const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : null,
                  ),
                  value: _selectedBankId,
                  onChanged: (int? newValue) {
                    setState(() {
                      _selectedBankId = newValue;
                    });
                  },
                  items: provider.fundBankListModel.map<DropdownMenuItem<int>>((FundBankListModel bank) {
                    return DropdownMenuItem<int>(
                      value: bank.bankId,
                      child: Text(bank.bankName),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _reqAmountController,
              decoration: InputDecoration(
                labelText: 'Requested Amount',
                hintText: 'e.g., 5000',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.currency_rupee),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _depositDateController,
              readOnly: true,
              onTap: () => _selectDate(context),
              decoration: InputDecoration(
                labelText: 'Deposit Date',
                hintText: 'Select the date of deposit',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _transNoController,
              decoration: InputDecoration(
                labelText: 'Transaction Number',
                hintText: 'e.g., UPI, IMPS, NEFT transaction ID',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.numbers),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Receipt Image',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_receiptImageFile == null)
                      OutlinedButton.icon(
                        onPressed: _pickReceiptImage,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Upload Receipt'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      )
                    else
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey),
                          image: DecorationImage(
                            image: FileImage(_receiptImageFile!),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                _submitRequest();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: const Text(
                'Submit Request',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MpinVerificationScreenFund extends StatefulWidget {
  final Map<String, dynamic> requestData;

  const MpinVerificationScreenFund({
    super.key,
    required this.requestData,
  });

  @override
  State<MpinVerificationScreenFund> createState() => _MpinVerificationScreenFundState();
}

class _MpinVerificationScreenFundState extends State<MpinVerificationScreenFund> {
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
                // Navigate back to the home/main screen after a successful request
                context.go('/');
              }
            },
            child: const Text("OK"),
          )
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
          await _submitFundRequest();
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

  Future<void> _submitFundRequest() async {
    final provider = Provider.of<ProviderScreen>(context, listen: false);

    // Get the data from the widget's requestData map
    final String? imagePath = widget.requestData['imagePath'];
    String base64ImageCode = '';
    if (imagePath != null) {
      final imageBytes = await File(imagePath).readAsBytes();
      base64ImageCode = base64Encode(imageBytes);
    }

    // Call the fund request API with the passed data
    final response = await provider.submitFundRequest(
      bankName: widget.requestData['bankName'],
      amount: widget.requestData['amount'],
      bankID: widget.requestData['bankID'],
      date: widget.requestData['date'],
      imageCode: base64ImageCode,
      transNo: widget.requestData['transNo'],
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
        title: const Text('Confirm Fund Request'),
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
                      colors: [Color(0xFFA05FF0), Color(0xFF6A40F0)],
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