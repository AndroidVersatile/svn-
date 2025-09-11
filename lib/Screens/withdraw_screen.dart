import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uonly_app/Screens/services/app_services.dart';

import '../constants/app_cache.dart';
import '../models/user_model.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}


// class _WithdrawScreenState extends State<WithdrawScreen> {
//   // Controllers for the text fields
//   final TextEditingController _amountController = TextEditingController();
//   final TextEditingController _remarkController = TextEditingController();
//   final _apiClient = APIService.ApiClient();
//   final AppCache cache = AppCache();
//   // State variables for loading indicator and API client
//   bool _isLoading = false;
//
//
//
//
//   // The API function to handle fund withdrawal
//   Future<Map<String, dynamic>> fundWithdraw({
//     required String amount,
//     required String remark,
//   }) async {
//     try {
//       final formno = await cache.getUserFormNo();
//       print("User ID (FormNo): $formno");
//
//       final requestData = {
//         'request': [
//           {
//             'formno': formno,
//             'amount': amount,
//             'remark': remark,
//           }
//         ]
//       };
//
//       print("Sending request with Raw Body:");
//       print(requestData);
//
//       final response = await _apiClient.dio.post(
//         "https://oklifecare.com/Dashboard/API/RechargeAPI.aspx?reqtype=fundwithdrawal",
//         data: requestData,
//       );
//
//       print("Raw API Response: ${response.data}");
//       final rawResponse = response.data;
//
//       Map<String, dynamic> data;
//
//       if (rawResponse.isNotEmpty) {
//         data = jsonDecode(rawResponse);
//       } else {
//         print("Warning: Received empty or unexpected response from API. Assuming success.");
//         data = {
//           'Status': 'True',
//           'Message': 'Withdraw submitted successfully!',
//         };
//       }
//
//       print("Parsed Response: $data");
//       return data;
//     } catch (e) {
//       print("Error in fundWithdraw: $e");
//       return {
//         'Status': 'False',
//         'Message': 'An error occurred. Please try again.',
//       };
//     }
//   }
//
//   // Function to handle the withdraw action
//   void _handleWithdraw() async {
//     // Show loading indicator
//     setState(() {
//       _isLoading = true;
//     });
//
//     final amount = _amountController.text;
//     final remark = _remarkController.text;
//
//     // Call the API function
//     final response = await fundWithdraw(
//       amount: amount,
//       remark: remark,
//     );
//
//     // Hide loading indicator
//     setState(() {
//       _isLoading = false;
//     });
//
//     // Show a SnackBar with the response message
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(response['Message'] ?? 'Unknown error occurred.'),
//         backgroundColor: response['Status'] == 'True' ? Colors.green : Colors.red,
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _amountController.dispose();
//     _remarkController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     const primaryColor = Color(0xFF4A00E0);
//
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: const Text(
//           'Withdraw Funds',
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//         ),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 Color(0xFF8E2DE2),
//                 primaryColor,
//               ],
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//             ),
//           ),
//         ),
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: <Widget>[
//
//             const SizedBox(height: 30),
//
//             TextField(
//               controller: _amountController,
//               keyboardType: TextInputType.number,
//               decoration: InputDecoration(
//                 labelText: 'Amount',
//                 hintText: 'e.g., 500.00',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide.none,
//                 ),
//                 filled: true,
//                 fillColor: Colors.white,
//                 prefixIcon: const Icon(Icons.currency_rupee, color: primaryColor),
//               ),
//             ),
//             const SizedBox(height: 20),
//
//             TextField(
//               controller: _remarkController,
//               decoration: InputDecoration(
//                 labelText: 'Remark (Optional)',
//                 hintText: 'e.g., for groceries',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide.none,
//                 ),
//                 filled: true,
//                 fillColor: Colors.white,
//                 prefixIcon: const Icon(Icons.notes, color: primaryColor),
//               ),
//             ),
//             const SizedBox(height: 40),
//
//             ElevatedButton(
//               onPressed: _isLoading ? null : _handleWithdraw,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: primaryColor,
//                 padding: const EdgeInsets.symmetric(vertical: 10),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 elevation: 5,
//               ),
//               child: _isLoading
//                   ? const SizedBox(
//                 height: 24,
//                 width: 24,
//                 child: CircularProgressIndicator(
//                   color: Colors.white,
//                   strokeWidth: 2.5,
//                 ),
//               )
//                   : const Text(
//                 'Withdraw',
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

class _WithdrawScreenState extends State<WithdrawScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();

  final _apiClient = APIService.ApiClient();
  final AppCache cache = AppCache();

  bool _isLoading = false;
  bool _isReportLoading = false;
  bool _showReport = false;

  List<WithdrawReportModel> _reportData = [];

  /// ✅ Reusable date formatter
  String _parseAndFormatDate(String dateString) {
    try {
      if (dateString.startsWith('/Date(')) {
        final regExp = RegExp(r'\d+');
        final match = regExp.firstMatch(dateString);
        if (match != null) {
          final timestamp = int.parse(match.group(0)!);
          final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
          return DateFormat('dd MMM yyyy. hh:mm a').format(date);
        }
      } else {
        final fixedDateString = dateString.replaceAllMapped(
          RegExp(r'(\d{1,2}:\d{2})(AM|PM)', caseSensitive: false),
              (match) => '${match.group(1)} ${match.group(2)}',
        );

        final date = DateFormat('MMM d yyyy h:mm a').parse(fixedDateString);
        return DateFormat('dd MMM yyyy. hh:mm a').format(date);
      }
    } catch (e) {
      print('Error parsing date: $e');
    }
    return "Invalid Date";
  }

  Future<Map<String, dynamic>> _fundWithdraw({
    required String amount,
    required String remark,
  }) async {
    try {
      final formno = await cache.getUserFormNo();
      final requestData = {
        'request': [
          {
            'formno': formno,
            'amount': amount,
            'remark': remark,
          }
        ]
      };

      final response = await _apiClient.dio.post(
        "https://oklifecare.com/Dashboard/API/RechargeAPI.aspx?reqtype=fundwithdrawal",
        data: requestData,
      );

      final rawResponse = response.data;
      Map<String, dynamic> data;

      if (rawResponse.isNotEmpty) {
        data = jsonDecode(rawResponse);
      } else {
        data = {
          'Status': 'True',
          'Message': 'Withdraw submitted successfully!',
        };
      }
      return data;
    } catch (e) {
      return {
        'Status': 'False',
        'Message': 'An error occurred. Please try again.',
      };
    }
  }

  void _handleWithdraw() async {
    setState(() {
      _isLoading = true;
    });

    final amount = _amountController.text;
    final remark = _remarkController.text;

    final response = await _fundWithdraw(
      amount: amount,
      remark: remark,
    );

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response['Message'] ?? 'Unknown error occurred.'),
        backgroundColor: response['Status'] == 'True' ? Colors.green : Colors.red,
      ),
    );
  }

  Future<List<WithdrawReportModel>> _fetchWithdrawalReport() async {
    try {
      final formno = await cache.getUserFormNo();
      final requestData = {
        'request': [
          {
            'formno': formno,
          }
        ]
      };

      final response = await _apiClient.dio.post(
        "https://oklifecare.com/Dashboard/API/RechargeAPI.aspx?reqtype=fundwithdrawalreport",
        data: requestData,
      );

      final rawResponse = response.data;
      if (rawResponse.isNotEmpty) {
        final Map<String, dynamic> data = jsonDecode(rawResponse);
        final List<dynamic>? reportList = data['Data'];
        if (reportList != null && reportList.isNotEmpty) {
          return reportList.map((json) => WithdrawReportModel.fromJson(json)).toList();
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  void _loadReportData() async {
    setState(() {
      _isReportLoading = true;
    });
    final data = await _fetchWithdrawalReport();
    setState(() {
      _reportData = data;
      _isReportLoading = false;
    });
  }

  Widget _buildReportView() {
    if (_isReportLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF4A00E0)),
      );
    }

    if (_reportData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'No report data found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: _reportData.length,
            itemBuilder: (context, index) {
              final item = _reportData[index];
              final status = item.arStatus.toLowerCase();
              Color statusColor = Colors.orange;
              if (status.contains('approved') || status.contains('completed')) {
                statusColor = Colors.green;
              } else if (status.contains('rejected')) {
                statusColor = Colors.red;
              }

              final formattedDate = _parseAndFormatDate(item.tDate);

              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.payments,
                        color: statusColor,
                        size: 30,
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // const SizedBox(height: 4),
                            // Text(
                            //   'Member Name: ₹${item.memFirstName}',
                            //   style: const TextStyle(
                            //     fontWeight: FontWeight.bold,
                            //     fontSize: 16,
                            //   ),
                            // ),
                            Text(
                              'Amount: ₹${item.amount}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Date: $formattedDate',
                              style: const TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Remark: ₹${item.remark}',
                              style: const TextStyle(
                                // fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item.arStatus,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWithdrawalForm() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Enter Details',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 2,
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    hintText: 'e.g., 500.00',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                    prefixIcon: const Icon(Icons.currency_rupee, color: Color(0xFF4A00E0)),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _remarkController,
                  decoration: InputDecoration(
                    labelText: 'Remark (Optional)',
                    hintText: 'e.g., for groceries',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                    prefixIcon: const Icon(Icons.notes, color: Color(0xFF4A00E0)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: _isLoading ? null : _handleWithdraw,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A00E0),
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 5,
            ),
            child: _isLoading
                ? const SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
              ),
            )
                : const Text(
              'Withdraw',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF4A00E0);
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Withdraw Funds',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF8E2DE2),
                primaryColor,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _showReport = false;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _showReport ? Colors.grey[300] : primaryColor,
                        foregroundColor: _showReport ? primaryColor : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: _showReport ? 0 : 5,
                      ),
                      child: const Text('Withdraw', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _showReport = true;
                        });
                        _loadReportData();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _showReport ? primaryColor : Colors.grey[300],
                        foregroundColor: _showReport ? Colors.white : primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: _showReport ? 5 : 0,
                      ),
                      child: const Text('Report', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: _showReport ? _buildReportView() : _buildWithdrawalForm(),
            ),
          ],
        ),
      ),
    );
  }
}