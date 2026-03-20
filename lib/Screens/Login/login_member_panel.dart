import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/loginProvider.dart';
import '../../routing/app_pages.dart';

class LoginMemberPanelScreen extends StatefulWidget {
  @override
  _LoginMemberPanelScreenState createState() => _LoginMemberPanelScreenState();
}

class _LoginMemberPanelScreenState extends State<LoginMemberPanelScreen> {
  bool _obscurePassword = true;
  bool _isLoading = false;
  final TextEditingController _userIdController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    String userId = _userIdController.text.trim();
    String password = _passwordController.text.trim();

    // ✅ Step 1: API se verify karo
    final loginProvider = Provider.of<ProviderScreen>(context, listen: false);
    final result = await loginProvider.loginUser(userId, password);

    if (result['Status']?.toString().toLowerCase() != 'true') {
      setState(() => _isLoading = false);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['Message'] ?? "Login failed")),
      );
      return;
    }

    // ✅ Step 2: Credentials save karo
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("panel_user", userId);
    await prefs.setString("panel_pass", password);

    setState(() => _isLoading = false);

    if (!context.mounted) return;

    // ✅ Step 3: WebView open karo — POST form se login hoga
    context.pushNamed(
      AppPages.webviewScreen,
      extra: "PANEL_LOGIN:$userId:$password",
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    double fontScale(double value) => value * width / 375;
    double heightScale(double value) => value * height / 812;
    double widthScale(double value) => value * width / 375;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20),
           Container(
            height:300 ,
            width: double.infinity,
            child: Image.asset("assets/logoo.png"),
           ),
          Padding(
            padding: EdgeInsets.all(widthScale(30)),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: heightScale(5)),
                  Text(
                    "Login",
                    style: TextStyle(
                      color: Color(0xFFD81B5B),
                      fontSize: fontScale(20),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: heightScale(10)),
                  TextFormField(
                    controller: _userIdController,
                    decoration: InputDecoration(
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      labelStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: fontScale(15),
                      ),
                      labelText: "User ID",
                      border: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter User ID";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: heightScale(10)),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: "Password",
                      labelStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: fontScale(15),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      border: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Color(0xFFD81B5B),
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter Password";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: heightScale(30)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          "Back",
                          style: TextStyle(
                            color: Color(0xFF018CCF),
                            fontSize: fontScale(17),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: heightScale(50),
                        width: 130,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFD81B5B),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  widthScale(25)),
                            ),
                          ),
                          onPressed: _isLoading ? null : _handleLogin,
                          child: _isLoading
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "Sign In",
                                      style: TextStyle(
                                        fontSize: fontScale(18),
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: widthScale(5)),
                                    Image.asset(
                                      "assets/send.png",
                                      height: heightScale(19),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: heightScale(30)),
                  Divider(thickness: 1.2, color: Colors.grey),
                  SizedBox(height: heightScale(10)),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () {},
                          child: Text(
                            "Did you forgot your Password?",
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: fontScale(16),
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {},
                          child: Text(
                            "Tap here for reset",
                            style: TextStyle(
                              color: Color(0xFF018BD3),
                              fontWeight: FontWeight.w700,
                              fontSize: fontScale(16),
                              letterSpacing: 0,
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
        ],
      ),
    );
  }
}