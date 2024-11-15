import 'package:adblocker/Utils/UI/close_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sizer/sizer.dart';

class SettingsAppBar extends StatelessWidget implements PreferredSizeWidget{
  const SettingsAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text('Settings', style: Theme.of(context).textTheme.headlineLarge?.copyWith(
        height: 1,
        letterSpacing: 0,

      ),),
      actions: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container( margin: EdgeInsets.only(right: 1.w),
              child: CloseIcon(fromSettings: true)),
        )
      ],
      centerTitle: false,
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
    );
  }
  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}
