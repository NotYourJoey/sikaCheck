import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sika_check/services/firebase_service.dart';

class FraudStatisticsScreen extends StatefulWidget {
  const FraudStatisticsScreen({super.key});

  @override
  _FraudStatisticsScreenState createState() => _FraudStatisticsScreenState();
}

class _FraudStatisticsScreenState extends State<FraudStatisticsScreen> {
  Map<String, dynamic> _statistics = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    try {
      final stats = await FirebaseService.getFraudStatistics();
      setState(() {
        _statistics = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading statistics: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 5, 30, 65),
        title: Text("Fraud Statistics"),
        titleTextStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _isLoading = true;
              });
              _loadStatistics();
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatisticsCards(),
                  SizedBox(height: 30),
                  Text(
                    "Recent Fraud Reports",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 5, 30, 65),
                    ),
                  ),
                  SizedBox(height: 16),
                  _buildRecentReports(),
                ],
              ),
            ),
    );
  }

  Widget _buildStatisticsCards() {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          "Total Fraud Numbers",
          "${_statistics['total_fraud_numbers'] ?? 0}",
          Icons.phone_disabled,
          Colors.red,
        ),
        _buildStatCard(
          "Total Reports",
          "${_statistics['total_reports'] ?? 0}",
          Icons.report,
          Colors.orange,
        ),
        _buildStatCard(
          "Recent Reports",
          "${_statistics['recent_reports'] ?? 0}",
          Icons.trending_up,
          Colors.blue,
        ),
        _buildStatCard(
          "Community Members",
          "Active",
          Icons.people,
          Colors.green,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentReports() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseService.getRecentFraudReports(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text("Error loading recent reports"),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        final reports = snapshot.data?.docs ?? [];

        if (reports.isEmpty) {
          return Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.inbox, size: 50, color: Colors.grey),
                  SizedBox(height: 10),
                  Text(
                    "No recent reports",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: reports.length,
          itemBuilder: (context, index) {
            final report = reports[index].data() as Map<String, dynamic>;
            final timestamp = report['reported_at'] as Timestamp?;
            
            return Card(
              margin: EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getScamTypeColor(report['scam_type'] ?? ''),
                  child: Icon(
                    _getScamTypeIcon(report['scam_type'] ?? ''),
                    color: Colors.white,
                  ),
                ),
                title: Text(
                  report['phone_number'] ?? 'Unknown',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(report['scam_type'] ?? 'Unknown scam type'),
                    if (timestamp != null)
                      Text(
                        _formatTimestamp(timestamp),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
                trailing: Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  _showReportDetails(report);
                },
              ),
            );
          },
        );
      },
    );
  }

  Color _getScamTypeColor(String scamType) {
    switch (scamType.toLowerCase()) {
      case 'fake promotion':
        return Colors.orange;
      case 'fake momo reversal':
        return Colors.red;
      case 'impersonating mtn staff':
        return Colors.purple;
      case 'online marketplace scam':
        return Colors.blue;
      case 'investment scam':
        return Colors.green;
      case 'loan scam':
        return Colors.brown;
      default:
        return Colors.grey;
    }
  }

  IconData _getScamTypeIcon(String scamType) {
    switch (scamType.toLowerCase()) {
      case 'fake promotion':
        return Icons.local_offer;
      case 'fake momo reversal':
        return Icons.money_off;
      case 'impersonating mtn staff':
        return Icons.person_off;
      case 'online marketplace scam':
        return Icons.shopping_cart;
      case 'investment scam':
        return Icons.trending_up;
      case 'loan scam':
        return Icons.account_balance;
      default:
        return Icons.warning;
    }
  }

  String _formatTimestamp(Timestamp timestamp) {
    final now = DateTime.now();
    final reportTime = timestamp.toDate();
    final difference = now.difference(reportTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  void _showReportDetails(Map<String, dynamic> report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Report Details"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Phone: ${report['phone_number'] ?? 'Unknown'}"),
            SizedBox(height: 8),
            Text("Scam Type: ${report['scam_type'] ?? 'Unknown'}"),
            if (report['description'] != null && report['description'].isNotEmpty) ...[
              SizedBox(height: 8),
              Text("Description: ${report['description']}"),
            ],
            if (report['reported_at'] != null) ...[
              SizedBox(height: 8),
              Text("Reported: ${_formatTimestamp(report['reported_at'])}"),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Close"),
          ),
        ],
      ),
    );
  }
}


