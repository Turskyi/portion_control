import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:portion_control/domain/models/exceptions/email_launch_exception.dart';
import 'package:portion_control/res/constants/constants.dart' as constants;
import 'package:url_launcher/url_launcher.dart';

abstract class FeedbackEmailService {
  const FeedbackEmailService();

  /// Sends feedback email.
  /// Uses [url_launcher] `mailto:` on Web/macOS,
  /// and [FlutterEmailSender] on mobile platforms.
  Future<void> sendFeedbackEmail({
    required String subject,
    required String text,
    required String attachmentPath,
  });
}

class FeedbackEmailServiceImpl implements FeedbackEmailService {
  const FeedbackEmailServiceImpl();

  @override
  Future<void> sendFeedbackEmail({
    required String subject,
    required String text,
    required String attachmentPath,
  }) async {
    if (kIsWeb || (!kIsWeb && Platform.isMacOS)) {
      final Uri emailLaunchUri = Uri(
        scheme: constants.kMailToScheme,
        path: constants.kSupportEmail,
        queryParameters: <String, String>{
          constants.kSubjectParameter: subject,
          constants.kBodyParameter: text,
        },
      );

      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        throw const EmailLaunchException('error.launch_email_failed');
      }
    } else {
      final Email email = Email(
        subject: subject,
        body: text,
        recipients: <String>[constants.kSupportEmail],
        attachmentPaths: attachmentPath.trim().isNotEmpty
            ? <String>[attachmentPath]
            : <String>[],
      );
      await FlutterEmailSender.send(email);
    }
  }
}
