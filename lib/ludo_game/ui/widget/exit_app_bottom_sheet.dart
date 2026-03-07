import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ludo_game/ludo_game/ui/common/app_common_bottom_sheet.dart';
import 'package:ludo_game/ludo_game/ui/common/common_action_btn.dart';
import 'package:ludo_game/res/const_text.dart';

class ExitAppBottomSheet extends StatelessWidget {

  const ExitAppBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {

    return AppCommonBottomSheet(
      child: Column(
        children: [

          const ConstText(
            text: "Exit Game",
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),

          const SizedBox(height: 10),

          const ConstText(
            text: "Are you sure you want to exit the application?",
            textAlign: TextAlign.center,
            color: Colors.white70,
          ),

          const SizedBox(height: 20),

          Row(
            children: [

              Expanded(
                child: GameActionButton(
                  text: "CANCEL",
                  enabled: true,
                  onTap: () => Navigator.pop(context),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: GameActionButton(
                  text: "EXIT",
                  enabled: true,
                  onTap: () {
                    SystemNavigator.pop();
                  },
                ),
              ),

            ],
          ),
          const SizedBox(height: 10),

        ],
      ),
    );
  }
}