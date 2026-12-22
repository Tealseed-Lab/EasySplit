import 'package:easysplit_flutter/common/stores/app_store.dart';
import 'package:easysplit_flutter/common/theme/app_colors.dart';
import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:easysplit_flutter/common/widgets/buttons/navigation_button.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _SettingsPageState();
  }
}

class _SettingsPageState extends State<SettingsPage> {
  final AppStore _appStore = locator<AppStore>();

  @override
  void initState() {
    super.initState();
    _appStore.fetchAppVersion();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Theme.of(context).colorScheme.surface,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: NavigationButton(
                  onNavigate: () => RouteUtils.toHome(context),
                  handlesSystemBack: true,
                  svgIconPath: Assets.arrowLeft,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  iconBackgroundColor: AppColors.buttonGrey,
                ),
              ),
              const SizedBox(height: 54),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Center(
                  child: SvgPicture.asset(
                    Assets.iconName,
                    width: 207,
                    height: 132,
                  ),
                ),
              ),
              const SizedBox(height: 56),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: GestureDetector(
                      onTap: () {
                        RouteUtils.openSample(context);
                      },
                      child: Container(
                        width: double.infinity,
                        color: AppColors.cardGrey,
                        padding: const EdgeInsets.all(16.0),
                        child: const Text(
                          trySampleProcessTitle,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      color: AppColors.cardGrey,
                      child: Column(
                        children: [
                          _SettingsTile(
                            title: aboutEasySplitTitle,
                            onTap: () =>
                                RouteUtils.openWebView(context, url: aboutUrl),
                          ),
                          _divider,
                          _SettingsTile(
                            title: easySplitFAQTitle,
                            onTap: () => RouteUtils.openWebView(context,
                                url: faqUrl, headerColor: AppColors.faqHeader),
                          ),
                          _divider,
                          _SettingsTile(
                            title: feedbackTitle,
                            onTap: () => RouteUtils.openWebView(context,
                                url: feedbackUrl,
                                headerColor: AppColors.cardGrey),
                          ),
                          _divider,
                          _SettingsTile(
                            title: privacyPolicyTitle,
                            onTap: () => RouteUtils.openWebView(context,
                                url: privacyPolicyUrl),
                          ),
                          _divider,
                          _SettingsTile(
                            title: termsOfServiceTitle,
                            onTap: () => RouteUtils.openWebView(context,
                                url: termsOfServiceUrl),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Observer(
                        builder: (_) => Text(
                          'V${_appStore.appVersion}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.labelSecondary,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      const SizedBox(height: 67),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _divider = Divider(
  color: AppColors.separator,
  height: 1,
  indent: 16,
  endIndent: 16,
);

/// A row of the links card.
class _SettingsTile extends StatelessWidget {
  const _SettingsTile({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
