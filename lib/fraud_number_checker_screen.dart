import 'package:flutter/material.dart';
import 'package:sika_check/services/firebase_service.dart';

class FraudNumberCheckerScreen extends StatefulWidget {
  @override
  _FraudNumberCheckerScreenState createState() => _FraudNumberCheckerScreenState();
}

class _FraudNumberCheckerScreenState extends State<FraudNumberCheckerScreen> {
  final _controller = TextEditingController();
  bool _isLoading = false;
  bool? _isFraud;
  Map<String, dynamic>? _fraudDetails;
  String _lastCheckedNumber = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 5, 30, 65),
        title: Text("Fraud Number Checker"),
        titleTextStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: "Enter phone number",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
                hintText: "e.g., 0240000000",
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _checkNumber,
                child: _isLoading 
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text("Check Number", style: TextStyle(fontSize: 16)),
              ),
            ),
            SizedBox(height: 20),
            if (_isFraud != null) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    if (_isFraud == true) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.warning, color: Colors.red, size: 30),
                  SizedBox(width: 10),
                  Text(
                    "⚠️ FRAUD ALERT",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text(
                "Phone Number: $_lastCheckedNumber",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade800,
                ),
              ),
              SizedBox(height: 5),
              Text(
                "This number has been reported for fraud.",
                style: TextStyle(fontSize: 16, color: Colors.red.shade800),
              ),
              if (_fraudDetails != null) ...[
                SizedBox(height: 10),
                Text(
                  "Reports: ${_fraudDetails!['reports_count'] ?? 0}",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                if (_fraudDetails!['scam_types'] != null && (_fraudDetails!['scam_types'] as List).isNotEmpty) ...[
                  SizedBox(height: 5),
                  Text(
                    "Scam Types: ${(_fraudDetails!['scam_types'] as List).join(', ')}",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
                if (_fraudDetails!['last_reported'] != null) ...[
                  SizedBox(height: 5),
                  Text(
                    "Last Reported: ${_formatTimestamp(_fraudDetails!['last_reported'])}",
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ],
              // Debug info
              SizedBox(height: 10),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "Debug: Found ${_fraudDetails?.length ?? 0} fields in fraud details",
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      return Card(
        color: Colors.green.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 30),
                  SizedBox(width: 10),
                  Text(
                    "✅ SAFE",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text(
                "Phone Number: $_lastCheckedNumber",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                ),
              ),
              SizedBox(height: 5),
              Text(
                "No reports found for this number.",
                style: TextStyle(fontSize: 16, color: Colors.green.shade800),
              ),
            ],
          ),
        ),
      );
    }
  }

  String _formatTimestamp(dynamic timestamp) {
    try {
      if (timestamp is DateTime) {
        return timestamp.toString().substring(0, 19);
      } else if (timestamp != null) {
        return timestamp.toString();
      }
      return 'Unknown';
    } catch (e) {
      return 'Error formatting timestamp';
    }
  }

  Future<void> _checkNumber() async {
    final number = _controller.text.trim();
    if (number.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter a phone number")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _isFraud = null;
      _fraudDetails = null;
      _lastCheckedNumber = number;
    });

    try {
      print('Checking number: $number');
      
      // Check if number is fraud
      final isFraud = await FirebaseService.checkFraudNumber(number);
      print('Is fraud: $isFraud');
      
      // Get fraud details if it's a fraud number
      Map<String, dynamic>? fraudDetails;
      if (isFraud) {
        fraudDetails = await FirebaseService.getFraudNumberDetails(number);
        print('Fraud details: $fraudDetails');
      }

      // Log analytics
      await FirebaseService.logFraudCheck(number, isFraud);

      setState(() {
        _isFraud = isFraud;
        _fraudDetails = fraudDetails;
        _isLoading = false;
      });
    } catch (e) {
      print('Error in _checkNumber: $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error checking number: $e")),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
