import 'dart:convert';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uonly_app/providers/loginProvider.dart';
import 'package:uonly_app/routing/app_pages.dart';
import '../../constants/assets.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

  class _HomeScreenState extends State<HomeScreen> {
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

  Future<List<HomeBannerModel>> fetchBanners() async {
    final url = Uri.parse(
        "https://oklifecare.com/Dashboard/API/RechargeAPI.aspx?reqtype=banner");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      print("Decoded Body: $body");

      // yaha Data list ko nikal rahe hain
      List data = body["Data"];
      return data.map((e) => HomeBannerModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load banners");
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProviderScreen>(context);
    final memberName = provider.memberName;
    final walletBalance = provider.walletBalance;
    final memberId = provider.currentUserId;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person, // Person icon
                    color: Colors.grey, // Icon ka color
                    size: 20, // Icon ka size
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  memberName ?? "Profile",
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                )
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications, color: Colors.white),
                onPressed: () {
                  context.pushNamed(AppPages.notificationscreen);
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: () async {
                  final loginProvider = context.read<ProviderScreen>();
                  bool isLoggedOut = await loginProvider.cache.logout();

                  if (isLoggedOut) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Logout successful',
                          style: TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                    context.goNamed(AppPages.customerselection);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Logout failed, try again',
                          style: TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: SingleChildScrollView(
          physics:
              const AlwaysScrollableScrollPhysics(), // Always allow scrolling even if content is small
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  height: 240,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                    image: DecorationImage(
                      image: AssetImage(Assets.wallet),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.3),
                        BlendMode.darken,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      const Text(
                        'Member Name',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      Text(
                        memberName ?? "Loading...",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // const SizedBox(height: 16),
                      // const Text(
                      //   'ID No',
                      //   style: TextStyle(color: Colors.white70, fontSize: 14),
                      // ),
                      // Text(
                      //   memberId ?? "Loading...",
                      //   style: const TextStyle(
                      //     color: Colors.white,
                      //     fontSize: 18,
                      //     fontWeight: FontWeight.bold,
                      //   ),
                      // ),
                      const Spacer(),

                      // Wallet Balance Section
                      // Wallet & S-Wallet Section
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 18),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white30, width: 1),
                        ),
                        child: Column(
                          children: [
                            // Wallet Balance Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "E-Wallet Balance",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    context.pushNamed(AppPages.walletscreen);
                                  },
                                  child: Text(
                                    '₹${walletBalance?.balance.toStringAsFixed(2) ?? '0.00'}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // S-Wallet Balance Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "S-Wallet Balance",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    context.pushNamed(AppPages.walletscreen);
                                  },
                                  child: Text(
                                    '₹${walletBalance?.swallet.toStringAsFixed(2) ?? '0.00'}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                AppTheme.verticalSpacing(),
                // Row(
                //   children: [
                //     Expanded(
                //       flex: 2,
                //       child: Container(
                //         height: 140,
                //         margin: const EdgeInsets.only(right: 8),
                //         decoration: BoxDecoration(
                //           color: Colors.white,
                //           borderRadius: BorderRadius.circular(12),
                //           boxShadow: [
                //             BoxShadow(
                //               color: Colors.grey.withOpacity(0.2),
                //               blurRadius: 5,
                //               offset: const Offset(0, 2),
                //             ),
                //           ],
                //         ),
                //         padding: const EdgeInsets.all(12),
                //         child: Column(
                //           crossAxisAlignment: CrossAxisAlignment.start,
                //           children: [
                //             Row(
                //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //               children: [
                //                 const Flexible(
                //                   child: Text(
                //                     'Recharge & Pay Bills',
                //                     style: TextStyle(
                //                         fontWeight: FontWeight.w500, fontSize: 13),
                //                     overflow: TextOverflow.ellipsis,
                //                   ),
                //                 ),
                //                 Text(
                //                   'View All',
                //                   style: TextStyle(
                //                     color: Colors.red,
                //                     fontSize: 13,
                //                     decoration: TextDecoration.underline,
                //                     decorationColor: Colors.red,
                //                   ),
                //                 ),
                //               ],
                //             ),
                //             const SizedBox(height: 15),
                //             SingleChildScrollView(
                //               scrollDirection: Axis.horizontal,
                //               child: Row(
                //                 crossAxisAlignment: CrossAxisAlignment.start,
                //                 children: [
                //                   GestureDetector(
                //                     onTap: () {
                //                       context.pushNamed(AppPages.rechargePlan);
                //                     },
                //                     child: Column(
                //                       children: [
                //                         Image.asset(
                //                           "assets/mobile.png",
                //                           height: 50,
                //                           fit: BoxFit.fill,
                //                           color: const Color(0xFF8E2DE2),
                //                           colorBlendMode: BlendMode.srcIn,
                //                         ),
                //                         const SizedBox(height: 5),
                //                         const Text('Mobile', style: TextStyle(fontSize: 12)),
                //                       ],
                //                     ),
                //                   ),
                //                   const SizedBox(width: 16),
                //                   GestureDetector(
                //                     onTap: () {
                //                       context.pushNamed(AppPages.dthRecharge);
                //                     },
                //                     child: Column(
                //                       children: [
                //                         Image.asset(
                //                           "assets/dth.png",
                //                           height: 50,
                //                           fit: BoxFit.fill,
                //                           color: const Color(0xFF8E2DE2),
                //                           colorBlendMode: BlendMode.srcIn,
                //                         ),
                //                         const SizedBox(height: 5),
                //                         const Text('DTH', style: TextStyle(fontSize: 12)),
                //                       ],
                //                     ),
                //                   ),
                //                   const SizedBox(width: 16),
                //                   GestureDetector(
                //                     onTap: () {
                //                       context.pushNamed(AppPages.electricityScreen);
                //                     },
                //                     child: Column(
                //                       children: [
                //                         Image.asset(
                //                           "assets/electricity.png",
                //                           height: 50,
                //                           fit: BoxFit.fill,
                //                           color: const Color(0xFF8E2DE2),
                //                           colorBlendMode: BlendMode.srcIn,
                //                         ),
                //                         const SizedBox(height: 5),
                //                         const Text('Electricity', style: TextStyle(fontSize: 12)),
                //                       ],
                //                     ),
                //                   ),
                //                   const SizedBox(width: 16),
                //                   GestureDetector(
                //                     onTap: () {
                //                       context.pushNamed(AppPages.bbpsScreen);
                //                     },
                //                     child: Column(
                //                       children: [
                //                         Image.asset(
                //                           "assets/bbps.png",
                //                           height: 50,
                //                           fit: BoxFit.fill,
                //                           color: const Color(0xFF8E2DE2),
                //                           colorBlendMode: BlendMode.srcIn,
                //                         ),
                //                         const SizedBox(height: 5),
                //                         const Text('BBPS', style: TextStyle(fontSize: 12)),
                //                       ],
                //                     ),
                //                   ),
                //                   const SizedBox(width: 16),
                //                   GestureDetector(
                //                     onTap: () {
                //                       context.pushNamed(AppPages.insuranseScreen);
                //                     },
                //                     child: Column(
                //                       children: [
                //                         Image.asset(
                //                           "assets/insurance.png",
                //                           height: 50,
                //                           fit: BoxFit.fill,
                //                           color: const Color(0xFF8E2DE2),
                //                           colorBlendMode: BlendMode.srcIn,
                //                         ),
                //                         const SizedBox(height: 5),
                //                         const Text('Insurance', style: TextStyle(fontSize: 12)),
                //                       ],
                //                     ),
                //                   ),
                //                   const SizedBox(width: 16),
                //                   GestureDetector(
                //                     onTap: () {
                //                       context.pushNamed(AppPages.moneytransferScreen);
                //                     },
                //                     child: Column(
                //                       children: [
                //                         Image.asset(
                //                           "assets/moneytransfer.png",
                //                           height: 50,
                //                           fit: BoxFit.fill,
                //                           color: const Color(0xFF8E2DE2),
                //                           colorBlendMode: BlendMode.srcIn,
                //                         ),
                //                         const SizedBox(height: 5),
                //                         const Text('Money Transfer', style: TextStyle(fontSize: 12)),
                //                       ],
                //                     ),
                //                   ),
                //                 ],
                //               ),
                //             ),
                //           ],
                //         ),
                //       ),
                //     ),
                //   ],
                // ),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Container(
                        height: 160, // Increased height for better spacing
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(16), // Softer corners
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withOpacity(0.08), // Softer shadow
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Flexible(
                                  child: Text(
                                    'Recharge & Pay Bills',
                                    style: TextStyle(
                                      fontWeight:
                                          FontWeight.bold, // Bolder title
                                      fontSize: 16,
                                      color: Colors.black87,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    // Navigate to the full list of services
                                  },
                                  child: const Text(
                                    'View All',
                                    style: TextStyle(
                                      color: Color(
                                          0xFF6A40F0), // A more modern purple color
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Expanded(
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                physics:
                                    const BouncingScrollPhysics(), // Smooth scrolling effect
                                children: [
                                  _buildServiceIcon(
                                    icon: Icons.phone_android,
                                    label: 'Mobile',
                                    color: const Color(0xFF6A40F0),
                                    onTap: () => context
                                        .pushNamed(AppPages.rechargePlan),
                                  ),
                                  const SizedBox(width: 24),
                                  _buildServiceIcon(
                                    icon: Icons.tv,
                                    label: 'DTH',
                                    color: const Color(0xFF8E2DE2),
                                    onTap: () =>
                                        context.pushNamed(AppPages.dthRecharge),
                                  ),
                                  const SizedBox(width: 24),
                                  _buildServiceIcon(
                                    icon: Icons.lightbulb,
                                    label: 'Electricity',
                                    color: Colors.amber[700]!,
                                    onTap: () => context
                                        .pushNamed(AppPages.electricityScreen),
                                  ),
                                  const SizedBox(width: 24),
                                  _buildServiceIcon(
                                    icon: Icons.payment,
                                    label: 'BBPS',
                                    color: Colors.green[600]!,
                                    onTap: () =>
                                        context.pushNamed(AppPages.bbpsScreen),
                                  ),
                                  const SizedBox(width: 24),
                                  _buildServiceIcon(
                                    icon: Icons.health_and_safety,
                                    label: 'Insurance',
                                    color: Colors.red[600]!,
                                    onTap: () => context
                                        .pushNamed(AppPages.insuranseScreen),
                                  ),
                                  const SizedBox(width: 24),
                                  _buildServiceIcon(
                                    icon: Icons.money,
                                    label: 'Money Transfer',
                                    color: Colors.teal[600]!,
                                    onTap: () => context.pushNamed(
                                        AppPages.moneytransferScreen),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                AppTheme.verticalSpacing(),
                SizedBox(
                  height: 150,
                  child: FutureBuilder<List<HomeBannerModel>>(
                    future: fetchBanners(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return const Center(
                            child: Text("Error loading banners"));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                            child: Text("No banners available"));
                      }

                      final banners = snapshot.data!;

                      return CarouselSlider(
                        options: CarouselOptions(
                          height: 150,
                          autoPlay: true, // Auto slide enable
                          autoPlayInterval: const Duration(
                              seconds: 3), // 3 sec me slide change
                          enlargeCenterPage:
                              true, // Center banner thoda bada dikhega
                          viewportFraction: 0.9, // Thoda side banners dikhenge
                        ),
                        items: banners.map((banner) {
                          return Builder(
                            builder: (BuildContext context) {
                              return Card(
                                elevation: 2,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    banner.imageUrl,
                                    fit: BoxFit.fill,
                                    width: double.infinity,
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return const Center(
                                          child: CircularProgressIndicator());
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Center(
                                          child: Icon(Icons.error,
                                              color: Colors.red));
                                    },
                                  ),
                                ),
                              );
                            },
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),

                AppTheme.verticalSpacing(mul: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Wallet History Card
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Material(
                          color: Colors.white,
                          elevation: 4,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: () {
                              context.pushNamed(AppPages.walletscreen);
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.account_balance_wallet,
                                    color: Colors.deepPurple,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "Wallet History",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // S-Wallet History Card
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Material(
                          color: Colors.white,
                          elevation: 4,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: () {
                              context.pushNamed(AppPages.swalletscreen);
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.savings,
                                    color: Colors.green,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "S-Wallet History",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                AppTheme.verticalSpacing(mul: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Recharge History Card
                    Expanded(
                      // The key change is here
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: InkWell(
                          onTap: () {
                            context.pushNamed(AppPages.RechargeReportScreen);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Material(
                            color: Colors.white,
                            elevation: 4,
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.history,
                                    color: Colors.blue,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "Recharge History",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Refer & Earn Card
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: InkWell(
                          onTap: () {
                            context.pushNamed(AppPages.referearnScreen);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Material(
                            color: Colors.white,
                            elevation: 4,
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.card_giftcard,
                                    color: Colors.green,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "Refer\n& Earns", // The text is split into two lines here
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Cashback History Card
                    Expanded(
                      // And here
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: InkWell(
                          onTap: () {
                            context.pushNamed(AppPages.CashbackHistory);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Material(
                            color: Colors.white,
                            elevation: 4,
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.card_giftcard,
                                    color: Colors.orange,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "CashBack History",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                AppTheme.verticalSpacing(mul: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Recharge History Card
                    Expanded(
                      // The key change is here
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: InkWell(
                          onTap: () {
                            context.pushNamed(AppPages.fundRequest);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Material(
                            color: Colors.white,
                            elevation: 4,
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.credit_card_outlined,
                                    color: Colors.deepPurple,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "Fund\n Request",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Refer & Earn Card
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: InkWell(
                          onTap: () {
                            context.pushNamed(AppPages.fundReport);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Material(
                            color: Colors.white,
                            elevation: 4,
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.history,
                                    color: Colors.teal,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "Fund Report History", // The text is split into two lines here
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Cashback History Card
                    Expanded(
                      // And here
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: InkWell(
                          onTap: () {
                            context.pushNamed(AppPages.fundTransfer);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Material(
                            color: Colors.white,
                            elevation: 4,
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.monetization_on,
                                    color: Colors.orange,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "Fund\n Transfers",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                AppTheme.verticalSpacing(mul: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          clipBehavior: Clip.antiAlias,
                          child: SizedBox(
                            height: 100,
                            child: Image.asset(
                              'assets/cominghomeone.jpg',
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          clipBehavior: Clip.antiAlias,
                          child: SizedBox(
                            height: 100,
                            child: Image.asset(
                              'assets/cominghomeone.jpg',
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AppTheme.verticalSpacing(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFixedCard(String imagePath, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 5.0),
      child: GestureDetector(
        onTap: onTap,
        child: Card(
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Container(
            height: 90,
            width: 90,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  imagePath,
                  height: 45,
                  width: 45,
                  fit: BoxFit.fill,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFixedHorizontalCard(
    String imagePath,
    String title, {
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Card(
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Image.asset(
                  imagePath,
                  height: 30,
                  fit: BoxFit.fill,
                  color: const Color(0xFF3621F3),
                  colorBlendMode: BlendMode.srcIn,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceIcon({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1), // Subtle background color
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
