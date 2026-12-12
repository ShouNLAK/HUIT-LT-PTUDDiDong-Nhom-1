import 'package:flutter/material.dart';

class ChuyenTrang {
  static PageRoute<T> taoRouteMuot<T>(Widget manHinh) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => manHinh,
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        Animation<double> doMo = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );
        Animation<Offset> truot = animation.drive(
          Tween<Offset>(
            begin: const Offset(0.06, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
        );
        return FadeTransition(
          opacity: doMo,
          child: SlideTransition(position: truot, child: child),
        );
      },
    );
  }

  static Future<T?> moManHinh<T>(BuildContext context, Widget manHinh) {
    return Navigator.of(context).push<T>(taoRouteMuot<T>(manHinh));
  }

  static Future<T?> thayTheManHinh<T>(BuildContext context, Widget manHinh) {
    return Navigator.of(context).pushReplacement<T, void>(taoRouteMuot<T>(manHinh));
  }

  static Future<T?> datLamManHinhGoc<T>(BuildContext context, Widget manHinh) {
    return Navigator.of(context).pushAndRemoveUntil<T>(
      taoRouteMuot<T>(manHinh),
      (route) => false,
    );
  }
}

