import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class Brand {
  const Brand({
    required this.name,
    required this.wordmarkLead,
    required this.wordmarkAccent,
    required this.title,
    required this.welcome,
    required this.tagline,
    required this.loaderTag,
    required this.email,
    required this.logo,
    required this.icon,
    required this.ink,
    required this.paper,
    required this.muted,
    required this.accent,
    required this.accentBright,
    required this.mark,
  });

  final String name;
  final String wordmarkLead;
  final String wordmarkAccent;
  final String title;
  final String welcome;
  final String tagline;
  final String loaderTag;
  final String email;
  final String logo;
  final String icon;
  final Color ink;
  final Color paper;
  final Color muted;
  final Color accent;
  final Color accentBright;
  final Color mark;

  String get wordmark => '$wordmarkLead$wordmarkAccent';

  static Future<Brand> load() async {
    final raw = await rootBundle.loadString('assets/brand.json');
    return Brand.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  factory Brand.fromJson(Map<String, dynamic> json) {
    final colors = json['colors'] as Map<String, dynamic>? ?? {};
    return Brand(
      name: json['name'] as String? ?? 'Aqua SRS',
      wordmarkLead: json['wordmarkLead'] as String? ?? 'AQUA',
      wordmarkAccent: json['wordmarkAccent'] as String? ?? 'SRS',
      title: json['title'] as String? ?? 'Aqua SRS',
      welcome: json['welcome'] as String? ?? 'Bienvenue',
      tagline: json['tagline'] as String? ?? '',
      loaderTag: json['loaderTag'] as String? ?? '',
      email: json['email'] as String? ?? '',
      logo: json['logo'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      ink: _color(colors['ink'], const Color(0xFF062028)),
      paper: _color(colors['paper'], const Color(0xFFF2F7F7)),
      muted: _color(colors['muted'], const Color(0xFF5A6E72)),
      accent: _color(colors['accent'], const Color(0xFF0E6E78)),
      accentBright: _color(colors['accentBright'], const Color(0xFF2BB8C4)),
      mark: _color(colors['mark'], const Color(0xFF1497A6)),
    );
  }
}

Color _color(Object? value, Color fallback) {
  if (value is! String) return fallback;
  var hex = value.replaceFirst('#', '');
  if (hex.length == 6) hex = 'FF$hex';
  if (hex.length != 8) return fallback;
  return Color(int.parse(hex, radix: 16));
}
