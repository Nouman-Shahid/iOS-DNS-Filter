
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sizer/sizer.dart';

import '../../Theme/app_colors.dart';


class CloseIcon extends StatelessWidget {
  final double? Size_icons;
  final VoidCallback? onTap;
  final bool fromSettings;

  CloseIcon({
    super.key,
    this.Size_icons = 20,
    this.onTap,
    this.fromSettings = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26.45.px,
      height: 27.2,
      decoration: BoxDecoration(
        color: AppColors.buttonBackgroundColor,
        shape: BoxShape.circle,
      ),
      child: fromSettings == true ?
          SvgPicture.asset('assets/icons/setting_cross.svg') :
      IconButton(
        icon: Icon(Icons.close),
        color: Colors.white,
        onPressed: (){
          onTap == null ? Navigator.pop(context) : onTap!();
        },
        iconSize: Size_icons,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),

      ),
    );
  }
}
