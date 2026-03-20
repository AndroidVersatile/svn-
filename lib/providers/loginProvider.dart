import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../Screens/services/app_services.dart';
import '../constants/api_urls.dart';
import '../constants/app_cache.dart';
import '../models/cashback_model.dart';
import '../models/order_model.dart';
import '../models/recharge_model.dart';
import '../models/user_model.dart';
import '../models/login_model.dart';
import '../models/wallet_statement_model.dart';
import '../widgets/error_utils.dart';

class ProviderScreen extends ChangeNotifier {
  static const String _apiKey =
      'iy0NmPGwYCkFhBFZwSLVzZILeXkaeGK2hNJrzlaZNaDCSCMJYWWuaDVQGgV8';
  UserDetailModel? _userDetail;
  double currentWalletBalance = 0.0;
  BalanceModel? _walletBalance;
  BalanceModel? get walletBalance => _walletBalance;
  bool _isLoading = false;
  String? _errorMessage;
  String userFormNo = '';
  final AppCache cache = AppCache();
  final _apiClient = APIService.ApiClient();
  String currentBank = '';
  UserDetailModel? get userDetail => _userDetail;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<WalletStatementModel> walletList = List.empty(growable: true);
  List<OperatorModel> operatorModel = [];
  // List<CircleModel> circleList = [];
  List<CircleModel> circleList = List.empty(growable: true);
  List<CashBackShowModel> cashBackShowModel = List.empty(growable: true);
  List<String> rechargeTabList = [];
  List<SelectBankModel> selectBankModel = List.empty(growable: true);
  List<AddBankDetailshowDataModel> addBankDetailshowDataModel =
      List.empty(growable: true);
  List<CashbackReportModel> dthCashbackReportList = List.empty(growable: true);
  List<RechargePlanModel> rechargePlanLists = [];
  List<RechargePlanModel> filteredRechargePlanList = [];

  update() {
    notifyListeners();
  }

  String? _memberName;
  String? get memberName => _memberName;
  String? _mobileNo;
  String? get mobileNo => _mobileNo;
  Map<String, dynamic>? _operatorDetails;
  List<RechargePlan> _rechargePlanList = [];
  Map<String, dynamic>? get operatorDetails => _operatorDetails;
  List<RechargePlan> get rechargePlanList => _rechargePlanList;
  String _currentUserId = '';
  String get currentUserId => _currentUserId;
  List<RechargePlan> filteredRechargePlanListNew = []; // naya variable

  // Future<Map<String, dynamic>> loginUser(String userId, String password) async {
  //   _isLoading = true;
  //   _errorMessage = null;
  //   notifyListeners();
  //
  //   try {
  //     const String baseUrl =
  //         "https://mysvn.in/Dashboard/API/RechargeAPI.aspx?reqtype=idlogin";
  //
  //     final Map<String, String> requestBody = {
  //       "loginid": userId,
  //       "loginpwd": password,
  //     };
  //
  //     final response = await http.post(
  //       Uri.parse(baseUrl),
  //       headers: {
  //         "Content-Type": "application/json",
  //       },
  //       body: json.encode(requestBody),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       final Map<String, dynamic> data = json.decode(response.body);
  //       print("Login API Response: $data");
  //
  //       if (data['Status']?.toString().toLowerCase() == 'true') {
  //         final appCache = AppCache();
  //
  //         userFormNo = data['Data'][0]['FormNo']?.toString() ?? "";
  //         await appCache.saveUserFormNo(userFormNo);
  //
  //         String passFromApi = data['Data'][0]['Passw']?.toString() ?? "";
  //         await appCache.saveUserPass(passFromApi);
  //
  //         _memberName = data['Data'][0]['MemberName']?.toString() ?? "";
  //         await appCache.saveMemberName(_memberName!);
  //
  //         _currentUserId = userId;
  //         await appCache.saveUserId(userId);
  //       } else {
  //         _errorMessage = data["Message"] ?? "Login failed";
  //       }
  //
  //       _isLoading = false;
  //       notifyListeners();
  //       return data;
  //     } else {
  //       _errorMessage = "Server error (${response.statusCode}). Please try again later.";
  //       _isLoading = false;
  //       notifyListeners();
  //       return {"Status": "False", "Message": _errorMessage};
  //     }
  //   } catch (e) {
  //     _errorMessage = "Failed to connect to the server. Error: $e";
  //     _isLoading = false;
  //     notifyListeners();
  //     return {"Status": "False", "Message": _errorMessage};
  //   }
  // }

  // Your existing loginUser function
  Future<Map<String, dynamic>> loginUser(String userId, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      const String baseUrl =
          "https://mysvn.in/Dashboard/API/RechargeAPI.aspx?reqtype=idlogin";

      final Map<String, String> requestBody = {
        "loginid": userId,
        "loginpwd": password,
      };

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          "Content-Type": "application/json",
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print("Login API Response: $data");

        if (data['Status']?.toString().toLowerCase() == 'true') {
          final appCache = AppCache();
          final userData = data['Data'][0]; // First record in Data

          // Store all values from API
          userFormNo = userData['FormNo']?.toString() ?? "";
          await appCache.saveUserFormNo(userFormNo);
          print("Saved UserFormNo: ${await appCache.getUserFormNo()}");

          String passFromApi = userData['Passw']?.toString() ?? "";
          await appCache.saveUserPass(passFromApi);
          print("Saved UserPass: ${await appCache.getUserPass()}");

          String loginPin = userData['LoginPin']?.toString() ?? "";
          await appCache.saveLoginPin(loginPin);
          print("Saved LoginPin: ${await appCache.getLoginPin()}");

          _memberName = userData['MemberName']?.toString() ?? "";
          await appCache.saveMemberName(_memberName!);
          print("Saved MemberName: ${await appCache.getMemberName()}");

          String mobileNo = userData['MobileNo']?.toString() ?? "";
          await appCache.saveMobileNo(mobileNo);
          print("Saved MobileNo: ${await appCache.getMobileNo()}");

          String idNo = userData['IdNo']?.toString() ?? "";
          await appCache.saveIdNo(idNo);
          print("Saved IdNo: ${await appCache.getIdNo()}");

          String stateName = userData['StateName']?.toString() ?? "";
          await appCache.saveStateName(stateName);
          print("Saved StateName: ${await appCache.getStateName()}");

          _currentUserId = userId;
          await appCache.saveUserId(userId);
          print("Saved UserId: ${await appCache.getUserId()}");
        } else {
          _errorMessage = data["Message"] ?? "Login failed";
        }

        _isLoading = false;
        notifyListeners();
        return data;
      } else {
        _errorMessage =
            "Server error (${response.statusCode}). Please try again later.";
        _isLoading = false;
        notifyListeners();
        return {"Status": "False", "Message": _errorMessage};
      }
    } catch (e) {
      _errorMessage = "Failed to connect to the server. Error: $e";
      _isLoading = false;
      notifyListeners();
      return {"Status": "False", "Message": _errorMessage};
    }
  }

  Future<void> fetchUserData() async {
    final appCache = AppCache();
    _memberName = await appCache.getMemberName();
    notifyListeners();
  }

  Future<void> fetchUserdata() async {
    _isLoading = true;
    notifyListeners();

    final appCache = AppCache();
    var formno = await appCache.getUserFormNo();

    final String baseUrl = ApiUrls.baseUrl;
    final Uri url = Uri.parse(baseUrl).replace(queryParameters: {
      "ReqType": "GetUserDetail",
      "FormNo": formno,
    });

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Status'] == 'True') {
          _userDetail = UserDetailModel.fromJson(data['Data'][0]);
        }
      } else {
        throw Exception('Failed to load user detail');
      }
    } catch (e) {
      print('Error fetching user detail: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Future<void> fetchWalletBalance() async   {
  //   try {
  //     final String baseUrl =
  //         "https://mysvn.in/Dashboard/API/RechargeAPI.aspx?reqtype=balance";
  //     final appCache = AppCache();
  //     String? formNo = await appCache.getUserFormNo();
  //
  //     if (formNo == null || formNo.isEmpty) {
  //       print("FormNo not found in cache");
  //       return;
  //     }
  //
  //     final Map<String, String> requestBody = {"formno": formNo};
  //
  //     final response = await http.post(
  //       Uri.parse(baseUrl),
  //       headers: {
  //         "Content-Type": "application/json",
  //       },
  //       body: json.encode(requestBody),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       print("Wallet Balance API Response: $data"); // Console print
  //
  //       if (data['Status'] == 'True' && data['Data'] != null) {
  //         currentWalletBalance = double.tryParse(
  //               data['Data'][0]['Balance'].toString(),
  //             ) ??
  //             0.0;
  //         _walletBalance = BalanceModel(balance: currentWalletBalance);
  //
  //         notifyListeners();
  //       }
  //     } else {
  //       print("Error: ${response.statusCode} - ${response.reasonPhrase}");
  //     }
  //   } catch (e) {
  //     print("Error fetching wallet balance: $e");
  //   }
  // }

  Future<void> fetchWalletBalance() async {
    try {
      final String baseUrl =
          "https://mysvn.in/Dashboard/API/RechargeAPI.aspx?reqtype=balance";
      final appCache = AppCache();
      String? formNo = await appCache.getUserFormNo();

      if (formNo == null || formNo.isEmpty) {
        print("FormNo not found in cache");
        return;
      }

      final Map<String, String> requestBody = {"formno": formNo};

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          "Content-Type": "application/json",
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print("Wallet Balance API Response: $data"); // Console print

        if (data['Status'] == 'True' && data['Data'] != null) {
          // ✅ Make sure these field names EXACTLY match your API response keys
          final balance = double.tryParse(
                data['Data'][0]['Balance'].toString(), // E-Wallet
              ) ??
              0.0;

          final swallet = double.tryParse(
                data['Data'][0]['SWallet'].toString(), // S-Wallet
              ) ??
              0.0;

          _walletBalance = BalanceModel(
            balance: balance,
            swallet: swallet,
          );

          notifyListeners();
        }
      } else {
        print("Error: ${response.statusCode} - ${response.reasonPhrase}");
      }
    } catch (e) {
      print("Error fetching wallet balance: $e");
    }
  }

  Future<dynamic> getRechargeOperator() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.dio.post(
        "${ApiUrls.baseUrl}?reqtype=opcode",
        data: {"services": "P"},
        options: Options(
          headers: {
            "Content-Type": "application/json",
          },
        ),
      );

      print("Status Code: ${response.statusCode}");
      print("Raw Response: ${response.data}");

      if (response.statusCode == 200 && response.data != null) {
        var data = response.data is String
            ? json.decode(response.data)
            : response.data;

        if (data['Status'] == 'True' || data['status'] == 200) {
          operatorModel = List<OperatorModel>.from(
            (data['Data'] as List).map((e) => OperatorModel.fromJson(e)),
          );
        } else {
          print("API Error: ${data['Message']}");
        }
      } else {
        print("Server Error: ${response.statusCode}");
      }
      return response.data;
    } catch (e) {
      print("Exception: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<dynamic> getWalletStatement() async {
    _isLoading = true;
    notifyListeners();

    var formno = await cache.getUserFormNo();
    final response =
        await _apiClient.dio.get(ApiUrls.baseUrl, queryParameters: {
      'ReqType': 'WalletTransactionDetail',
      'FormNo': formno,
    });

    var data = json.decode(response.data);
    if (response.statusCode == 200 && data['Status'] == 'True') {
      final list = data['Data'] as List;
      walletList = list.map((e) => WalletStatementModel.fromJson(e)).toList();
    } else {
      walletList = [];
    }

    _isLoading = false;
    notifyListeners();
    return data;
  }

  Future<Map<String, dynamic>> changePassword({
    required String formno,
    required String passwordType,
    required String newPassword,
  }) async {
    final url = Uri.parse(
        "https://mysvn.in/Dashboard/API/RechargeAPI.aspx?reqtype=changepassword");

    final body = jsonEncode({
      "formno": formno,
      "passwordtype": passwordType,
      "newpassword": newPassword,
    });

    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      _isLoading = false;
      notifyListeners();

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "Status": false,
          "Message": "Server error: ${response.statusCode}"
        };
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {"Status": false, "Message": "Something went wrong: $e"};
    }
  }

//   Future<void> getMobileCircle() async {
//   _isLoading = true;
//   notifyListeners();

//   try {
//     final response = await _apiClient.dio.get(
//       'https://mysvn.in/Dashboard/API/RechargeAPI.aspx?api_token=$_apiKey',
//     );

//     print('Status Code: ${response.statusCode}');
//     print('Raw Response: ${response.data}');

//     var data = response.data is String
//         ? json.decode(response.data)
//         : response.data;

//     // Capitalization match karo
//     if (response.statusCode == 200 && data['Status'] == 'True') {
//       var stateData = data['Data']; // Capital D
//       circleList = List<CircleModel>.from(
//           stateData.map((e) => CircleModel.fromJson(e)));

//       print('Fetched Circle List: $circleList');
//     } else {
//       print('API returned false or empty: ${data['Message']}');
//     }
//   } catch (e) {
//     print('Error fetching mobile circles: $e');
//   } finally {
//     _isLoading = false;
//     notifyListeners();
//   }
// }

  Future<void> getMobileCircle() async {
    _isLoading = true;
    notifyListeners();

    // ✅ Hardcoded Indian telecom circles - API ki zarurat nahi
    circleList = [
      CircleModel(stateId: 1, stateName: 'Andhra Pradesh'),
      CircleModel(stateId: 2, stateName: 'Assam'),
      CircleModel(stateId: 3, stateName: 'Bihar'),
      CircleModel(stateId: 4, stateName: 'Delhi'),
      CircleModel(stateId: 5, stateName: 'Gujarat'),
      CircleModel(stateId: 6, stateName: 'Haryana'),
      CircleModel(stateId: 7, stateName: 'Himachal Pradesh'),
      CircleModel(stateId: 8, stateName: 'Jammu & Kashmir'),
      CircleModel(stateId: 9, stateName: 'Karnataka'),
      CircleModel(stateId: 10, stateName: 'Kerala'),
      CircleModel(stateId: 11, stateName: 'Kolkata'),
      CircleModel(stateId: 12, stateName: 'Madhya Pradesh'),
      CircleModel(stateId: 13, stateName: 'Maharashtra'),
      CircleModel(stateId: 14, stateName: 'Mumbai'),
      CircleModel(stateId: 15, stateName: 'North East'),
      CircleModel(stateId: 16, stateName: 'Odisha'),
      CircleModel(stateId: 17, stateName: 'Punjab'),
      CircleModel(stateId: 18, stateName: 'Rajasthan'),
      CircleModel(stateId: 19, stateName: 'Tamil Nadu'),
      CircleModel(stateId: 20, stateName: 'uttarakhand'),
      CircleModel(stateId: 21, stateName: 'Uttar Pradesh'),
      CircleModel(stateId: 22, stateName: 'West Bengal'),
    ];

    _isLoading = false;
    notifyListeners();
  }

// ✅ ScrizaPay operator name → apna OperatorCode resolve karna
  String resolveOperatorCode(String scrizaOperatorName) {
    final name = scrizaOperatorName.toLowerCase().trim();

    try {
      final matched = operatorModel.firstWhere((op) {
        final opName = op.operatorName.toLowerCase().trim();
        // VI special case
        if (name.contains('vi ') || name == 'vi') {
          return opName.contains('vi') || opName.contains('vodafone');
        }
        // Baaki sab — pehle word match karo
        final shortName = name.split(' ').first;
        return opName.contains(shortName) || shortName.contains(opName);
      });
      print(
          '✅ resolveOperatorCode: "$scrizaOperatorName" → ${matched.operatorCode}');
      return matched.operatorCode?.toString() ?? '';
    } catch (_) {
      print('⚠️ resolveOperatorCode: No match for "$scrizaOperatorName"');
      return '';
    }
  }

  Future<Map<String, dynamic>> prepaidRecharge({
    required String number,
    required String amount,
    required String operator,
  }) async {
    try {
      final appCache = AppCache();
      String? formNo = await appCache.getUserFormNo();

      if (formNo == null) {
        return {'success': false, 'message': 'User not logged in.'};
      }

      var requestBody = {
        'formno': formNo,
        'services': "P",
        'rechargeno': number,
        'amount': amount,
        'opcode': operator,
      };

      print("📤 API Request => ${ApiUrls.baseUrl}?reqtype=recharge");
      print("📦 Request Body => $requestBody");

      final response = await _apiClient.dio.post(
        ApiUrls.baseUrl,
        queryParameters: {'reqtype': 'recharge'},
        data: requestBody,
      );
      print("📥 API Response => ${response.data}");

      final responseData = json.decode(response.data.toString());

      if (responseData['Status'] == 'True' &&
          responseData['Data'] is List &&
          responseData['Data'].isNotEmpty) {
        final nestedData = responseData['Data'].first;

        if (nestedData['status'] == 'SUCCESS') {
          final rechargeResponse = RechargeResponse.fromJson(nestedData);
          return {
            'success': true,
            'data': rechargeResponse,
          };
        }
      }

      final errorMessage =
          responseData['Message'] ?? 'Recharge failed. Please try again.';
      return {'success': false, 'message': errorMessage};
    } catch (e, stack) {
      print("❌ Exception => $e");
      print("🛠 StackTrace => $stack");
      return {'success': false, 'message': 'An unexpected error occurred.'};
    }
  }

  Future<Map<String, dynamic>> dthRecharge({
    required String number,
    required String amount,
    required String operator,
  }) async {
    try {
      final appCache = AppCache();
      String? formNo = await appCache.getUserFormNo();
      if (formNo == null) {
        return {'success': false, 'message': 'User not logged in.'};
      }

      var requestBody = {
        'formno': formNo,
        'services': "D",
        'rechargeno': number,
        'amount': amount,
        'opcode': operator,
      };

      final response = await _apiClient.dio.post(
        ApiUrls.baseUrl,
        queryParameters: {'reqtype': 'recharge'},
        data: requestBody,
      );
      final responseData = json.decode(response.data.toString());
      if (responseData['Status'] == 'True' &&
          responseData['Data'] is List &&
          responseData['Data'].isNotEmpty) {
        final nestedData = responseData['Data'].first;
        if (nestedData['status'] == 'SUCCESS') {
          final liveTrnId = nestedData['LivetrnId'] ?? '';
          final fullMessage =
              'Recharge Successful\nLive Transaction ID: $liveTrnId';
          return {'success': true, 'message': fullMessage};
        }
      }
      final errorMessage =
          responseData['Message'] ?? 'Recharge failed. Please try again.';
      return {'success': false, 'message': errorMessage};
    } catch (e) {
      return {'success': false, 'message': 'An unexpected error occurred.'};
    }
  }

  Future<void> getDTHCashbackShow() async {
    try {
      final response =
          await _apiClient.dio.get(ApiUrls.baseUrl, queryParameters: {
        'ReqType': 'FillUserCommissionData',
        'RetailerID': 'MA==', // Use appropriate encoded retailer ID
        'ServiceID': 'RA==',
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.data);
        cashBackShowModel = List<CashBackShowModel>.from(
          data['Data'].map((json) => CashBackShowModel.fromJson(json)),
        );
        notifyListeners();
      }
    } catch (e) {
      print("Error fetching cashback data: $e");
    }
  }

  // Future<void> getOperatorDetails(String mobileNumber) async {
  //   _operatorDetails = null;
  //   _rechargePlanList = [];
  //   notifyListeners();

  //   const String url = 'https://verifyapi.in/api/verifyOperatorDetail';
  //   final Map<String, String> headers = {
  //     'api-key': _apiKey,
  //     'Content-Type': 'application/json',
  //   };
  //   final Map<String, String> body = {
  //     "serviceNumber": mobileNumber,
  //   };

  //   try {
  //     print('Calling Operator API: $url');
  //     print('Request Headers: $headers');
  //     print('Request Body: ${json.encode(body)}');

  //     final response = await http.post(
  //       Uri.parse(url),
  //       headers: headers,
  //       body: json.encode(body),
  //     );

  //     print('Operator API Response Status Code: ${response.statusCode}');
  //     print('Operator API Response Body: ${response.body}');

  //     if (response.statusCode == 200) {
  //       final Map<String, dynamic> responseData = json.decode(response.body);
  //       if (responseData['success'] == true && responseData['data'] != null) {
  //         _operatorDetails = {
  //           'operatorId': responseData['data']['operatorId'],
  //           'operatorName': responseData['data']['operatorName'],
  //           'stateId': responseData['data']['stateId'],
  //           'stateName': responseData['data']['stateName'],
  //         };
  //         print('Successfully fetched operator details: $_operatorDetails');
  //         notifyListeners();
  //       } else {
  //         print(
  //             'Operator API call succeeded but returned an error or no data: ${responseData['message']}');
  //         _operatorDetails = null;
  //         _rechargePlanList = [];
  //         notifyListeners();
  //       }
  //     } else {
  //       print(
  //           'Operator API call failed with status code: ${response.statusCode}');
  //       _operatorDetails = null;
  //       _rechargePlanList = [];
  //       notifyListeners();
  //     }
  //   } catch (e) {
  //     if (kDebugMode) {
  //       print('Error fetching operator details: $e');
  //     }
  //     _operatorDetails = null;
  //     _rechargePlanList = [];
  //     notifyListeners();
  //   }
  // }// ✅ Step 1: Operator Details - ScrizaPay API

  // ✅ getOperatorDetails() - ScrizaPay API

  // ✅ getOperatorDetails() - ScrizaPay API

  Future<void> getOperatorDetails(String mobileNumber) async {
    _operatorDetails = null;
    _rechargePlanList = [];
    notifyListeners();

    const String url = 'https://auth.scrizapay.in/api/plan/v1/find-operator';

    try {
      print('Calling Operator API: $url');

      var request = http.MultipartRequest('POST', Uri.parse(url));
      request.fields['api_token'] = _apiKey;
      request.fields['mobile_number'] = mobileNumber;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('Response Status Code: ${response.statusCode}');
      print('Full Operator Response: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        // ✅ 'status' == 'success' aur 'details'
        if (responseData['status'] == 'success' &&
            responseData['details'] != null) {
          final data = responseData['details'];

          _operatorDetails = {
            'operatorName': data['provider_name']?.toString() ?? 'Unknown',
            'circle': data['state_name']?.toString() ?? 'Unknown',
            'operatorId': data['provider_id']?.toString() ?? '',
            'stateId': data['state_id']?.toString() ?? '',
          };

          print('Operator Found: $_operatorDetails');
        } else {
          print('API Error: ${responseData['message']}');
          _operatorDetails = null;
        }
      } else {
        print('API Failed: ${response.statusCode}');
        _operatorDetails = null;
      }
    } catch (e) {
      print('Error fetching operator: $e');
      _operatorDetails = null;
    }

    notifyListeners();
  }

// Future<void> getRechargePlans(String mobileNumber) async {
//   if (_operatorDetails == null) {
//     print('Cannot fetch plans: operator details are null.');
//     return;
//   }

//   _rechargePlanList = [];
//   notifyListeners();

//   const String url = 'https://auth.scrizapay.in/api/plan/v1/prepaid-plan2';

//   try {
//     print('Calling Plans API: $url');

//     var request = http.MultipartRequest('POST', Uri.parse(url));
//     request.fields['api_token']   = _apiKey;
//     request.fields['provider_id'] = _operatorDetails!['operatorId'] ?? '';
//     request.fields['state_id']    = _operatorDetails!['stateId']    ?? '';

//     print('Request Fields: ${request.fields}');

//     var streamedResponse = await request.send();
//     var response = await http.Response.fromStream(streamedResponse);

//     print('Plans API Status Code: ${response.statusCode}');
//     print('Plans API Full Response: ${response.body}');

//     if (response.statusCode == 200) {
//       final Map<String, dynamic> responseData = json.decode(response.body);

//       // ✅ 'status' == 'success'
//       if (responseData['status'] == 'success') {
//         final List<RechargePlan> plans = [];

//         // ✅ Actual response mein topup, roaming, etc keys hain
//         const planKeys = ['topup', 'roaming', 'data', 'sms', 'popular', 'talktime', 'full_tt'];

//         for (String key in planKeys) {
//           if (responseData[key] != null && responseData[key] is List) {
//             for (var plan in responseData[key]) {
//               plans.add(RechargePlan.fromJson(plan, key));
//             }
//           }
//         }

//         // ✅ Agar upar wale keys nahi mile toh dynamically parse karo
//         if (plans.isEmpty) {
//           responseData.forEach((key, value) {
//             if (value is List && key != 'status' && key != 'message') {
//               for (var plan in value) {
//                 if (plan is Map<String, dynamic>) {
//                   plans.add(RechargePlan.fromJson(plan, key));
//                 }
//               }
//             }
//           });
//         }

//         _rechargePlanList = plans;
//         rechargeTabList = _rechargePlanList.map((p) => p.type).toSet().toList();

//         if (rechargeTabList.isNotEmpty) {
//           filterRechargePlanList(rechargeTabList.first);
//         } else {
//           filteredRechargePlanListNew = [];
//         }

//         print('Successfully fetched ${plans.length} recharge plans.');
//         print('Tabs: $rechargeTabList');
//       } else {
//         print('Plans API Error: ${responseData['message']}');
//         _rechargePlanList = [];
//         filteredRechargePlanListNew = [];
//       }
//     } else {
//       print('Plans API Failed: ${response.statusCode}');
//       _rechargePlanList = [];
//       filteredRechargePlanListNew = [];
//     }
//   } catch (e) {
//     print('Error fetching recharge plans: $e');
//     _rechargePlanList = [];
//     filteredRechargePlanListNew = [];
//   }

//   notifyListeners();
// }

  Future<void> getRechargePlans(String mobileNumber) async {
    if (_operatorDetails == null) {
      print('Cannot fetch plans: operator details are null.');
      return;
    }

    _rechargePlanList = [];
    notifyListeners();

    const String url = 'https://auth.scrizapay.in/api/plan/v1/prepaid-plan2';

    try {
      print('Calling Plans API: $url');

      final providerId = _operatorDetails!['operatorId'] ?? '';
      final stateId = _operatorDetails!['stateId'] ?? '0';

      // ✅ state_id 0 hai toh bhi try karo - ScrizaPay handle karta hai
      var request = http.MultipartRequest('POST', Uri.parse(url));
      request.fields['api_token'] = _apiKey;
      request.fields['provider_id'] = providerId;
      request.fields['state_id'] = stateId;

      print('Request Fields: provider_id=$providerId, state_id=$stateId');

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('Plans API Status Code: ${response.statusCode}');
      print('Plans API Full Response: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData['status'] == 'success') {
          final List<RechargePlan> plans = [];

          // ✅ Dynamically saari list keys parse karo
          responseData.forEach((key, value) {
            if (value is List && key != 'status' && key != 'message') {
              for (var plan in value) {
                if (plan is Map<String, dynamic>) {
                  plans.add(RechargePlan.fromJson(plan, key));
                }
              }
            }
          });

          _rechargePlanList = plans;
          rechargeTabList =
              _rechargePlanList.map((p) => p.type).toSet().toList();

          if (rechargeTabList.isNotEmpty) {
            filterRechargePlanList(rechargeTabList.first);
          } else {
            filteredRechargePlanListNew = [];
          }

          print(
              'Successfully fetched ${plans.length} plans. Tabs: $rechargeTabList');
        } else {
          print('Plans API Error: ${responseData['message']}');
          _rechargePlanList = [];
          filteredRechargePlanListNew = [];
        }
      } else {
        print('Plans API Failed: ${response.statusCode}');
        _rechargePlanList = [];
        filteredRechargePlanListNew = [];
      }
    } catch (e) {
      print('Error fetching recharge plans: $e');
      _rechargePlanList = [];
      filteredRechargePlanListNew = [];
    }

    notifyListeners();
  }

// ✅ filterRechargePlanList()
  void filterRechargePlanList(String tab) {
    filteredRechargePlanListNew =
        _rechargePlanList.where((plan) => plan.type == tab).toList();
    notifyListeners();
  }

// ✅ getRechargePlan() - Dio version (fixed)
  Future<dynamic> getRechargePlan({
    required String number,
    required String operatorId,
    required String stateId,
  }) async {
    _isLoading = true;
    notifyListeners();

    const String url = 'https://auth.scrizapay.in/api/plan/v1/prepaid-plan2';

    try {
      final formData = FormData.fromMap({
        'api_token': _apiKey,
        'provider_id': operatorId,
        'state_id': stateId,
      });

      print('Calling Plans API (Dio): $url');

      // ✅ Fix: _apiClient.dio.post() - dio correctly use ho raha hai
      final response = await _apiClient.dio.post(url, data: formData);

      print('Dio API Response: ${response.data}');

      final Map<String, dynamic> responseData =
          response.data is String ? json.decode(response.data) : response.data;

      if (response.statusCode == 200 && responseData['Status'] == true) {
        final dynamic rawData = responseData['Data'];
        final List<RechargePlan> plans = [];

        if (rawData is List) {
          for (var plan in rawData) {
            plans.add(RechargePlan.fromJson(
                plan, plan['category']?.toString() ?? 'All'));
          }
        } else if (rawData is Map) {
          rawData.forEach((category, planList) {
            if (planList is List) {
              for (var plan in planList) {
                plans.add(RechargePlan.fromJson(plan, category));
              }
            }
          });
        }

        _rechargePlanList = plans;
        rechargeTabList =
            _rechargePlanList.map((plan) => plan.type).toSet().toList();

        if (rechargeTabList.isNotEmpty) {
          filterRechargePlanList(rechargeTabList.first);
        } else {
          // ✅ Fix: filteredRechargePlanListNew use karo
          filteredRechargePlanListNew = [];
        }

        notifyListeners();
        return responseData;
      }
    } on DioError catch (e) {
      print('Dio Error: ${e.response?.data}');
      if (e.response != null) return e.response!.data;
    } catch (e) {
      print('Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return null;
  }

// ✅ clearPlansAndOperator()
  void clearPlansAndOperator() {
    _operatorDetails = null;
    _rechargePlanList = [];
    filteredRechargePlanListNew = [];
    rechargeTabList = [];
    notifyListeners();
  }

  List<CashbackModel> cashback = List.empty(growable: true);

  Future<dynamic> fetchBankName() async {
    _isLoading = true;
    notifyListeners();

    final response =
        await _apiClient.dio.get(ApiUrls.baseUrl, queryParameters: {
      'ReqType': 'FillBank',
    });
    var data = json.decode(response.data);
    if (response.statusCode == 200) {
      selectBankModel = await List.castFrom(data['Data'].map((e) {
        return SelectBankModel.fromJson(e);
      }).toList());
    }
    _isLoading = false;
    notifyListeners();
    return data;
  }

  Future<void> getBankDetailAllDataShow() async {
    _isLoading = true;
    notifyListeners();

    var formno = await cache.getUserFormNo();

    // Print the userId to the console
    print('User ID hhh: $formno'); // This will print the userId in the console

    try {
      final response = await _apiClient.dio.get(
        ApiUrls.baseUrl,
        queryParameters: {
          'ReqType': 'FillDetailBank',
          'FormNo': formno, // Using the userId here
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.data);

        if (responseData['Data'] != null) {
          addBankDetailshowDataModel = List<AddBankDetailshowDataModel>.from(
            responseData['Data']
                .map((e) => AddBankDetailshowDataModel.fromJson(e)),
          );

          addBankDetailshowDataModel.forEach((detail) {
            print('Bank Name: ${detail.bankName}');
            print('Account Number: ${detail.accNo}');
          });
        } else {
          print("No data available");
        }
      } else {
        print("API Error: ${response.statusCode} ${response.statusMessage}");
      }
    } catch (e) {
      print("Error fetching bank details: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateBankDetails({
    required String bankId,
    required String branchName,
    required String accountNo,
    required String ifscCode,
    required String beneficiaryName,
    required String panCard,
  }) async {
    _isLoading = true;
    notifyListeners();

    print('Bank ID: $bankId');
    print('Branch Name: $branchName');
    print('Account No: $accountNo');
    print('IFSC Code: $ifscCode');
    print('Beneficiary Name: $beneficiaryName');
    print('PAN Card: $panCard');
    var formno = await cache.getUserFormNo();
    try {
      final response =
          await _apiClient.dio.get(ApiUrls.baseUrl, queryParameters: {
        'ReqType': 'Fillbankdetailsubmit',
        'Id': 'MA==',
        'Mobileno': 'OTgyOTg5ODI5OA==',
        'formNo': formno,
        'BankID': base64.encode(utf8.encode(bankId)),
        'BranchName': base64.encode(utf8.encode(branchName)),
        'AccNo': base64.encode(utf8.encode(accountNo)),
        'IFSCCode': base64.encode(utf8.encode(ifscCode)),
        'BenificaryName': base64.encode(utf8.encode(beneficiaryName)),
        'Mode': 'MA==',
        'UserID': 'NTE0MzY5MDU=',
        'PanCardno': base64.encode(utf8.encode(panCard)),
      });

      print('Response Status: ${response.statusCode}');
      print('Response Data: ${response.data}');

      var data = json.decode(response.data);

      if (response.statusCode == 200 && data['Status'] == 'True') {
        print('Bank details updated successfully');

        Fluttertoast.showToast(
          msg: data['Message'] ?? 'Successfully updated bank details.',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
        );
      } else {
        throw Exception('Failed to update bank details');
      }
    } catch (e) {
      print('Error: $e');

      Fluttertoast.showToast(
        msg: "Error updating bank details.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> getReferralLink(String idNo) async {
    final url = Uri.parse(
        "https://mysvn.in/Dashboard/API/RechargeAPI.aspx?reqtype=referrallink");

    final body = jsonEncode({"idno": idNo});

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['Status'].toString().toLowerCase() == "true") {
          return data['Message']; // URL return karega
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  List<DepositDetailModel> depositDetailModel = List.empty(growable: true);
  Future<dynamic> getDepositFundDetails() async {
    _isLoading = true;
    notifyListeners();
    var formno = await cache.getUserFormNo();

    final response =
        await _apiClient.dio.get(ApiUrls.baseUrl, queryParameters: {
      'ReqType': 'DepositeRequestDetails',
      'formNo': formno,
    });

    if (response.statusCode == 200) {
      final data = json.decode(response.data);
      depositDetailModel = (data['Data'] as List<dynamic>)
          .map((e) => DepositDetailModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception("Failed to load deposit details");
    }

    _isLoading = false;
    notifyListeners();
  }

  List<BeneficaryModel> beneficiaryModel = List.empty(growable: true);
  Future<dynamic> getBeneficiary() async {
    _isLoading = true;
    notifyListeners();

    var formno = await cache.getUserFormNo();

    final response =
        await _apiClient.dio.get(ApiUrls.baseUrl, queryParameters: {
      'ReqType': 'WithdrawalBeneficary',
      'FormNo': formno,
    });

    var data = json.decode(response.data);

    // Print full response data to console
    print("Response Data: $data");

    if (response.statusCode == 200) {
      beneficiaryModel = await List.castFrom(data['Data'].map((e) {
        return BeneficaryModel.fromJson(e);
      }).toList());
    }

    _isLoading = false;
    notifyListeners();

    return data;
  }

  List<WithdrawalDetailModel> withdrawalDetailModel =
      List.empty(growable: true);
  Future<dynamic> getWithdrawalFundDetails() async {
    _isLoading = true;
    notifyListeners();
    var formno = await cache.getUserFormNo();

    final response =
        await _apiClient.dio.get(ApiUrls.baseUrl, queryParameters: {
      'ReqType': 'WithdrawalReqDetails',
      'formNo': formno,
    });
    var data = json.decode(response.data);
    if (response.statusCode == 200) {
      final data = json.decode(response.data);
      withdrawalDetailModel = (data['Data'] as List<dynamic>)
          .map((e) => WithdrawalDetailModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception("Failed to load withdrawal details");
    }
    _isLoading = false;
    notifyListeners();
    return data;
  }

  List<BankDetailShowModel> bankDetailShowModel = List.empty(growable: true);
  Future<void> getBankDetailShow() async {
    _isLoading = true;
    notifyListeners();
    var formno = await cache.getUserFormNo();
    try {
      final response =
          await _apiClient.dio.get(ApiUrls.baseUrl, queryParameters: {
        'ReqType': 'FillDetailBank',
        'FormNo': formno,
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.data);
        if (data['Data'] != null) {
          bankDetailShowModel = List<BankDetailShowModel>.from(
            data['Data'].map((e) => BankDetailShowModel.fromJson(e)),
          );
        }
      } else {
        // Handle API errors
        print("Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching bank details: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<dynamic> submitFundRequest({
    required String bankName,
    required String amount,
    required String bankID,
    required String date,
    required String imageCode, // Now accepts Base64 string
    required String transNo,
  }) async {
    try {
      print("Starting submitFundRequest...");

      _isLoading = true;
      notifyListeners();

      // Retrieve user ID
      var formno = await cache.getUserFormNo();
      print("User ID (FormNo): $formno");

      // Create the JSON data to be sent with the file
      final requestData = {
        'request': [
          {
            'formno': formno,
            'reqamount': amount,
            'depositedate': date,
            'bankname': bankName,
            'bankid': bankID,
            'transno': transNo,
            'receiptimage': imageCode, // Pass the Base64 string
          }
        ]
      };

      print("Sending request with Raw Body:");
      print(requestData);

      final response = await _apiClient.dio.post(
        "https://mysvn.in/Dashboard/API/RechargeAPI.aspx?reqtype=fundrequest",
        data: requestData, // Pass the Map directly
      );

      print("Raw API Response: ${response.data}");
      final rawResponse = response.data;

      Map<String, dynamic> data;

      // Check if the response is a non-empty string before decoding
      if (rawResponse is String && rawResponse.isNotEmpty) {
        data = jsonDecode(rawResponse); // Handle plain string response
      } else if (rawResponse is Map<String, dynamic>) {
        data = rawResponse; // Handle JSON object
      } else {
        // If the response is empty or unexpected, handle it gracefully
        print(
            "Warning: Received empty or unexpected response from API. Assuming success.");
        data = {
          'Status': 'True',
          'Message': 'Request submitted successfully!',
        };
      }

      print("Parsed Response: $data");

      _isLoading = false;
      notifyListeners();
      return data; // Return the parsed response
    } catch (e) {
      print("Error in submitFundRequest: $e");

      _isLoading = false;
      return {
        'Status': 'False',
        'Message': 'An error occurred. Please try again.',
      };
    }
  }

  Future<Map<String, dynamic>> validateIdNo({
    required String idNo,
  }) async {
    try {
      print("Starting validateIdNo...");

      final requestData = {
        'idno': idNo,
      };

      print("Sending ID validation request with Raw Body:");
      print(requestData);

      final response = await _apiClient.dio.post(
        "https://mysvn.in/Dashboard/API/RechargeAPI.aspx?reqtype=validateid",
        data: requestData, // Pass the Map directly
      );

      print("Raw API Response: ${response.data}");
      final rawResponse = response.data;
      Map<String, dynamic> data;

      if (rawResponse.isNotEmpty) {
        data = jsonDecode(rawResponse);
      } else {
        data = {
          'Status': 'False',
          'Message': 'Received empty response from API.',
        };
      }

      print("Parsed ID Validation Response: $data");
      return data;
    } catch (e) {
      print("Error in validateIdNo: $e");
      return {
        'Status': 'False',
        'Message': 'An error occurred during ID validation.',
      };
    }
  }

  Future<Map<String, dynamic>> submitFundtransfer({
    required String amount,
    required String idNo,
    required String remark,
  }) async {
    try {
      print("Starting submitFundRequest...");

      _isLoading = true;

      // Retrieve user ID
      var formno = await cache.getUserFormNo();
      print("User ID (FormNo): $formno");

      // Create the JSON data to be sent with the file

      final requestData = {
        'request': [
          {
            'formno': formno,
            'amount': amount,
            'idno': idNo,
            'remark': remark,
          }
        ]
      };

      print("Sending request with Raw Body:");
      print(requestData);

      // Fix: Pass the URL directly as a String instead of parsing it to a Uri

      final response = await _apiClient.dio.post(
        "https://mysvn.in/Dashboard/API/RechargeAPI.aspx?reqtype=fundtransfer",
        data: requestData,

        // Pass the Map directly
      );

      print("Raw API Response: ${response.data}");
      final rawResponse = response.data;

      Map<String, dynamic> data;

      if (rawResponse.isNotEmpty) {
        data = jsonDecode(rawResponse);
      } else {
        print(
            "Warning: Received empty or unexpected response from API. Assuming success.");
        data = {
          'Status': 'True',
          'Message': 'Request submitted successfully!',
        };
      }

      print("Parsed Response: $data");

      _isLoading = false;
      return data;
    } catch (e) {
      print("Error in submitFundRequest: $e");
      _isLoading = false;
      return {
        'Status': 'False',
        'Message': 'An error occurred. Please try again.',
      };
    }
  }

  Future<Map<String, dynamic>> fundWithdraw({
    required String amount,
    required String remark,
  }) async {
    try {
      print("Starting submitFundRequest...");

      _isLoading = true;

      // Retrieve user ID

      var formno = await cache.getUserFormNo();
      print("User ID (FormNo): $formno");

      // Create the JSON data to be sent with the file

      final requestData = {
        'request': [
          {
            'formno': formno,
            'amount': amount,
            'remark': remark,
          }
        ]
      };

      print("Sending request with Raw Body:");
      print(requestData);

      // Fix: Pass the URL directly as a String instead of parsing it to a Uri

      final response = await _apiClient.dio.post(
        "https://mysvn.in/Dashboard/API/RechargeAPI.aspx?reqtype=fundwithdrawal",
        data: requestData,

        // Pass the Map directly
      );

      print("Raw API Response: ${response.data}");
      final rawResponse = response.data;

      Map<String, dynamic> data;

      if (rawResponse.isNotEmpty) {
        data = jsonDecode(rawResponse);
      } else {
        print(
            "Warning: Received empty or unexpected response from API. Assuming success.");
        data = {
          'Status': 'True',
          'Message': 'Withdraw submitted successfully!',
        };
      }

      print("Parsed Response: $data");

      _isLoading = false;
      return data;
    } catch (e) {
      print("Error in submitWithdraw: $e");
      _isLoading = false;
      return {
        'Status': 'False',
        'Message': 'An error occurred. Please try again.',
      };
    }
  }

  List<PaymodeModel> payMode = List.empty(growable: true);
  Future<dynamic> getPayModeList() async {
    _isLoading = true;
    notifyListeners();

    final response =
        await _apiClient.dio.get(ApiUrls.baseUrl, queryParameters: {
      'ReqType': 'LoadPaymode',
    });
    var data = json.decode(response.data);
    if (response.statusCode == 200) {
      payMode = await List.castFrom(data['Data'].map((e) {
        return PaymodeModel.fromJson(e);
      }).toList());
    }
    print(payMode);
    _isLoading = false;
    notifyListeners();
    return data;
  }

  List<BankDetailModel> bankDetail = List.empty(growable: true);
  Future<dynamic> getBankDetailList() async {
    _isLoading = true;
    notifyListeners();

    final response =
        await _apiClient.dio.get(ApiUrls.baseUrl, queryParameters: {
      'ReqType': 'LoadCompanyBankDetail',
    });
    var data = json.decode(response.data);
    if (response.statusCode == 200) {
      bankDetail = await List.castFrom(data['Data'].map((e) {
        return BankDetailModel.fromJson(e);
      }).toList());
    }
    print(bankDetail);
    _isLoading = false;
    notifyListeners();
    return data;
  }

  List<UpiDetailModel> upiDetail = List.empty(growable: true);
  List<FundBankListModel> fundBankListModel = List.empty(growable: true);
  Future<dynamic> getBankList() async {
    _isLoading = true;
    notifyListeners();

    final response =
        await _apiClient.dio.get(ApiUrls.baseUrl, queryParameters: {
      'reqtype': 'bankdetails',
    });
    var data = json.decode(response.data);
    if (response.statusCode == 200) {
      fundBankListModel = await List.castFrom(data['Data'].map((e) {
        return FundBankListModel.fromJson(e);
      }).toList());
    }
    print(fundBankListModel);
    _isLoading = false;
    notifyListeners();
    return data;
  }
}
