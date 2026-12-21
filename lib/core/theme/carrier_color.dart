import 'package:flutter/material.dart';

Color carrierColor(String name) => switch (name) {
      'Genakom' || 'Genakom VIP' => const Color(0xFFCF481A),
      'Wasalli' => const Color(0xFF7743BD),
      'Daleeli' => const Color(0xFF008479),
      'Asyad' => const Color(0xFF245CC3),
      _ => Colors.blue,
    };
