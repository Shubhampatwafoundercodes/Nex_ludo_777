import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/smooth_page_route.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/edit_profile_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/account_view.dart';

export 'edit_profile_screen.dart';
export 'payout_settings_screen.dart';
export 'policy_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AccountView(
      onBackTap: () {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      },
      onEditProfileTap: () {
        Navigator.push(
          context,
          SmoothPageRoute(child: const EditProfileScreen()),
        );
      },
    );
  }
}
