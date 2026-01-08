import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomFadeTransition extends CustomTransitionPage<void> {
  CustomFadeTransition({
    required LocalKey super.key,
    required super.child,
  }) : super(transitionsBuilder:
            (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        });
}

class CustomSlideTransition extends CustomTransitionPage<void> {
  CustomSlideTransition({
    required LocalKey super.key,
    required super.child,
  }) : super(transitionsBuilder:
            (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeOut;

          var tween =
              Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        });
}
