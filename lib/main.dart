import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sika_check/fraud_number_checker_screen.dart' show FraudNumberCheckerScreen;
import 'package:sika_check/fraud_report_screen.dart' show ReportFraudScreen;
import 'package:sika_check/fraud_statistics_screen.dart' show FraudStatisticsScreen;
import 'package:sika_check/services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp();
    print('Firebase initialized successfully');
    
    // Initialize Firebase services
    try {
      await FirebaseService.setupPushNotifications();
      print('Push notifications setup completed');
    } catch (e) {
      print('Push notifications setup failed: $e');
    }
    
    try {
      await FirebaseService.logAppOpen();
      print('App open logged successfully');
    } catch (e) {
      print('App open logging failed: $e');
    }
  } catch (e) {
    print('Firebase initialization failed: $e');
  }
  
  runApp(SikaCheckApp());
}

class SikaCheckApp extends StatelessWidget {
  const SikaCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SikaCheck',
      theme: ThemeData(
        primarySwatch: Colors.yellow,
      ),
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 5, 30, 65),
        title: Text('SikaCheck Home'),
        titleTextStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      body: Column(
        children: [
          SizedBox(height: 50),
          Expanded(
            child: Stack(
              children: [
                FeatureCard(
                  icon: Icons.check,
                  title: 'Sika Check',
                  description: 'Check if a number is associated with scams.',
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Column(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.2,
                      ),
                      Container(
                        height: 110,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 8, 71, 160),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 80.0),
                  child: ListView(
                    padding: EdgeInsets.all(10),
                    children: [
                      FeatureCard(
                        icon: Icons.search,
                        title: 'Fraud Number Checker',
                        description: 'Check if a number is associated with scams.',
                      ),
                      FeatureCard(
                        icon: Icons.report,
                        title: 'Report Fraud',
                        description: 'Report suspicious activities anonymously.',
                      ),
                      FeatureCard(
                        icon: Icons.analytics,
                        title: 'Fraud Statistics',
                        description: 'View community fraud reports and statistics.',
                      ),
                      FeatureCard(
                        icon: Icons.shield,
                        title: 'Daily Safety Tips',
                        description: 'Learn how to protect yourself from mobile money fraud.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const FeatureCard({super.key, 
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      child: ListTile(
        leading: Icon(icon, size: 40, color: const Color.fromARGB(255, 5, 75, 132)),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        onTap: () {
          if (title == 'Fraud Number Checker') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => FraudNumberCheckerScreen()),
            );
          } else if (title == 'Report Fraud') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ReportFraudScreen()),
            );
          } else if (title == 'Fraud Statistics') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => FraudStatisticsScreen()),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Coming Soon: $title')),
            );
          }
        },
      ),
    );
  }
}
