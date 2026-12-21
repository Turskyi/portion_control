import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:portion_control/res/constants/constants.dart' as constants;
import 'package:portion_control/ui/widgets/responsive_content.dart';
import 'package:url_launcher/url_launcher.dart';

class PrivacyPolicyPageContent extends StatelessWidget {
  const PrivacyPolicyPageContent({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData themeData = Theme.of(context);
    final Color linkColor = themeData.colorScheme.primary;
    final TextTheme textTheme = themeData.textTheme;
    final double? titleMediumFontSize = textTheme.titleMedium?.fontSize;
    final double? titleLargeFontSize = textTheme.titleLarge?.fontSize;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        constants.kHorizontalIndent,
        MediaQuery.paddingOf(context).top,
        constants.kHorizontalIndent,
        80.0,
      ),
      child: ResponsiveContent(
        child: Column(
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SelectionArea(
              child: HtmlWidget(
                translate(
                  'privacy_policy.content_html',
                  args: <String, Object?>{'appName': constants.kAppName},
                ),
                textStyle: textTheme.titleMedium,
              ),
            ),
            Text(
              translate('contact_us.title'),
              style: TextStyle(
                fontSize: titleLargeFontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              translate('privacy_policy.contact_us_prompt'),
              style: TextStyle(fontSize: titleMediumFontSize),
            ),
            Text.rich(
              TextSpan(
                text: translate('contact_us.email_label'),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: titleMediumFontSize,
                ),
                children: <InlineSpan>[
                  TextSpan(
                    text: 'privacy@${constants.kCompanyDomain}',
                    style: TextStyle(
                      color: linkColor,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        final Uri emailLaunchUri = Uri(
                          scheme: constants.kMailToScheme,
                          path: 'privacy@${constants.kCompanyDomain}',
                        );
                        launchUrl(emailLaunchUri);
                      },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
