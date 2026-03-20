import 'dart:io';

import 'dart:ui';
import 'dart:ui';


import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../constants/app_cache.dart';


class EVisitingCard extends StatefulWidget {
  const EVisitingCard({super.key});

  @override
  State<EVisitingCard> createState() => _EVisitingCardState();
}

class _EVisitingCardState extends State<EVisitingCard> {
  final AppCache cache = AppCache();

  String memberName = "";
  String mobileNo = "";
  String stateName = "";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final name = await cache.getMemberName() ?? "";
    final mobile = await cache.getMobileNo() ?? "";
    final state = await cache.getStateName() ?? "";
    print("DEBUG NAME: $name");
    print("DEBUG MOBILE: $mobile");
    print("DEBUG STATE: $state");

    setState(() {
      memberName = name;
      mobileNo = mobile;
      stateName = state;
    });
  }

  /// Visiting Card UI
  Widget _buildCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            spreadRadius: 3,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Color(0xFF4A00E0)),
              ),
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memberName.isNotEmpty ? memberName : "Loading...",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stateName.isNotEmpty ? stateName : "",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Divider(color: Colors.white70, thickness: 1),
          const SizedBox(height: 20),
          if (mobileNo.isNotEmpty)
            Row(
              children: [
                const Icon(Icons.phone, color: Colors.white),
                const SizedBox(width: 15),
                Text(mobileNo,
                    style: const TextStyle(fontSize: 16, color: Colors.white)),
              ],
            ),
        ],
      ),
    );
  }

  /// Share Button (Simple)
  Widget _buildShareButton() {
    return ElevatedButton.icon(
      icon: const Icon(Icons.share, color: Colors.white, size: 20),
      label: const Text("Share", style: TextStyle(color: Colors.white)),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurple,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: () {
        String visitingCardInfo =
            "Name: $memberName\nMobile: $mobileNo\nState: $stateName";
        Share.share(visitingCardInfo);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'E-Visiting Card',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildCard(),
              const SizedBox(height: 20),
              _buildShareButton(),
            ],
          ),
        ),
      ),
    );
  }
}

