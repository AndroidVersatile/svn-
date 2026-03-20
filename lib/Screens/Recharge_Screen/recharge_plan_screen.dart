import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uonly_app/Screens/Recharge_Screen/recharge_detail_screen_second.dart';
import '../../models/recharge_model.dart';
import '../../models/user_model.dart';
import '../../providers/loginProvider.dart';
import '../../routing/app_pages.dart';
import '../../theme/app_theme.dart';
import '../../widgets/button.dart';
import '../../widgets/error_utils.dart';

class RechargePlanScreen extends StatefulWidget {
  const RechargePlanScreen({Key? key}) : super(key: key);

  @override
  State<RechargePlanScreen> createState() => _RechargePlanScreenState();
}

class _RechargePlanScreenState extends State<RechargePlanScreen>
    with TickerProviderStateMixin {
  TabController? _tabController;
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _mobileNumber = '';
  String _searchQuery = '';
  bool _isLoading = false;
  int _selectedPlanIndex = -1;
  int _selectedTabIndex = 0;
  final Map<String, String> _operatorLogos = {
    'Airtel': 'assets/airtel-logo-icon.png',
    'BSNL': 'assets/bsnl-logo-icon.png',
    'Jio': 'assets/jio-logo-icon.png',
    'Vodafone': 'assets/vodafone-icon.png',
    'VI': 'assets/vodafone-icon.png',
  };
  final Color _primaryColor = const Color(0xFFA05FF0);
  final Color _secondaryColor = const Color(0xFF6A40F0);
  final Color _greenColor = const Color(0xFF4CAF50);

  @override
  void initState() {
    super.initState();

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    
    final provider = context.read<ProviderScreen>();
    if (provider.operatorModel.isEmpty) {
      await provider.getRechargeOperator(); // ✅ Load your operator list
    }
  });
    _numberController
        .addListener(() => _onMobileNumberChanged(_numberController.text));
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase().trim();
        _selectedPlanIndex = -1;
      });
    });
  }

  void _resetState() {
    _numberController.clear();
    _searchController.clear();
    _mobileNumber = '';
    _searchQuery = '';
    _selectedPlanIndex = -1;
    final provider = context.read<ProviderScreen>();
    provider.clearPlansAndOperator();
    if (_tabController != null) {
      _tabController!.dispose();
      _tabController = null;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _tabController?.dispose();
    _numberController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onMobileNumberChanged(String number) {
    if (number.length == 10) {
      if (_mobileNumber != number) {
        setState(() {
          _mobileNumber = number;
          _searchController.clear();
          _searchQuery = '';
          _selectedPlanIndex = -1;
        });
        _fetchPlans();
      }
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final provider = context.read<ProviderScreen>();
        provider.clearPlansAndOperator();
        _tabController?.dispose();
        _tabController = null;
        setState(() {
          _mobileNumber = number;
          _searchController.clear();
          _searchQuery = '';
          _selectedPlanIndex = -1;
        });
      });
    }
  }

  // Future<void> _fetchPlans() async {
  //   final provider = context.read<ProviderScreen>();
  //   setState(() {
  //     _isLoading = true;
  //   });
  //   await provider.getOperatorDetails(_mobileNumber);
  //   final operatorDetails = provider.operatorDetails;

  //   if (operatorDetails != null) {
  //     await provider.getRechargePlans(_mobileNumber);
  //     if (provider.rechargePlanList.isNotEmpty) {
  //       _initializeTabController(provider.rechargePlanList);
  //     } else {
  //       _tabController?.dispose();
  //       _tabController = null;
  //     }
  //   } else {
  //     _tabController?.dispose();
  //     _tabController = null;
  //   }
  //   setState(() {
  //     _isLoading = false;
  //   });
  // }



  Future<void> _fetchPlans() async {
    final provider = context.read<ProviderScreen>();
    setState(() => _isLoading = true);

    await provider.getOperatorDetails(_mobileNumber);
    final operatorDetails = provider.operatorDetails;

    if (operatorDetails != null) {
      // ✅ state_id 0 ho tab bhi plans fetch karo
      await provider.getRechargePlans(_mobileNumber);

      if (provider.rechargePlanList.isNotEmpty) {
        _initializeTabController(provider.rechargePlanList);
      } else {
        _tabController?.dispose();
        _tabController = null;
      }
    } else {
      _tabController?.dispose();
      _tabController = null;
    }

    setState(() => _isLoading = false);
  }

  void _initializeTabController(List<RechargePlan> plans) {
    final types = plans.map((p) => p.type).toSet().toList();
    if (types.isNotEmpty) {
      if (_tabController != null) {
        _tabController!.dispose();
      }
      _tabController = TabController(length: types.length, vsync: this);
      _tabController!.addListener(() {
        if (mounted) {
          _searchController.clear();
          setState(() {
            _searchQuery = '';
            _selectedTabIndex = _tabController!.index;
            _selectedPlanIndex = -1;
          });
        }
      });
      setState(() {
        _selectedTabIndex = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProviderScreen>();
    final operatorDetails = provider.operatorDetails;
    final planTypes =
        provider.rechargePlanList.map((p) => p.type).toSet().toList();

    if (planTypes.isNotEmpty &&
        (_tabController == null ||
            _tabController!.length != planTypes.length)) {
      _initializeTabController(provider.rechargePlanList);
    }
    if (planTypes.isEmpty && _tabController != null) {
      _tabController!.dispose();
      _tabController = null;
    }

    List<RechargePlan> filteredPlans;
    if (_searchQuery.isEmpty) {
      filteredPlans = provider.rechargePlanList
          .where((plan) =>
              plan.type ==
              (planTypes.isNotEmpty ? planTypes[_selectedTabIndex] : null))
          .toList();
    } else {
      final isNumeric = double.tryParse(_searchQuery) != null;
      if (isNumeric) {
        filteredPlans = provider.rechargePlanList
            .where((plan) => plan.rs.toLowerCase().trim() == _searchQuery)
            .toList();
      } else {
        filteredPlans = provider.rechargePlanList
            .where((plan) =>
                plan.desc.toLowerCase().contains(_searchQuery) ||
                plan.type.toLowerCase().contains(_searchQuery))
            .toList();
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
            height: 250,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_primaryColor, _secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.only(top: 16.0, left: 20.0, right: 20.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mobile Recharge',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Manage your internet with ease.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.white70,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _buildMobileNumberAndOperatorSection(operatorDetails),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    margin: const EdgeInsets.only(top: 24),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 24.0),
                        child: _isLoading
                            ? _buildLoadingIndicator()
                            : provider.rechargePlanList.isNotEmpty
                                ? Column(
                                    children: [
                                      _buildSearchBar(),
                                      const SizedBox(height: 16),
                                      if (_searchQuery.isEmpty)
                                        _buildPlanTabs(planTypes),
                                      const SizedBox(height: 16),
                                      _buildPlanList(
                                          filteredPlans, operatorDetails),
                                    ],
                                  )
                                : (operatorDetails != null
                                    ? Center(
                                        child: Padding(
                                          padding: const EdgeInsets.all(24.0),
                                          child: SizedBox(
                                            width: double
                                                .infinity, // This will make the button expand to fill the available width
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 24,
                                                        vertical: 14),
                                                backgroundColor: Colors
                                                    .deepPurple, // Button color
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                elevation: 3,
                                              ),
                                              onPressed: () {
                                                // 👇 Yahan apna navigation ya logic lagao
                                                context.pushNamed(AppPages
                                                    .rechargePlanSecond);
                                              },
                                              child: const Text(
                                                "Click and Please Proceed...",
                                                textAlign: TextAlign
                                                    .center, // Align the text to the center
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink()),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileNumberAndOperatorSection(
      Map<String, dynamic>? operatorDetails) {
    final String operatorName = operatorDetails?['operatorName'] ?? '';
    final String? logoPath = _operatorLogos[operatorName];
    final bool isNumberValid = _mobileNumber.length == 10;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _numberController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Enter Mobile Number',
                    labelStyle: const TextStyle(color: Colors.white70),
                    prefixIcon:
                        const Icon(Icons.phone_android, color: Colors.white70),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    counterText: "",
                  ),
                  validator: (value) {
                    if (value == null || value.length != 10) {
                      return 'Please enter a valid 10-digit mobile number';
                    }
                    return null;
                  },
                ),
              ),
              if (isNumberValid && logoPath != null)
                Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Image.asset(
                    logoPath,
                    height: 40,
                    width: 40,
                  ),
                ),
            ],
          ),
          // _buildMobileNumberAndOperatorSection mein
          if (isNumberValid && operatorDetails != null)
            Padding(
              padding: const EdgeInsets.only(top: 4.0, left: 10.0),
              child: Text(
                // ✅ 'circle' ya 'stateName' dono try karo
                operatorDetails['circle'] ?? operatorDetails['stateName'] ?? '',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(15),
        ),
        child: TextFormField(
          controller: _searchController,
          style: const TextStyle(color: Colors.black87),
          decoration: InputDecoration(
            hintText: 'Search plans (e.g., 2GB, 56 days, ₹99)',
            hintStyle: TextStyle(color: Colors.grey[600]),
            prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear, color: Colors.grey[600]),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                        _selectedPlanIndex = -1;
                      });
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanTabs(List<String> planTypes) {
    if (planTypes.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(planTypes.length, (index) {
            final isSelected = index == _selectedTabIndex;
            return _buildCustomTab(planTypes[index], isSelected, () {
              _searchController.clear();
              setState(() {
                _selectedTabIndex = index;
                _selectedPlanIndex = -1;
              });
            });
          }),
        ),
      ),
    );
  }

  Widget _buildCustomTab(String title, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 4.0),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: isSelected ? _secondaryColor : Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildPlanList(
      List<RechargePlan> plans, Map<String, dynamic>? operatorDetails) {
    if (plans.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            _searchQuery.isEmpty
                ? "No plans found for this category."
                : "No plans found matching your search.",
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: plans.length,
      itemBuilder: (context, index) {
        final plan = plans[index];
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedPlanIndex = index;
            });
          },
          child: _buildPlanCard(
              plan, index == _selectedPlanIndex, operatorDetails),
        );
      },
    );
  }

  Widget _buildPlanCard(RechargePlan plan, bool isSelected,
      Map<String, dynamic>? operatorDetails) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isSelected ? _primaryColor.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border:
            Border.all(color: isSelected ? _primaryColor : Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                plan.type,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isSelected ? _secondaryColor : Colors.grey[800],
                ),
              ),
              if (plan.data != null)
                Text(
                  '${plan.data} GB/Day',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isSelected ? _secondaryColor : Colors.grey[700],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '₹${plan.rs}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: _primaryColor,
                ),
              ),
              Text(
                'Validity: ${plan.validity} days',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_primaryColor, _secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: ElevatedButton(
  onPressed: () async {
    if (_mobileNumber.length == 10) {
      final provider = context.read<ProviderScreen>();

      // 🔍 DEBUG prints
      print('=== DEBUG OPERATOR MATCHING ===');
      print('ScrizaPay operatorName: ${operatorDetails?['operatorName']}');
      print('operatorModel count: ${provider.operatorModel.length}');
      provider.operatorModel.forEach((op) {
        print('  → name: "${op.operatorName}" | code: "${op.operatorCode}"');
      });
      print('================================');

      final scrizaName = (operatorDetails?['operatorName'] ?? '').toLowerCase().trim();
      // "jio prepaid" → "jio" | "vi prepaid" → "vi" | "airtel prepaid" → "airtel"
      final shortName = scrizaName.split(' ').first;

      OperatorModel? matchedOperator;

      // ✅ Step 1: Exact short name match
      try {
        matchedOperator = provider.operatorModel.firstWhere(
          (op) {
            final opName = op.operatorName.toLowerCase().trim();
            // VI special case — VI ya Vodafone dono match karo
            if (shortName == 'vi') {
              return opName == 'vi' || opName.contains('vodafone') || opName.contains('vi');
            }
            return opName == shortName || opName.contains(shortName) || shortName.contains(opName);
          },
        );
      } catch (_) {
        matchedOperator = null;
      }

      // ✅ Step 2: Fallback — first operator
      matchedOperator ??= provider.operatorModel.isNotEmpty
          ? provider.operatorModel.first
          : null;

      print('✅ Matched operator: ${matchedOperator?.operatorName} | code: ${matchedOperator?.operatorCode}');

      if (matchedOperator == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Operator not found. Please try again.')),
        );
        return;
      }

      final result = await context.push(
        AppPages.rechargePlanDetail,
        extra: {
          'plan': plan,
          'mobileNumber': _mobileNumber,
          'operatorDetails': operatorDetails,
          'operatorCode': matchedOperator.operatorCode?.toString() ?? '',
        },
      );

      if (result == true) _resetState();
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: const Text('Invalid Number'),
            content: const Text(
              'Please enter a valid 10-digit mobile number to proceed.',
            ),
            actions: <Widget>[
              TextButton(
                child: Text('OK', style: TextStyle(color: _secondaryColor)),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          );
        },
      );
    }
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.transparent,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12.0),
    ),
    padding: const EdgeInsets.symmetric(vertical: 12),
  ),
  child: const Text(
    'Recharge Now',
    style: TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 14,
    ),
  ),
),
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.grey, height: 1),
          const SizedBox(height: 20),
          _buildPlanDetails(plan.desc, isSelected),
          if (plan.lastUpdate != null)
            Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Text(
                'Last Updated: ${plan.lastUpdate!.split('T')[0]}',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlanDetails(String desc, bool isSelected) {
    final parts = desc.split('|');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parts.map((part) {
        final detail = part.trim();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.check_circle_outline,
                color: isSelected ? _greenColor : Colors.grey[400],
                size: 18,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  detail,
                  style: TextStyle(
                    color: isSelected ? Colors.black87 : Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(child: CircularProgressIndicator(color: _primaryColor));
  }
}

///
class RechargePlanScreenSecond extends StatefulWidget {
  const RechargePlanScreenSecond({super.key});
  @override
  State<RechargePlanScreenSecond> createState() =>
      _RechargePlanScreenSecondState();
}

// class _RechargePlanScreenSecondState extends State<RechargePlanScreenSecond>
//     with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
//   TabController? controller;
//   int tabCount = 0;
//   TextEditingController numberController = TextEditingController();
//   final formKey = GlobalKey<FormState>();
//   String number = '';
//   String amount = '';
//   OperatorModel? operator;
//   CircleModel? circle;
//   bool isLoading = false;
//   TextEditingController searchController = TextEditingController();
//   String searchQuery = '';
//   @override
//   bool get wantKeepAlive => true;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       var provider = context.read<ProviderScreen>();
//       await provider.getRechargeOperator();
//       await provider.getMobileCircle();
//       if (provider.operatorModel.isNotEmpty) {
//         operator = provider.operatorModel.first;
//       }
//       if (provider.circleList.isNotEmpty) {
//         circle = provider.circleList.first;
//       }
//       setState(() {});
//     });
//   }
//
//   void _initializeTabController(int length) {
//     controller = TabController(length: length, vsync: this);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     var provider = Provider.of<ProviderScreen>(context);
//     // No need for a separate `plans` variable here, as we'll use the provider directly
//
//     if (tabCount != provider.rechargeTabList.length) {
//       tabCount = provider.rechargeTabList.length;
//       // Only initialize the tab controller if there are tabs
//       if (tabCount > 0) {
//         _initializeTabController(tabCount);
//       }
//     }
//
//     // The `DefaultTabController` and `Scaffold` remain unchanged
//     return DefaultTabController(
//       length: provider.rechargeTabList.length,
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('Recharge Plan'),
//         ),
//         body: SingleChildScrollView(
//           padding: AppTheme.screenPadding,
//           child: Form(
//             key: formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 Card(
//                   elevation: 1,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Column(
//                       children: [
//                         _buildDropdownField(
//                           label: 'Operator',
//                           value: operator?.operatorName,
//                           items: provider.operatorModel
//                               .map((e) => e.operatorName)
//                               .toList(),
//                           onChanged: (val) {
//                             operator = provider.operatorModel.firstWhere(
//                               (e) => e.operatorName == val,
//                             );
//                             setState(() {});
//                           },
//                         ),
//                         const SizedBox(height: 16),
//                         _buildDropdownField(
//                           label: 'Circle',
//                           value: circle?.stateName,
//                           items: provider.circleList
//                               .map((e) => e.stateName)
//                               .toList(),
//                           onChanged: (val) {
//                             circle = provider.circleList
//                                 .firstWhere((e) => e.stateName == val);
//                             setState(() {});
//                           },
//                         ),
//                         const SizedBox(height: 16),
//                         _buildTextField(
//                           label: 'Mobile Number',
//                           value: number,
//                           keyboardType: TextInputType.number,
//                           maxLength: 10,
//                           onChanged: (val) => number = val,
//                           validator: (val) {
//                             if (val == null || val.length != 10) {
//                               return 'Enter a valid number';
//                             }
//                             return null;
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 AppTheme.verticalSpacing(mul: 2),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 50),
//                   child: CustomElevatedBtn(
//                     isBigSize: true,
//                     onPressed: isLoading
//                         ? null
//                         : () async {
//                             if (!formKey.currentState!.validate()) return;
//
//                             // Check if operator and circle are selected
//                             if (operator == null || circle == null) {
//                               ErrorUtils.showSimpleInfoDialog(context,
//                                   message:
//                                       'Please select an operator and a circle.');
//                               return;
//                             }
//
//                             setState(() {
//                               isLoading = true;
//                             });
//
//                             // Call the API with the correct parameters
//                             var res = await provider.getRechargePlan(
//                               number: number,
//                               operatorId: operator!.operatorCode.toString(),
//                               stateId: circle!.stateId.toString(),
//                             );
//
//                             setState(() {
//                               isLoading = false;
//                             });
//
//                             if (res != null && res['status'] == 'false') {
//                               ErrorUtils.showSimpleInfoDialog(context,
//                                   message: res['message']);
//                             } else {
//                               // The provider already calls notifyListeners, so this setState is not strictly needed but can be a good habit.
//                               setState(() {});
//                             }
//                           },
//                     text: isLoading ? 'Please Wait...' : 'Get Recharge Plan',
//                   ),
//                 ),
//                 AppTheme.verticalSpacing(mul: 2),
//                 // Show the search and tab bar only when data is available
//                 if (provider.rechargeTabList.isNotEmpty) ...[
//                   Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 8.0),
//                     child: TextField(
//                       controller: searchController,
//                       decoration: InputDecoration(
//                         hintText: 'Search Plans...',
//                         filled: true,
//                         fillColor: Colors.white,
//                         prefixIcon: const Icon(Icons.search),
//                         contentPadding:
//                             const EdgeInsets.symmetric(horizontal: 16),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(25),
//                           borderSide: const BorderSide(color: Colors.grey),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(25),
//                           borderSide: const BorderSide(color: Colors.grey),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(25),
//                           borderSide: const BorderSide(color: Colors.grey),
//                         ),
//                       ),
//                       onChanged: (val) {
//                         setState(() {
//                           searchQuery = val.toLowerCase();
//                         });
//                       },
//                     ),
//                   ),
//                   TabBar(
//                     controller: controller,
//                     isScrollable: true,
//                     dividerColor: Colors.grey,
//                     dividerHeight: 0.1,
//                     labelColor: Colors.grey.shade600,
//                     unselectedLabelColor: Colors.black,
//                     onTap: (index) {
//                       provider.filterRechargePlanList(
//                           provider.rechargeTabList[index]);
//                       setState(() {});
//                     },
//                     tabs: provider.rechargeTabList
//                         .map((tab) => Tab(text: tab.toUpperCase()))
//                         .toList(),
//                   ),
//                   AppTheme.verticalSpacing(mul: 2),
//                   // Using a flexible layout with Expanded and ListView.builder
//                   SizedBox(
//                     height: MediaQuery.of(context).size.height *
//                         0.7, // Adjust height as needed
//                     child: TabBarView(
//                       controller: controller,
//                       children: provider.rechargeTabList.map((tab) {
//                         final plans = provider.filteredRechargePlanList
//                             .where((plan) => (plan.desc
//                                     .toLowerCase()
//                                     .contains(searchQuery) ||
//                                 plan.rs
//                                     .toString()
//                                     .toLowerCase()
//                                     .contains(searchQuery)))
//                             .toList();
//
//                         return ListView.builder(
//                           itemCount: plans.length,
//                           itemBuilder: (_, index) {
//                             final plan = plans[index];
//                             return Container(
//                               margin: const EdgeInsets.symmetric(vertical: 8),
//                               padding: AppTheme.screenPadding,
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius:
//                                     BorderRadius.circular(AppTheme.radius),
//                                 boxShadow: const [
//                                   BoxShadow(
//                                     blurRadius: 4,
//                                     color: Colors.black12,
//                                   )
//                                 ],
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     mainAxisAlignment:
//                                         MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         '\u{20B9}${plan.rs}',
//                                         style: Theme.of(context)
//                                             .textTheme
//                                             .titleMedium
//                                             ?.copyWith(
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                       ),
//                                       Column(
//                                         children: [
//                                           Text(
//                                             // Corrected to handle nullable `validity`
//                                             plan.validity?.toString() ?? 'N/A',
//                                             style: Theme.of(context)
//                                                 .textTheme
//                                                 .labelMedium
//                                                 ?.copyWith(
//                                                   fontWeight: FontWeight.bold,
//                                                 ),
//                                           ),
//                                           const Text(
//                                             'Validity',
//                                             style: TextStyle(
//                                               fontSize: 12,
//                                               color: Colors.grey,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ],
//                                   ),
//                                   AppTheme.verticalSpacing(),
//                                   // ... (The code before the description section)
//
// // This is the updated section to display the description as a numbered list
//                                   // ... (The code before the description section)
//
// // This is the updated section to display the description as a numbered list
//                                   Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       ...plan.desc
//                                           .split('.')
//                                           .where((s) => s.isNotEmpty)
//                                           .toList() // Convert the Iterable to a List
//                                           .asMap()
//                                           .entries
//                                           .map((entry) {
//                                         final int index = entry.key;
//                                         final String point = entry.value;
//                                         return Padding(
//                                           padding: const EdgeInsets.symmetric(
//                                               vertical: 2.0),
//                                           child: Row(
//                                             crossAxisAlignment:
//                                                 CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 '${index + 1}.', // Display the number and a period (e.g., "1.", "2.")
//                                                 style: TextStyle(
//                                                   color: Colors.grey.shade700,
//                                                 ),
//                                               ),
//                                               const SizedBox(width: 8),
//                                               Expanded(
//                                                 child: Text(
//                                                   point
//                                                       .trim(), // Trim removes extra spaces
//                                                   style: TextStyle(
//                                                     color: Colors.grey.shade700,
//                                                   ),
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         );
//                                       }).toList(),
//                                     ],
//                                   ),
//
// // ... (The code after the description section)
//
// // ... (The code after the description section)
//                                   AppTheme.verticalSpacing(),
//                                   Row(
//                                     mainAxisAlignment:
//                                         MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Padding(
//                                         padding:
//                                             const EdgeInsets.only(top: 8.0),
//                                         // child: Row(
//                                         //   children: const [
//                                         //     Icon(Icons.card_giftcard, color: Colors.green, size: 18),
//                                         //     SizedBox(width: 4),
//                                         //     Text(
//                                         //       'Cashback: ₹2.50',
//                                         //       style: TextStyle(
//                                         //         color: Colors.green,
//                                         //         fontWeight: FontWeight.bold,
//                                         //       ),
//                                         //     ),
//                                         //   ],
//                                         // ),
//                                       ),
//                                       Align(
//                                         alignment: Alignment.topRight,
//                                         child: GestureDetector(
//                                           onTap: () async {
//                                             try {
//                                               amount = plan.rs.toString();
//
//                                               // await provider.getCashbackDetails(
//                                               //   amount: amount,
//                                               //   operatorId: operator!.operatorCode.toString(),
//                                               //   serviceId: 'P',
//                                               // );
//
//                                               Navigator.push(
//                                                 context,
//                                                 MaterialPageRoute(
//                                                   builder: (context) =>
//                                                       RechargeDetailScreenSecond(
//                                                     operator: operator!,
//                                                     circle: circle!.stateName,
//                                                     amount: amount,
//                                                     mobile: number,
//                                                   ),
//                                                 ),
//                                               );
//                                             } catch (e, st) {
//                                               print(
//                                                   'Error navigating to RechargeDetailScreen: $e');
//                                               print(st);
//                                               ScaffoldMessenger.of(context)
//                                                   .showSnackBar(
//                                                 SnackBar(
//                                                     content: Text(
//                                                         "Something went wrong: $e")),
//                                               );
//                                             }
//                                           },
//
//                                           // borderRadius: BorderRadius.circular(7.0),
//                                           child: Container(
//                                             padding: const EdgeInsets.symmetric(
//                                                 horizontal: 16, vertical: 12),
//                                             decoration: BoxDecoration(
//                                               gradient: const LinearGradient(
//                                                 colors: [
//                                                   Colors.deepPurple,
//                                                   Colors
//                                                       .deepPurple, // 👈 extra shade for gradient
//                                                 ],
//                                                 begin: Alignment.topLeft,
//                                                 end: Alignment.bottomRight,
//                                               ),
//                                               borderRadius:
//                                                   BorderRadius.circular(7.0),
//                                             ),
//                                             child: const Text(
//                                               'Recharge',
//                                               style: TextStyle(
//                                                 color: Colors.white,
//                                                 fontWeight: FontWeight.w500,
//                                                 fontSize: 14,
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             );
//                           },
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                   AppTheme.verticalSpacing(mul: 3),
//                 ]
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
// // Helper methods like `_buildDropdownField` and `_buildTextField` remain the same.
//   Widget _buildDropdownField({
//     required String label,
//     required String? value,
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
//       style: TextStyle(
//         color: Colors.black,
//         fontWeight: FontWeight.normal, // This will ensure the text is not bold
//       ),
//     );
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
//   }) {
//     return TextFormField(
//       initialValue: value,
//       decoration: InputDecoration(
//         labelText: label,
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
//       style: TextStyle(
//         color: Colors.black,
//         fontWeight: FontWeight.normal, // Ensure text is not bold here too
//       ),
//     );
//   }
// }


class _RechargePlanScreenSecondState extends State<RechargePlanScreenSecond>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  TabController? controller;
  int tabCount = 0;
  TextEditingController numberController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  String number = '';
  String amount = '';
  OperatorModel? operator;
  CircleModel? circle;
  bool isLoading = false;
  TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  @override
  bool get wantKeepAlive => true;

 @override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    var provider = context.read<ProviderScreen>();
    await provider.getRechargeOperator();
    await provider.getMobileCircle();

    // ✅ Auto-select operator from already-fetched operatorDetails
    if (provider.operatorModel.isNotEmpty) {
      final detectedOperatorName =
          (provider.operatorDetails?['operatorName'] ?? '').toLowerCase().trim();
      final shortName = detectedOperatorName.split(' ').first;

      if (detectedOperatorName.isNotEmpty) {
        try {
          operator = provider.operatorModel.firstWhere(
            (op) {
              final opName = op.operatorName.toLowerCase().trim();
              if (shortName == 'vi') {
                return opName == 'vi' ||
                    opName.contains('vodafone') ||
                    opName.contains('vi');
              }
              return opName == shortName ||
                  opName.contains(shortName) ||
                  shortName.contains(opName);
            },
          );
        } catch (_) {
          operator = provider.operatorModel.first; // fallback
        }
      } else {
        operator = provider.operatorModel.first;
      }
    }

    // ✅ Auto-select circle from already-fetched operatorDetails
    if (provider.circleList.isNotEmpty) {
      final detectedCircle =
          (provider.operatorDetails?['circle'] ?? '').toLowerCase().trim();

      if (detectedCircle.isNotEmpty) {
        try {
          circle = provider.circleList.firstWhere(
            (c) =>
                c.stateName.toLowerCase().trim().contains(detectedCircle) ||
                detectedCircle.contains(c.stateName.toLowerCase().trim()),
          );
        } catch (_) {
          circle = provider.circleList.first; // fallback
        }
      } else {
        circle = provider.circleList.first;
      }
    }

    setState(() {});
  });
}
  void _initializeTabController(int length) {
    controller = TabController(length: length, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // This is needed for AutomaticKeepAliveClientMixin
    var provider = Provider.of<ProviderScreen>(context);

    if (tabCount != provider.rechargeTabList.length) {
      tabCount = provider.rechargeTabList.length;
      if (tabCount > 0) {
        _initializeTabController(tabCount);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recharge Plan'),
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
      body: SingleChildScrollView(
        padding: AppTheme.screenPadding,
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildDropdownField(
                        label: 'Operator',
                        value: operator?.operatorName,
                        items: provider.operatorModel
                            .map((e) => e.operatorName)
                            .toList(),
                        onChanged: (val) {
                          operator = provider.operatorModel
                              .firstWhere((e) => e.operatorName == val);
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildDropdownField(
                        label: 'Circle',
                        value: circle?.stateName,
                        items: provider.circleList
                            .map((e) => e.stateName)
                            .toList(),
                        onChanged: (val) {
                          circle = provider.circleList
                              .firstWhere((e) => e.stateName == val);
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Mobile Number',
                        value: number,
                        keyboardType: TextInputType.number,
                        maxLength: 10,
                        onChanged: (val) => number = val,
                        validator: (val) {
                          if (val == null || val.length != 10) {
                            return 'Enter a valid number';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              AppTheme.verticalSpacing(mul: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 50),
                child: CustomElevatedBtn(
                  isBigSize: true,
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (formKey.currentState == null ||
                              !formKey.currentState!.validate()) {
                            return;
                          }

                          // ✅ Sirf number validate karo, operator/circle optional rakho
                          if (number.isEmpty || number.length != 10) {
                            ErrorUtils.showSimpleInfoDialog(context,
                                message:
                                    'Please enter a valid 10-digit mobile number.');
                            return;
                          }

                          setState(() => isLoading = true);

                          // ✅ operator aur circle ki value lo - null hogi toh default use karo
                          final operatorId =
                              operator?.operatorCode?.toString() ?? '0';
                          final stateId = circle?.stateId?.toString() ?? '0';

                          var res = await provider.getRechargePlan(
                            number: number,
                            operatorId: operatorId,
                            stateId: stateId,
                          );

                          setState(() => isLoading = false);

                          if (res != null && res['status'] == 'false') {
                            ErrorUtils.showSimpleInfoDialog(context,
                                message: res['message']);
                          } else {
                            if (provider.rechargeTabList.isEmpty) {
                              amount = '0';
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      RechargeDetailScreenSecond(
                                    operator: operator!,
                                    circle: circle?.stateName ?? '',
                                    amount: amount,
                                    mobile: number,
                                  ),
                                ),
                              );
                            } else {
                              setState(() {});
                            }

                            // --- END: Added logic for your request ---
                          }
                        },
                  text: isLoading ? 'Please Wait...' : 'Get Recharge Plan',
                ),
              ),
              AppTheme.verticalSpacing(mul: 2),
              if (provider.rechargeTabList.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Search Plans...',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.search),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                    ),
                    onChanged: (val) {
                      setState(() {
                        searchQuery = val.toLowerCase();
                      });
                    },
                  ),
                ),
                TabBar(
                  controller: controller,
                  isScrollable: true,
                  dividerColor: Colors.grey,
                  dividerHeight: 0.1,
                  labelColor: Colors.grey.shade600,
                  unselectedLabelColor: Colors.black,
                  onTap: (index) {
                    provider.filterRechargePlanList(
                        provider.rechargeTabList[index]);
                    setState(() {});
                  },
                  tabs: provider.rechargeTabList
                      .map((tab) => Tab(text: tab.toUpperCase()))
                      .toList(),
                ),
                AppTheme.verticalSpacing(mul: 2),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: TabBarView(
                    controller: controller,
                    children: provider.rechargeTabList.map((tab) {
                      final plans = provider.filteredRechargePlanList
                          .where((plan) =>
                              (plan.desc.toLowerCase().contains(searchQuery) ||
                                  plan.rs
                                      .toString()
                                      .toLowerCase()
                                      .contains(searchQuery)))
                          .toList();

                      return ListView.builder(
                        itemCount: plans.length,
                        itemBuilder: (_, index) {
                          final plan = plans[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            padding: AppTheme.screenPadding,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radius),
                              boxShadow: const [
                                BoxShadow(
                                  blurRadius: 4,
                                  color: Colors.black12,
                                )
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '\u{20B9}${plan.rs}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Column(
                                      children: [
                                        Text(
                                          plan.validity?.toString() ?? 'N/A',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        const Text(
                                          'Validity',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                AppTheme.verticalSpacing(),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ...plan.desc
                                        .split('.')
                                        .where((s) => s.isNotEmpty)
                                        .toList()
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                      final int index = entry.key;
                                      final String point = entry.value;
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 2.0),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${index + 1}.',
                                              style: TextStyle(
                                                color: Colors.grey.shade700,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                point.trim(),
                                                style: TextStyle(
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ],
                                ),
                                AppTheme.verticalSpacing(),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                    ),
                                    Align(
                                      alignment: Alignment.topRight,
                                      child: GestureDetector(
                                        onTap: () async {
                                          if (operator == null ||
                                              circle == null) {
                                            ErrorUtils.showSimpleInfoDialog(
                                                context,
                                                message:
                                                    'Please select an operator and a circle before proceeding.');
                                            return;
                                          }

                                          try {
                                            amount = plan.rs.toString();

                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    RechargeDetailScreenSecond(
                                                  operator: operator!,
                                                  circle: circle!.stateName,
                                                  amount: amount,
                                                  mobile: number,
                                                ),
                                              ),
                                            );
                                          } catch (e, st) {
                                            print(
                                                'Error navigating to RechargeDetailScreen: $e');
                                            print(st);
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                  content: Text(
                                                      "Something went wrong: $e")),
                                            );
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 12),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Colors.deepPurple,
                                                Colors.deepPurple,
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(7.0),
                                          ),
                                          child: const Text(
                                            'Recharge',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
                AppTheme.verticalSpacing(mul: 3),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      value: value,
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
      style: const TextStyle(
        color: Colors.black,
        fontWeight: FontWeight.normal,
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    String? hint,
    required String value,
    required TextInputType keyboardType,
    required int maxLength,
    required Function(String) onChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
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
      maxLength: maxLength,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(
        color: Colors.black,
        fontWeight: FontWeight.normal,
      ),
    );
  }
}

class RibbonBox extends StatelessWidget {
  final String text;

  const RibbonBox({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Color(0xFF018BD3),
        borderRadius: BorderRadius.circular(5), // Set border radius here
      ),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
