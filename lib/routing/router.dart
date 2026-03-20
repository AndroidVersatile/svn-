import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:uonly_app/Screens/Login/login_screen.dart';
import 'package:uonly_app/Screens/Profile_screen/add_bank_detail_screen.dart';
import 'package:uonly_app/Screens/Profile_screen/cashback_report.dart';
import 'package:uonly_app/Screens/Profile_screen/changepassword_screen.dart';
import 'package:uonly_app/Screens/Profile_screen/kyc_screen.dart';
import 'package:uonly_app/Screens/Profile_screen/updatedprofile_screen.dart';
import '../Screens/Login/home_screen.dart';
import '../Screens/Login/login_member_panel.dart';
import '../Screens/Login/sign_screen.dart';
import '../Screens/Login/webview_screen_memberpanel.dart';
import '../Screens/Profile_screen/upgradeid_screen.dart';
import '../Screens/Profile_screen/wallet_statement.dart';
import '../Screens/Recharge_Screen/bbps_recharge.dart';
import '../Screens/Recharge_Screen/dth_recharge_screen.dart';
import '../Screens/Recharge_Screen/electricity.dart';
import '../Screens/Recharge_Screen/insuranse_screen.dart';
import '../Screens/Recharge_Screen/money_transfer_screen.dart';
import '../Screens/Recharge_Screen/recharge_detail_creen.dart';
import '../Screens/Recharge_Screen/recharge_detail_screen_second.dart';
import '../Screens/Recharge_Screen/recharge_plan_screen.dart';
import '../Screens/Recharge_Screen/recharge_success.dart';
import '../Screens/Recharge_Screen/refer_earn_screen.dart';
import '../Screens/Recharge_Screen/reward_screen.dart';
import '../Screens/Transction history/transaction_history.dart';
import '../Screens/cashback_history.dart';
import '../Screens/customer_selection.dart';
import '../Screens/customnavbar_screen.dart';
import '../Screens/fund_report_screen.dart';
import '../Screens/fund_request_screen.dart';
import '../Screens/fund_transfer_screen.dart';
import '../Screens/notification_screen.dart';
import '../Screens/receivemoney_screen.dart';
import '../Screens/recharge_report_screen.dart';
import '../Screens/scantopay_screen.dart';
import '../Screens/sendmoney_screen.dart';
import '../Screens/splash_screen.dart';
import '../Screens/swallet_screen.dart';
import '../Screens/wallet_screen.dart';
import '../Screens/withdraw_screen.dart';
import '../models/recharge_model.dart';
import '../models/user_model.dart';
import '../widgets/error_utils.dart';
import 'app_pages.dart';

GoRouter buildRouter(BuildContext context, String initialRoute) {
  final router = GoRouter(
    initialLocation: initialRoute,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: AppPages.splashPath,
        name: AppPages.splashPath,
        builder: (context, state) {
          return SplashScreen();
        },
      ),
      GoRoute(
        path: AppPages.customerselection,
        name: AppPages.customerselection,
        builder: (context, state) {
          return CustomerSelectionScreen();
        },
      ),
      GoRoute(
        path: AppPages.login,
        name: AppPages.login,
        builder: (context, state) {
          return LoginScreen();
        },
      ),
      GoRoute(
        path: AppPages.loginmemeber,
        name: AppPages.loginmemeber,
        builder: (context, state) {
          return LoginMemberPanelScreen();
        },
      ),
      GoRoute(
        path: AppPages.webviewScreen,
        name: AppPages.webviewScreen,
        builder: (context, state) {
          final url = state.extra as String;
          return WebViewScreen(url: url); // <-- Pass the required url
        },
      ),
      GoRoute(
        path: AppPages.signscreen,
        name: AppPages.signscreen,
        builder: (context, state) {
          return SignupScreen();
        },
      ),
      GoRoute(
        path: AppPages.CustomBottomNavBar,
        name: AppPages.CustomBottomNavBar,
        builder: (context, state) {
          return const CustomBottomNavBar();
        },
      ),
      GoRoute(
        path: AppPages.sendmoneyscreen,
        name: AppPages.sendmoneyscreen,
        builder: (context, state) {
          return SendMoneyScreen();
        },
      ),
      GoRoute(
        path: AppPages.scantopayscreen,
        name: AppPages.scantopayscreen,
        builder: (context, state) {
          return ScantoPayScreen();
        },
      ),
      GoRoute(
        path: AppPages.receivemoneyscreen,
        name: AppPages.receivemoneyscreen,
        builder: (context, state) {
          return ReceiveMoneyScreen();
        },
      ),
      GoRoute(
        path: AppPages.homescreen,
        name: AppPages.homescreen,
        builder: (context, state) {
          return HomeScreen();
        },
      ),
      GoRoute(
        path: AppPages.HistoryScreen,
        name: AppPages.HistoryScreen,
        builder: (context, state) {
          return HistoryScreen();
        },
      ),
      GoRoute(
        path: AppPages.walletStatement,
        name: AppPages.walletStatement,
        builder: (context, state) {
          return WalletStatementScreen();
        },
      ),
      GoRoute(
        path: AppPages.changepasswordscreen,
        name: AppPages.changepasswordscreen,
        builder: (context, state) {
          return ChangePasswordScreen();
        },
      ),
      GoRoute(
        path: AppPages.kycscreen,
        name: AppPages.kycscreen,
        builder: (context, state) {
          return KycUpdateScreen();
        },
      ),
      GoRoute(
        path: AppPages.rechargePlan,
        name: AppPages.rechargePlan,
        builder: (context, state) {
          return RechargePlanScreen();
        },
      ),

      GoRoute(
        path: AppPages.rechargePlanSecond,
        name: AppPages.rechargePlanSecond,
        builder: (context, state) {
          return RechargePlanScreenSecond();
        },
      ),
      // GoRoute(
      //   path: AppPages.rechargePlanDetail,
      //   name: AppPages.rechargePlanDetail,
      //   builder: (context, state) {
      //     // Extract the data from the 'extra' parameter
      //     final extra = state.extra as Map<String, dynamic>;
      //     final plan = extra['plan'] as RechargePlan;
      //     final mobileNumber = extra['mobileNumber'] as String;
      //     final operatorDetails = extra['operatorDetails'] as Map<String, dynamic>;

      //     return RechargeDetailScreen(
      //       plan: plan,
      //       mobileNumber: mobileNumber,
      //       operatorDetails: operatorDetails,
      //     );
      //   },
      // ),

GoRoute(
  path: AppPages.rechargePlanDetail,
  name: AppPages.rechargePlanDetail,
  builder: (context, state) {
    final extra = state.extra as Map<String, dynamic>;
    final plan = extra['plan'] as RechargePlan;
    final mobileNumber = extra['mobileNumber'] as String;
    final operatorDetails = extra['operatorDetails'] as Map<String, dynamic>;
    final operatorCode = extra['operatorCode'] as String? ?? ''; // ✅ Add this

    return RechargeDetailScreen(
      plan: plan,
      mobileNumber: mobileNumber,
      operatorDetails: operatorDetails,
      operatorCode: operatorCode, // ✅ Pass karo
    );
  },
),

      GoRoute(
        path: AppPages.dthRecharge,
        name: AppPages.dthRecharge,
        builder: (context, state) {
          return DthRechargeScreen();
        },
      ),
      GoRoute(
        path: AppPages.electricityScreen,
        name: AppPages.electricityScreen,
        builder: (context, state) {
          return ElectricityScreen();
        },
      ),
      GoRoute(
        path: AppPages.notificationscreen,
        name: AppPages.notificationscreen,
        builder: (context, state) {
          return NotificationScreen();
        },
      ),
      GoRoute(
        path: AppPages.CashbackHistory,
        name: AppPages.CashbackHistory,
        builder: (context, state) {
          return CashbackHistory();
        },
      ),
      GoRoute(
        path: AppPages.RechargeReportScreen,
        name: AppPages.RechargeReportScreen,
        builder: (context, state) {
          return RechargeReportScreen();
        },
      ),
      GoRoute(
        path: AppPages.referearnScreen,
        name: AppPages.referearnScreen,
        builder: (context, state) {
          return ReferEarnScreen();
        },
      ),
      GoRoute(
        path: AppPages.withdrawRequestFormScreen,
        name: AppPages.withdrawRequestFormScreen,
        builder: (context, state) {
          return WithdrawScreen();
        },
      ),
      GoRoute(
        path: AppPages.rewardScreen,
        name: AppPages.rewardScreen,
        builder: (context, state) {
          return RewardScreen();
        },
      ),
      GoRoute(
        path: AppPages.bbpsScreen,
        name: AppPages.bbpsScreen,
        builder: (context, state) {
          return BbpsRecharge();
        },
      ),
      GoRoute(
        path: AppPages.insuranseScreen,
        name: AppPages.insuranseScreen,
        builder: (context, state) {
          return InsuranseScreen();
        },
      ),
      GoRoute(
        path: AppPages.moneytransferScreen,
        name: AppPages.moneytransferScreen,
        builder: (context, state) {
          return MoneyTransferScreen();
        },
      ),
      GoRoute(
        path: AppPages.updatedprofile,
        name: AppPages.updatedprofile,
        builder: (context, state) {
          return UpdatedHistoryScreen();
        },
      ),
      GoRoute(
        path: AppPages.upgradeid,
        name: AppPages.upgradeid,
        builder: (context, state) {
          return UpgradeidScreen();
        },
      ),
      GoRoute(
        path: AppPages.addbankscreen,
        name: AppPages.addbankscreen,
        builder: (context, state) {
          return AddBankDetailScreen();
        },
      ),
      GoRoute(
        path: AppPages.walletscreen,
        name: AppPages.walletscreen,
        builder: (context, state) {
          return WalletScreen();
        },
      ),
      GoRoute(
        path: AppPages.swalletscreen,
        name: AppPages.swalletscreen,
        builder: (context, state) {
          return SwalletScreen();
        },
      ),
      GoRoute(
        path: AppPages.fundRequest,
        name: AppPages.fundRequest,
        builder: (context, state) {
          return FundRequestScreen();
        },
      ),
      GoRoute(
        path: AppPages.fundReport,
        name: AppPages.fundReport,
        builder: (context, state) {
          return FundReportScreen();
        },
      ),
      GoRoute(
        path: AppPages.mpinVerification,
        name: AppPages.mpinVerification,


        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return MpinVerificationScreen(
            mobile: data['mobile'],
            amount: data['amount'],
            operatorCode: data['operatorCode'],
          );
        },
      ),
      GoRoute(
        path: AppPages.mpinVerificationFund,
        name: AppPages.mpinVerificationFund,
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return MpinVerificationScreenFund(requestData: data);
        },
      ),
      GoRoute(
        path: AppPages.mpinVerificationFundTransfer,
        name: AppPages.mpinVerificationFundTransfer,
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return MpinVerificationScreenFundTransfer(transferData: data);
        },
      ),
      // GoRoute(
      //   path: AppPages.mpinVerificationDth, // Add the new route
      //   name: AppPages.mpinVerificationDth,

      //   builder: (context, state) {
      //     final data = state.extra as Map<String, dynamic>;
      //     return 
      //     MpinVerificationScreenDth(
      //       number: data['number'],
      //       amount: data['amount'],
      //       operatorCode: data['operatorCode'],
      //     );
      //   },
      // ),
      GoRoute(
        path: AppPages.fundTransfer,
        name: AppPages.fundTransfer,
        builder: (context, state) {
          return FundTransferScreen();
        },
      ),
      GoRoute(
        path: AppPages.changePassword,
        name: AppPages.changePassword,
        builder: (context, state) {
          return ChangePasswordScreen();
        },
      ),
      GoRoute(
        path: AppPages.rechargesuccessscreen,
        name: AppPages.rechargesuccessscreen,
        builder: (context, state) {
          final rechargeData = state.extra as RechargeResponse;
          return RechargeSuccessScreen(
            rechargeData: rechargeData,
          );
        },
      ),
    ],
  );
  return router;
}
