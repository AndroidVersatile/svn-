import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:http/http.dart' as http;
import '../constants/app_cache.dart';
import '../models/user_model.dart';

class FundReportScreen extends StatefulWidget {
  const FundReportScreen({super.key});

  @override
  State<FundReportScreen> createState() => _FundReportScreenState();
}


class _FundReportScreenState extends State<FundReportScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<FundReportHistoryModel> _transactions = [];
  List<FundReportHistoryModel> _filteredTransactions = [];
  bool _isLoading = true;
  bool _isDownloading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchReportHistory();
    _searchController.addListener(_filterTransactions);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterTransactions);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchReportHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    const String apiUrl =
        'https://oklifecare.com/Dashboard/API/RechargeAPI.aspx?reqtype=fundrequestreport';
    final appCache = AppCache();
    String? formNo = await appCache.getUserFormNo();

    if (formNo == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'User not logged in. Please log in again.';
      });
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'formno': formNo,
        }),
      );

      if (response.statusCode == 200) {
        final dynamic responseData = json.decode(response.body);

        if (responseData is Map<String, dynamic> &&
            responseData['Status'] == 'True' &&
            responseData['Data'] is List) {
          final List<dynamic> jsonList = responseData['Data'];
          List<FundReportHistoryModel> parsedTransactions = [];
          for (var item in jsonList) {
            parsedTransactions.add(FundReportHistoryModel.fromJson(item));
          }

          setState(() {
            _transactions = parsedTransactions;
            _filteredTransactions = parsedTransactions;
          });
        } else {
          final String message =
              responseData['Message'] ?? 'Unexpected response format.';
          setState(() {
            _errorMessage = 'Failed to load transactions: $message';
          });
        }
      } else {
        setState(() {
          _errorMessage =
          'Failed to load transactions. Server status: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error fetching data. Check network connection: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterTransactions() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredTransactions = _transactions.where((transaction) {
        return (transaction.reqRemarks?.toLowerCase().contains(query) ?? false) ||
            (transaction.transactionNo?.toLowerCase().contains(query) ?? false);
      }).toList();
    });
  }

  // यह नया हेल्पर फंक्शन है जो दोनों तरह के डेट फॉर्मेट को हैंडल करेगा।
  String _parseAndFormatDate(String dateString) {
    try {
      // Handle /Date(...) format
      if (dateString.startsWith('/Date(')) {
        final regExp = RegExp(r'\d+');
        final match = regExp.firstMatch(dateString);
        if (match != null) {
          final timestamp = int.parse(match.group(0)!);
          final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
          return DateFormat('dd MMM yyyy, hh:mm a').format(date);
        }
      } else {
        // Fix for "Sep 5 2025 3:11PM" -> "Sep 5 2025 3:11 PM"
        final fixedDateString = dateString.replaceAllMapped(
          RegExp(r'(\d{1,2}:\d{2})(AM|PM)', caseSensitive: false),
              (match) => '${match.group(1)} ${match.group(2)}',
        );

        final date = DateFormat('MMM d yyyy h:mm a').parse(fixedDateString);
        return DateFormat('dd MMM yyyy, hh:mm a').format(date);
      }
    } catch (e) {
      print('Error parsing date: $e');
    }
    return "Invalid Date";
  }


  Future<void> _downloadStatementPDF() async {
    setState(() {
      _isDownloading = true;
    });

    try {
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        Fluttertoast.showToast(
          msg: "Storage permission is required to download the statement.",
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        return;
      }

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (context) => [
            pw.Center(
              child: pw.Text(
                'Fund Report Statement',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Table.fromTextArray(
              columnWidths: {
                0: const pw.FlexColumnWidth(2.5),
                1: const pw.FlexColumnWidth(1.5),
                2: const pw.FlexColumnWidth(1.5),
                3: const pw.FlexColumnWidth(6),
              },
              headers: ['Date', 'Credit', 'Debit', 'Remark'],
              data: _filteredTransactions.map((transaction) {
                final date = _parseAndFormatDate(transaction.reqTime);
                final credit = '₹${(transaction.depositAmt as num?)?.toStringAsFixed(2) ?? '0.00'}';
                final debit = '₹${(transaction.requestAmt as num?)?.toStringAsFixed(2) ?? '0.00'}';
                return [
                  date,
                  credit,
                  debit,
                  transaction.reqRemarks ?? 'N/A',
                ];
              }).toList(),
              cellAlignment: pw.Alignment.centerLeft,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
              cellStyle: const pw.TextStyle(fontSize: 10),
            ),
          ],
        ),
      );

      final directory = await getExternalStorageDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'Fund_Report_Statement_$timestamp.pdf';
      final filePath = '${directory!.path}/$fileName';

      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      Fluttertoast.showToast(
        msg: "PDF saved to: $filePath",
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );

      await OpenFile.open(filePath);
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error saving PDF: $e",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      setState(() {
        _isDownloading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Fund Report Screen',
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
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: "Search by remark or transaction number",
                        hintStyle: const TextStyle(
                            color: Colors.grey, fontWeight: FontWeight.normal),
                        prefixIcon: const Icon(Icons.search, color: Colors.grey),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  InkWell(
                    onTap: _isDownloading ? null : _downloadStatementPDF,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A00E0).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _isDownloading
                              ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF4A00E0),
                            ),
                          )
                              : const Icon(
                            Icons.file_download_outlined,
                            color: Color(0xFF4A00E0),
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isDownloading ? "Downloading..." : "Download",
                            style: TextStyle(
                              color: Color(0xFF4A00E0),
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading && _transactions.isEmpty
                  ? const Center(
                  child: CircularProgressIndicator(
                      valueColor:
                      AlwaysStoppedAnimation<Color>(Color(0xFF4A00E0))))
                  : _errorMessage.isNotEmpty
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 48),
                      const SizedBox(height: 10),
                      Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 16, color: Colors.red),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _fetchReportHistory,
                        icon: const Icon(Icons.refresh,
                            color: Colors.white),
                        label: const Text('Retry',
                            style: TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A00E0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  : _filteredTransactions.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/no_Data.png',
                      height: 250,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'No transactions found yet.',
                      style: TextStyle(
                          fontSize: 18, color: Colors.grey),
                      textAlign: TextAlign.center,
                    )
                  ],
                ),
              )
                  : ListView.separated(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                itemCount: _filteredTransactions.length,
                itemBuilder: (context, index) {
                  final transaction =
                  _filteredTransactions[index];
                  return _buildTransactionRow(transaction);
                },
                separatorBuilder: (context, index) =>
                const Divider(
                    color: Colors.grey,
                    height: 1,
                    thickness: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionRow(FundReportHistoryModel transaction) {
    final bool isDeposit = (transaction.depositAmt ?? 0) > 0;
    final String amountSymbol = isDeposit ? '+' : '-';

    final String formattedDate = _parseAndFormatDate(transaction.reqTime);
    final String bankName = transaction.bankName ?? "N/A";
    final String txnNo = transaction.transactionNo ?? "N/A";

    final String amount = isDeposit
        ? '₹${(transaction.depositAmt as num?)?.toStringAsFixed(2) ?? '0.00'}'
        : '₹${(transaction.requestAmt as num?)?.toStringAsFixed(2) ?? '0.00'}';
    final Color amountColor = isDeposit ? Colors.green[600]! : Colors.red[600]!;

    return InkWell(
      onTap: () {
        _showDetailsDialog(transaction);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Arrow Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isDeposit ? Colors.green[50] : Colors.red[50],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Transform.rotate(
                angle: isDeposit ? 0 : 3.14,
                child: Icon(
                  isDeposit ? Icons.arrow_outward : Icons.arrow_downward,
                  color: isDeposit ? Colors.green : Colors.red,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Bank Name, Transaction No, Date (Vertically stacked)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bankName,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  // Text(
                  //   txnNo,
                  //   style: const TextStyle(fontSize: 12, color: Colors.grey),
                  //   overflow: TextOverflow.ellipsis,
                  // ),
                  const SizedBox(height: 2),
                  Text(
                    formattedDate,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),
            // Amount
            Text(
              '$amountSymbol $amount',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: amountColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailsDialog(FundReportHistoryModel transaction) {
    final String formattedDate = _parseAndFormatDate(transaction.reqTime);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text(
            'Transaction Details',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                _buildDetailRow('Bank Name:', transaction.bankName),
                _buildDetailRow('Transaction No:', transaction.transactionNo),
                _buildDetailRow('Date:', formattedDate),
                _buildDetailRow('Credit Amount:', '₹${(transaction.depositAmt as num?)?.toStringAsFixed(2) ?? '0.00'}', valueColor: Colors.green),
                _buildDetailRow('Debit Amount:', '₹${(transaction.requestAmt as num?)?.toStringAsFixed(2) ?? '0.00'}', valueColor: Colors.red),
                _buildDetailRow('Remark:', transaction.reqRemarks),
                _buildDetailRow('Request Status:', transaction.requestStatus),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close', style: TextStyle(color: Color(0xFF4A00E0))),
            ),
          ],
        );
      },
    );
  }


  Widget _buildDetailRow(String label, String? value, {Color? valueColor}) {
    final displayValue = (value == null || value.trim().isEmpty) ? 'N/A' : value;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
                fontSize: 14),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              displayValue,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? Colors.black87,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}