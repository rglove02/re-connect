import 'package:flutter/material.dart';

class PolicyPage extends StatelessWidget {
  final String title;
  final String body;

  const PolicyPage({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Text(
          body,
          style: const TextStyle(fontSize: 15, height: 1.6),
        ),
      ),
    );
  }
}

// --- Content constants, kept in one place for easy editing of the privacy policy and terms of service. ---

const String privacyPolicyBody = '''
Last updated: October 2026

1. Information We Collect
We collect information you provide directly, such as your name, email address, and profile details when you create an account. We also collect usage data such as pages viewed and features used.

2. How We Use Your Information
We use your information to operate and improve the app, personalize your experience, send service-related notices, and respond to support requests.

3. Sharing of Information
We do not sell your personal information. We may share data with service providers who help us run the app, subject to confidentiality obligations.

4. Call History (Android only)
If you turn on "Log calls automatically", the app reads your phone's call history to find calls with contacts you have saved in the app. Only the contact and the timestamp/date are stored locally. Anything else is not stored. You can turn this off anytime.

5. Data Retention
We retain your data for as long as your account is active, or as needed to comply with legal obligations.

6. Your Rights
You may request access to, correction of, or deletion of your personal data at any time through the Settings page.

''';

const String termsOfServiceBody = '''
Last updated: January 2026

1. Acceptance of Terms
By using this app, you agree to these Terms of Service. If you do not agree, please do not use the app.

2. Use of the Service
You agree to use the app only for lawful purposes and in a way that does not infringe the rights of others.

3. Accounts
You are responsible for maintaining the confidentiality of your account credentials and for all activity under your account.

4. Content
You retain ownership of content you submit. By submitting content, you grant us a license to display and distribute it within the app.

5. Termination
We may suspend or terminate your access if you violate these terms.

6. Disclaimer
The app is provided "as is" without warranties of any kind.

''';