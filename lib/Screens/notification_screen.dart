import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../models/user_model.dart';

// The NotificationModel class for parsing the JSON response.


// Function to fetch the notifications from the API.
Future<List<NotificationModel>> fetchNotifications() async {
  final response = await http.get(Uri.parse('https://oklifecare.com/Dashboard/API/RechargeAPI.aspx?reqtype=notification'));

  // Print the raw JSON response for debugging
  print("API Response Body:");
  print(response.body);

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonMap = jsonDecode(response.body);

    // Check if the API call was successful based on the "Status" field
    if (jsonMap['Status'] == 'True') {
      // Access the "Data" key, which holds the list of notifications
      List<dynamic> dataList = jsonMap['Data'];

      // Map the list of JSON objects to a list of NotificationModel objects.
      return dataList.map((json) => NotificationModel.fromJson(json)).toList();
    } else {
      // Handle cases where the API call was not successful
      throw Exception('API response status is not true: ${jsonMap['Message']}');
    }
  } else {
    // If the server did not return a 200 OK response, throw an exception.
    throw Exception('Failed to load notifications with status code: ${response.statusCode}');
  }
}

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late Future<List<NotificationModel>> _futureNotifications;

  @override
  void initState() {
    super.initState();
    // Start fetching the data when the screen initializes.
    _futureNotifications = fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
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
      body: FutureBuilder<List<NotificationModel>>(
        future: _futureNotifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Show a loading indicator while the data is being fetched.
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF4A00E0)),
            );
          } else if (snapshot.hasError) {
            // Show an error message if the API call fails.
            return Center(
              child: Text(
                'Failed to load notifications: ${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
            );
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            // If data is available, display the notifications in a list.
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final notification = snapshot.data![index];
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.notifications, color: Color(0xFF4A00E0), size: 24),
                            const SizedBox(width: 8),
                            // Text(
                            //   'notification.appNotification',
                            //   style: const TextStyle(
                            //     fontSize: 16,
                            //     fontWeight: FontWeight.bold,
                            //     color: Color(0xFF4A00E0),
                            //   ),
                            // ),\
                            Text(
                              notification.appNotification,
                              style: const TextStyle(fontSize: 15, color: Colors.black87),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Text(
                        //   notification.appNotification,
                        //   style: const TextStyle(fontSize: 15, color: Colors.black87),
                        // ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            // Show a "no data" message if the list is empty.
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // This part uses a placeholder asset as in your original code.
                  Image.asset(
                    'assets/no_Data.png',
                    height: 350,
                    width: 350,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No notifications to display',
                    style: TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}