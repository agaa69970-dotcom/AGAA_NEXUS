import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  bool get isArabic => locale.languageCode == 'ar';

  static final Map<String, Map<String, String>> _values = {
    'en': {
      'app_title': 'AGAA NEXUS',
      'subtitle': 'Select a portal to initialize',
      'learning': 'LEARNING',
      'learning_desc': 'Knowledge & Skill Core',
      'creativity': 'CREATIVITY',
      'creativity_desc': 'Design & Idea Studio',
      'projects': 'PROJECTS',
      'projects_desc': 'Build & Execution Hub',
      'intelligence': 'INTELLIGENCE',
      'intelligence_desc': 'Analysis & Smart Systems',
      'status_ready': 'PHASE 01 :: READY',
      'portal_active': 'Portal initialized and ready for Phase 02 modules.',
      'back': 'Return to Nexus',
      'lang_switch': 'العربية',
    },
    'ar': {
      'app_title': 'AGAA NEXUS',
      'subtitle': 'اختر إحدى البوابات للبدء',
      'learning': 'التعلّم',
      'learning_desc': 'نواة المعرفة وتطوير المهارات',
      'creativity': 'الإبداع',
      'creativity_desc': 'استوديو التصميم والأفكار',
      'projects': 'المشاريع',
      'projects_desc': 'مركز البناء والتنفيذ',
      'intelligence': 'الذكاء',
      'intelligence_desc': 'التحليل والأنظمة الذكية',
      'status_ready': 'المرحلة 01 :: جاهز',
      'portal_active': 'تم تفعيل البوابة وهي جاهزة لإضافة وحدات المرحلة الثانية.',
      'back': 'العودة إلى النواة الرئيسية',
      'lang_switch': 'English',
    },
  };

  String t(String key) {
    return _values[locale.languageCode]?[key] ?? _values['en']![key] ?? key;
  }
}
