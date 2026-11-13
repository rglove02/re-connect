import 'package:flutter/material.dart';

// A stateless widget that represents the Terms of Service page of the app, displaying the terms and conditions for using the application.
class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms of Service')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Last updated: January 2026',
              style: TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 16),

            _Section(
              heading: '1. Acceptance of Terms',
              body:
                  'By downloading, accessing, or using this app, you agree to '
                  'be bound by these Terms of Service. If you do not agree to '
                  'these terms, please do not use the app.',
            ),
            _Section(
              heading: '2. Use of the Service',
              body:
                  'You agree to use the app only for lawful purposes and in a '
                  'manner that does not infringe the rights of, or restrict '
                  'the use of, this app by any third party.',
            ),
            _Section(
              heading: '3. Accounts',
              body:
                  'You are responsible for maintaining the confidentiality of '
                  'your account credentials and for all activity that occurs '
                  'under your account. Notify us immediately of any '
                  'unauthorized use.',
            ),
            _Section(
              heading: '4. User Content',
              body:
                  'You retain ownership of content you submit. By submitting '
                  'content, you grant us a non-exclusive, worldwide license to '
                  'display and distribute that content within the app.',
            ),
            _Section(
              heading: '5. Termination',
              body:
                  'We may suspend or terminate your access to the app at any '
                  'time if you violate these terms or engage in conduct that '
                  'harms other users or the service.',
            ),
            _Section(
              heading: '6. Disclaimer',
              body:
                  'The app is provided "as is" and "as available" without '
                  'warranties of any kind, express or implied, including but '
                  'not limited to fitness for a particular purpose.',
            ),
            _Section(
              heading: '7. Limitation of Liability',
              body:
                  'To the maximum extent permitted by law, we are not liable '
                  'for any indirect, incidental, or consequential damages '
                  'arising from your use of the app.',
            ),
            _Section(
              heading: '8. Changes to These Terms',
              body:
                  'We may update these terms from time to time. Continued use '
                  'of the app after changes take effect constitutes acceptance '
                  'of the revised terms.',
            ),
            _Section(
              heading: '9. Contact',
              body:
                  'Questions about these terms? Contact us at '
                  'legal@example.com.',
            ),
          ],
        ),
      ),
    );
  }
}

// A private widget that represents a section of the Terms of Service, displaying a heading and corresponding body text.
class _Section extends StatelessWidget {
  final String heading;
  final String body;

  const _Section({required this.heading, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(fontSize: 15, height: 1.6)),
        ],
      ),
    );
  }
}