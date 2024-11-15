import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sizer/sizer.dart';

import '../../modules/settings/view/settings.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget{
  const CustomAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text('Adblocker', style: Theme.of(context).textTheme.displayLarge?.copyWith(
        fontWeight: FontWeight.w900,
        fontSize: 25.px,
        height: 1,
        letterSpacing: 0,

      ),),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 15),
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => Settings())),
            child: SvgPicture.asset('assets/icons/settings.svg'),
          ),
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
