import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:go_router/go_router.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../routing/app_pages.dart';
import '../../widgets/button.dart';

class WebViewScreen extends StatefulWidget {
  final String url;
  final InAppWebViewController? preloadedController;

  const WebViewScreen({
    Key? key,
    this.preloadedController,
    required this.url,
  }) : super(key: key);

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  InAppWebViewController? webViewController;
  bool isLoading = true;

  bool get _isPanelLogin => widget.url.startsWith('PANEL_LOGIN:');

  String get _panelUserId {
    if (!_isPanelLogin) return '';
    final parts = widget.url.split(':');
    return parts.length >= 2 ? parts[1] : '';
  }

  String get _panelPassword {
    if (!_isPanelLogin) return '';
    final parts = widget.url.split(':');
    return parts.length >= 3 ? parts.sublist(2).join(':') : '';
  }

  @override
  void initState() {
    super.initState();
    webViewController = widget.preloadedController;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (await webViewController?.canGoBack() ?? false) {
            webViewController?.goBack();
          } else {
            if (!context.mounted) return;
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => AlertDialog(
                content: const Text('Do you want to exit from the app?'),
                actions: [
                  CustomElevatedBtn(
                    onPressed: () => SystemNavigator.pop(),
                    text: 'Yes',
                  ),
                  CustomTextBtn(
                    onPressed: () => Navigator.of(context).pop(),
                    text: 'No',
                  ),
                ],
              ),
            );
          }
        },
        child: Scaffold(
          body: Stack(
            children: [
              InAppWebView(
                initialUrlRequest:
                    _isPanelLogin ? null : URLRequest(url: WebUri(widget.url)),
                initialSettings: InAppWebViewSettings(
                  supportZoom: false,
                  javaScriptEnabled: true,
                  useWideViewPort: true,
                  loadWithOverviewMode: true,
                  domStorageEnabled: true,
                  databaseEnabled: true,
                  mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                  userAgent:
                      "Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36",
                ),
                onWebViewCreated: (controller) async {
                  webViewController = controller;
                  webviewJavaScriptHandlers(controller, context);

                  if (_isPanelLogin) {
                    final userId = _panelUserId;
                    final password = _panelPassword;
                    print("PANEL LOGIN: userId=$userId");

                    // ✅ Seedha memberlogin.aspx kholo
                    await controller.loadUrl(
                      urlRequest: URLRequest(
                        url: WebUri(
                            "https://mysvn.in/Dashboard/MemberLogin.aspx"),
                      ),
                    );
                  }
                },
                onLoadStart: (controller, url) async {
                  final startUrl = url?.toString() ?? '';
                  print("Load Start: $startUrl");
                  setState(() => isLoading = true);

                  if (startUrl.startsWith('http://') &&
                      !startUrl.startsWith('https://')) {
                    await controller.stopLoading();
                    await controller.loadUrl(
                      urlRequest: URLRequest(
                        url: WebUri(
                            startUrl.replaceFirst('http://', 'https://')),
                      ),
                    );
                  }
                },
                onLoadStop: (controller, url) async {
                  setState(() => isLoading = false);
                  final currentUrl = url?.toString() ?? '';
                  print("Loaded: $currentUrl");

                  if (currentUrl.startsWith('http://') &&
                      !currentUrl.startsWith('https://')) {
                    await controller.loadUrl(
                      urlRequest: URLRequest(
                        url: WebUri(
                            currentUrl.replaceFirst('http://', 'https://')),
                      ),
                    );
                    return;
                  }

                  // ✅ MemberLogin.aspx pe auto fill + submit
                  if (_isPanelLogin &&
                      currentUrl.contains('MemberLogin.aspx')) {
                    await Future.delayed(Duration(milliseconds: 1000));
                    await controller.evaluateJavascript(source: '''
      (function() {
        var u = document.getElementById("txtBxUsr");
        var p = document.getElementById("txtPwd");
        var b = document.getElementById("Submit");
        console.log("u=" + (u?"FOUND":"NULL") + " p=" + (p?"FOUND":"NULL") + " b=" + (b?"FOUND":"NULL"));
        if (u && p && b) {
          u.value = "$_panelUserId";
          p.value = "$_panelPassword";
          b.click();
          console.log("SUBMITTED!");
        }
      })();
    ''');
                    return;
                  }

                  // ✅ Logout handler
                  await controller.evaluateJavascript(source: '''
    var l = document.querySelector('a[href="logout.aspx"]');
    if (l) {
      l.addEventListener('click', function(e) {
        e.preventDefault();
        window.flutter_inappwebview.callHandler('logoutHandler');
      });
    }
  ''');

                  // ✅ Viewport
                  await controller.evaluateJavascript(source: '''
    var m = document.querySelector('meta[name=viewport]');
    if (!m) { m = document.createElement('meta'); m.name='viewport'; document.head.appendChild(m); }
    m.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no';
  ''');
                },
                onLoadError: (controller, url, code, message) {
                  print("Error: $code | $message | URL: $url");
                  setState(() => isLoading = false);
                },
                onConsoleMessage: (controller, msg) {
                  print("JS: ${msg.message}");
                },
                onDownloadStartRequest: (controller, url) async {
                  await controller.evaluateJavascript(
                    source: blobToBinaryJsCode.replaceAll(
                      "blobUrlPlaceholder",
                      url.url.toString(),
                    ),
                  );
                },
              ),
              if (isLoading)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 8)
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        CircularProgressIndicator(),
                        SizedBox(width: 16),
                        Text("Please wait..."),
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

  final String blobToBinaryJsCode = r"""
    var xhr = new XMLHttpRequest();
    var blobUrl = "blobUrlPlaceholder";
    xhr.open('GET', blobUrl, true);
    xhr.responseType = 'blob';
    xhr.onload = function(e) {
        if (this.status == 200) {
            var blob = this.response;
            var reader = new FileReader();
            reader.readAsDataURL(blob);
            reader.onloadend = function() {
                var base64data = reader.result.split(',')[1];
                var mimeType = blob.type;
                window.flutter_inappwebview.callHandler('blobToBinaryHandler', base64data, mimeType);
            };
        }
    };
    xhr.send();
  """;

  void webviewJavaScriptHandlers(
      InAppWebViewController controller, BuildContext context) {
    controller.addJavaScriptHandler(
      handlerName: 'blobToBinaryHandler',
      callback: (data) async {
        if (data.isNotEmpty) {
          final String byteString = data[0];
          final String receivedMimeType = data[1];
          final String ext = _mapMimeTypeToYourExtension(receivedMimeType);
          if (byteString.isNotEmpty && ext.isNotEmpty) {
            await _createFileFromBytes(byteString,
                'downloaded_file_${DateTime.now().microsecondsSinceEpoch}.$ext');
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Invalid binary data or MIME type.')),
            );
          }
        }
      },
    );

    controller.addJavaScriptHandler(
      handlerName: 'logoutHandler',
      callback: (args) async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        if (context.mounted) {
          context.goNamed(AppPages.loginmemeber);
        }
      },
    );
  }

  String _mapMimeTypeToYourExtension(String mimeType) {
    if (mimeType.startsWith('image/')) return mimeType.split('/').last;
    if (mimeType == 'application/pdf') return 'pdf';
    if (mimeType == 'text/plain') return 'txt';
    return 'bin';
  }

  Future<void> _createFileFromBytes(String byteString, String fileName) async {
    try {
      await _requestPermissions();
      Directory? directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists())
        directory = await getExternalStorageDirectory();
      if (directory != null) {
        final file = File('${directory.path}/$fileName');
        await file.writeAsBytes(base64Decode(byteString));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('File downloaded successfully.'),
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () async {
                final result = await OpenFile.open(file.path);
                if (result.type != ResultType.done) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Error opening file.')),
                  );
                }
              },
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving file: $e')),
      );
    }
  }

  Future<void> _requestPermissions() async {
    for (var permission in [
      Permission.storage,
      Permission.manageExternalStorage,
      Permission.accessMediaLocation,
    ]) {
      if (await permission.status.isDenied) await permission.request();
    }
  }
}
