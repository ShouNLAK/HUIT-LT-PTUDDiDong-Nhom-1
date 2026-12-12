import 'package:flutter/material.dart';

class HieuUngXuatHien extends StatelessWidget {
  final Widget child;
  final int chiSo;
  final double doDichChuyenY;

  const HieuUngXuatHien({
    super.key,
    required this.child,
    this.chiSo = 0,
    this.doDichChuyenY = 16,
  });

  @override
  Widget build(BuildContext context) {
    int doTreMs = (chiSo.clamp(0, 8) * 45) + 220;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: doTreMs),
      curve: Curves.easeOutCubic,
      builder: (context, giaTri, noiDungCon) {
        return Opacity(
          opacity: giaTri,
          child: Transform.translate(
            offset: Offset(0, (1 - giaTri) * doDichChuyenY),
            child: noiDungCon,
          ),
        );
      },
      child: child,
    );
  }
}

