import 'package:flutter/material.dart';
import 'package:updat/updat.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Updat Test',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  static const String githubUser = "qasimovv";
  static const String githubRepo = "updat_test_app";
  static const String currentVersion = "1.0.0";

  Future<String> getLatestVersion() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.github.com/repos/$githubUser/$githubRepo/releases/latest'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        String tagName = data['tag_name'];
        if (tagName.startsWith('v')) {
          tagName = tagName.substring(1);
        }
        return tagName;
      }
      return currentVersion;
    } catch (e) {
      print('Error getting latest version: $e');
      return currentVersion;
    }
  }

  Future<String> getBinaryUrl(String? latestVersion) async {
    try {
      final response = await http.get(
        Uri.parse('https://api.github.com/repos/$githubUser/$githubRepo/releases/latest'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final assets = data['assets'] as List;

        for (var asset in assets) {
          if (asset['name'].toString().endsWith('.dmg')) {
            return asset['browser_download_url'];
          }
        }
      }
      return '';
    } catch (e) {
      print('Error getting binary URL: $e');
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Updat Test App'),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.rocket_launch,
              size: 100,
              color: Colors.blue,
            ),
            const SizedBox(height: 30),
            Text(
              'Current Version: $currentVersion',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 50),
            UpdatWidget(
              currentVersion: currentVersion,
              getLatestVersion: getLatestVersion,
              getBinaryUrl: getBinaryUrl,
              appName: "UpdatTestApp",
              openOnDownload: true,
              closeOnInstall: false,
            ),
          ],
        ),
      ),
    );
  }
}