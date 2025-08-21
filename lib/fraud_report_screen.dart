
import 'package:flutter/material.dart';
import 'package:sika_check/services/firebase_service.dart';

class ReportFraudScreen extends StatefulWidget {
  const ReportFraudScreen({super.key});

  @override
  _ReportFraudScreenState createState() => _ReportFraudScreenState();
}

class _ReportFraudScreenState extends State<ReportFraudScreen> {
  final _phoneController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _scamType;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 5, 30, 65),
        title: Text(
          "Report Fraud",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Report a Fraudulent Number",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color.fromARGB(255, 5, 30, 65),
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "Enter fraudster's phone number",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                  hintText: "e.g., 0240000000",
                ),
                maxLines: 1,
              ),
              SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _scamType,
                decoration: InputDecoration(
                  labelText: "Choose scam type",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: [
                  DropdownMenuItem(
                    value: "Fake promotion",
                    child: Text("Fake promotion"),
                  ),
                  DropdownMenuItem(
                    value: "Fake MoMo reversal",
                    child: Text("Fake MoMo reversal"),
                  ),
                  DropdownMenuItem(
                    value: "Impersonating MTN staff",
                    child: Text("Impersonating MTN staff"),
                  ),
                  DropdownMenuItem(
                    value: "Online marketplace scam",
                    child: Text("Online marketplace scam"),
                  ),
                  DropdownMenuItem(
                    value: "Investment scam",
                    child: Text("Investment scam"),
                  ),
                  DropdownMenuItem(
                    value: "Loan scam",
                    child: Text("Loan scam"),
                  ),
                  DropdownMenuItem(
                    value: "Other",
                    child: Text("Other"),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _scamType = value;
                  });
                },
              ),
              SizedBox(height: 20),
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: "Describe the fraud (optional)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                  hintText: "Provide details about what happened...",
                ),
                maxLines: 5,
              ),
              SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitReport,
                  child: _isSubmitting
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text("Submitting..."),
                        ],
                      )
                    : Text("Submit Report", style: TextStyle(fontSize: 16)),
                ),
              ),
              SizedBox(height: 20),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue),
                        SizedBox(width: 8),
                        Text(
                          "Privacy Notice",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Your report will be submitted anonymously. We use this information to help protect others from fraud.",
                      style: TextStyle(color: Colors.blue.shade700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitReport() async {
    final phoneNumber = _phoneController.text.trim();
    final description = _descriptionController.text.trim();

    // Validation
    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter a phone number")),
      );
      return;
    }

    if (_scamType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select a scam type")),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final success = await FirebaseService.reportFraud(
        phoneNumber: phoneNumber,
        scamType: _scamType!,
        description: description.isNotEmpty ? description : null,
      );

      if (success) {
        // Clear form
        _phoneController.clear();
        _descriptionController.clear();
        setState(() {
          _scamType = null;
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Fraud report submitted successfully!"),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back after a short delay
        Future.delayed(Duration(seconds: 2), () {
          Navigator.pop(context);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to submit report. Please try again."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error submitting report: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
