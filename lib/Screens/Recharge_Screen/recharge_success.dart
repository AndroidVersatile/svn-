import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uonly_app/routing/app_pages.dart';
import '../../models/recharge_model.dart';
import '../../providers/loginProvider.dart';

class RechargeSuccessScreen extends StatefulWidget {
  final RechargeResponse rechargeData;

  const RechargeSuccessScreen({super.key, required this.rechargeData});

  @override
  State<RechargeSuccessScreen> createState() => _RechargeSuccessScreenState();
}

// class _RechargeSuccessScreenState extends State<RechargeSuccessScreen> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _handleRefresh();
//     });
//   }
//
//   Future<void> _handleRefresh() async {
//     final provider = Provider.of<ProviderScreen>(context, listen: false);
//     await provider.fetchUserData();
//     await provider.fetchWalletBalance();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<ProviderScreen>(context);
//     final walletBalance = provider.walletBalance;
//     const Color primaryColor = Color(0xFF6A40F0);
//     const Color secondaryColor = Color(0xFFA05FF0);
//
//     return Scaffold(
//       backgroundColor: Colors.transparent,
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.close, color: Colors.white),
//           onPressed: () => Navigator.of(context).pop(),
//         ),
//         title: const Text(
//           'Recharge & Bill Pay',
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//         ),
//         centerTitle: true,
//       ),
//       body: Stack(
//         children: [
//           // Gradient background
//           Container(
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [secondaryColor, primaryColor],
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//               ),
//             ),
//           ),
//           // Optional background pattern
//           Positioned.fill(
//             child: Opacity(
//               opacity: 0.2,
//               child: Image.asset(
//                 'assets/conflict_pattern.jpg',
//                 fit: BoxFit.cover,
//                 repeat: ImageRepeat.repeat,
//                 colorBlendMode: BlendMode.overlay,
//                 color: Colors.white.withOpacity(0.1),
//               ),
//             ),
//           ),
//           SafeArea(
//             child: SingleChildScrollView(
//               child: Container(
//                 margin:
//                     const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(20),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.1),
//                       blurRadius: 20,
//                       offset: const Offset(0, 10),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     // Top success icon & operator
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.symmetric(vertical: 25),
//                       decoration: BoxDecoration(
//                         color: primaryColor.withOpacity(0.1),
//                         borderRadius: const BorderRadius.only(
//                           topLeft: Radius.circular(20),
//                           topRight: Radius.circular(20),
//                         ),
//                       ),
//                       child: Column(
//                         children: [
//                           const Icon(
//                             Icons.check_circle,
//                             color: primaryColor,
//                             size: 60,
//                           ),
//                           const SizedBox(height: 15),
//                           Text(
//                             widget.rechargeData.operator,
//                             style: const TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                               color: primaryColor,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     // Main content
//                     Padding(
//                       padding: const EdgeInsets.all(24),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.stretch,
//                         children: [
//                           const Text(
//                             'Recharge Successful!',
//                             textAlign: TextAlign.center,
//                             style: TextStyle(
//                               fontSize: 22,
//                               fontWeight: FontWeight.bold,
//                               color: Color(0xFF6A40F0),
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           Text(
//                             '₹${widget.rechargeData.amount} has been successfully recharged.',
//                             textAlign: TextAlign.center,
//                             style: const TextStyle(
//                               fontSize: 16,
//                               color: Colors.black54,
//                             ),
//                           ),
//                           const SizedBox(height: 40),
//                           // Amount Paid Card
//                           Container(
//                             padding: const EdgeInsets.symmetric(vertical: 20),
//                             decoration: BoxDecoration(
//                               color: primaryColor.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(16),
//                             ),
//                             child: Column(
//                               children: [
//                                 const Text(
//                                   'Amount Paid',
//                                   style: TextStyle(
//                                     fontSize: 14,
//                                     color: Colors.black54,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Text(
//                                   '₹${widget.rechargeData.amount}',
//                                   style: const TextStyle(
//                                     fontSize: 32,
//                                     fontWeight: FontWeight.bold,
//                                     color: Color(0xFF6A40F0),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(height: 30),
//
//                           // Cashback
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 16, vertical: 18),
//                             decoration: BoxDecoration(
//                               color: primaryColor.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(16),
//                               border: Border.all(
//                                   color: primaryColor.withOpacity(0.3),
//                                   width: 1),
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 const Icon(Icons.star,
//                                     color: primaryColor, size: 24),
//                                 const SizedBox(width: 10),
//                                 Text(
//                                   'CashBack: ₹${widget.rechargeData.cashback.toStringAsFixed(2)}',
//                                   style: const TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                     color: primaryColor,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           // SWallet
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 16, vertical: 18),
//                             decoration: BoxDecoration(
//                               color: primaryColor.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(16),
//                               border: Border.all(
//                                   color: primaryColor.withOpacity(0.3),
//                                   width: 1),
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 const Icon(Icons.account_balance_wallet,
//                                     color: primaryColor, size: 24),
//                                 const SizedBox(width: 10),
//                                 Text(
//                                   'S-Wallet CashBack: ₹${widget.rechargeData.sWalletCashBack.toStringAsFixed(2)}',
//                                   style: const TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//                                     color: primaryColor,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 16, vertical: 18),
//                             decoration: BoxDecoration(
//                               color: primaryColor.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(16),
//                               border: Border.all(
//                                   color: primaryColor.withOpacity(0.3),
//                                   width: 1),
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 const Icon(Icons.account_balance_wallet,
//                                     color: primaryColor, size: 24),
//                                 const SizedBox(width: 10),
//                                 Text(
//                                   'E-Wallet CashBack: ₹${widget.rechargeData.eWalletCashBack.toStringAsFixed(2)}',
//                                   style: const TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//                                     color: primaryColor,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//
//                           const SizedBox(height: 40),
//                           // Done button
//                           SizedBox(
//                             height: 50,
//                             child: Container(
//                               decoration: BoxDecoration(
//                                 gradient: const LinearGradient(
//                                   colors: [
//                                     Color(0xFFA05FF0),
//                                     Color(0xFF6A40F0)
//                                   ],
//                                   begin: Alignment.topLeft,
//                                   end: Alignment.bottomRight,
//                                 ),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: ElevatedButton(
//                                 onPressed: () => context
//                                     .pushNamed(AppPages.CustomBottomNavBar),
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.transparent,
//                                   shadowColor: Colors.transparent,
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(12),
//                                   ),
//                                   elevation: 0,
//                                 ),
//                                 child: const Text(
//                                   'Done',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
class _RechargeSuccessScreenState extends State<RechargeSuccessScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleRefresh();
    });
  }

  Future<void> _handleRefresh() async {
    final provider = Provider.of<ProviderScreen>(context, listen: false);
    await provider.fetchUserData();
    await provider.fetchWalletBalance();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProviderScreen>(context);
    final walletBalance = provider.walletBalance;
    const Color primaryColor = Color(0xFF6A40F0);
    const Color secondaryColor = Color(0xFFA05FF0);

    // Get the current date and format it
    final String formattedDate = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Recharge & Bill Pay',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [secondaryColor, primaryColor],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Optional background pattern
          Positioned.fill(
            child: Opacity(
              opacity: 0.2,
              child: Image.asset(
                'assets/conflict_pattern.jpg',
                fit: BoxFit.cover,
                repeat: ImageRepeat.repeat,
                colorBlendMode: BlendMode.overlay,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Container(
                margin:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Top success icon & operator
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 25),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Column(
                        children: [
                         Container(
                          height: 120,
                          decoration: BoxDecoration(
                            image: DecorationImage(image: AssetImage("assets/logoo.png"),fit: BoxFit.contain)
                            
                          ),
                          child: Column(
                            children: [
                               const Icon(
                            Icons.check_circle,
                            color: primaryColor,
                            size: 60,
                          ),
                       

                          const SizedBox(height: 15),
                          Text(
                            widget.rechargeData.operator,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                            ],
                          ),
                         ),
                    // Main content
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Recharge Successful!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6A40F0),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '₹${widget.rechargeData.amount} has been successfully recharged.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 12), // Added space
                          Text(
                            formattedDate,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey, // Make the date a bit subtle
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Amount Paid Card
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'Amount Paid',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '₹${widget.rechargeData.amount}',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF6A40F0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),

                          // Cashback
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 18),
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: primaryColor.withOpacity(0.3),
                                  width: 1),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.star,
                                    color: primaryColor, size: 24),
                                const SizedBox(width: 10),
                                Text(
                                  'CashBack: ₹${widget.rechargeData.cashback.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          // SWallet
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 18),
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: primaryColor.withOpacity(0.3),
                                  width: 1),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.account_balance_wallet,
                                    color: primaryColor, size: 24),
                                const SizedBox(width: 10),
                                Text(
                                  'S-Wallet CashBack: ₹${widget.rechargeData.sWalletCashBack.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 18),
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: primaryColor.withOpacity(0.3),
                                  width: 1),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.account_balance_wallet,
                                    color: primaryColor, size: 24),
                                const SizedBox(width: 10),
                                Text(
                                  'E-Wallet CashBack: ₹${widget.rechargeData.eWalletCashBack.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 40),
                          // Done button
                          SizedBox(
                            height: 50,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFA05FF0),
                                    Color(0xFF6A40F0)
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ElevatedButton(
                                onPressed: () => context
                                    .pushNamed(AppPages.CustomBottomNavBar),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Done',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}