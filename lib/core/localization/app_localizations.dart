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
      'status_ready': 'PHASE 02 :: ACTIVE',
      'portal_active': 'Portal initialized and ready for modules.',
      'back': 'Return to Nexus',
      'lang_switch': 'العربية',
      'add_entry': 'Add Item',
      'title_hint': 'Title',
      'notes_hint': 'Scope / notes / next action',
      'progress_label': 'Progress',
      'save': 'Save',
      'cancel': 'Cancel',
      'empty_projects': 'No projects yet. Tap Add Item to start.',
      'empty_intelligence': 'No intelligence plans yet. Tap Add Item to start.',
      'status_active': 'Active',
      'status_pending': 'Queued',
      'status_done': 'Done',
      'delete': 'Delete',
      'projects_header': 'Projects Hub',
      'intelligence_header': 'Intelligence Planner',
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
      'status_ready': 'المرحلة 02 :: نشط',
      'portal_active': 'البوابة مفعّلة وجاهزة للوحدات.',
      'back': 'العودة إلى النواة الرئيسية',
      'lang_switch': 'English',
      'add_entry': 'إضافة عنصر',
      'title_hint': 'العنوان',
      'notes_hint': 'النطاق / ملاحظات / الخطوة التالية',
      'progress_label': 'نسبة الإنجاز',
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'empty_projects': 'لا توجد مشاريع بعد. اضغط إضافة عنصر للبدء.',
      'empty_intelligence': 'لا توجد خطط ذكاء بعد. اضغط إضافة عنصر للبدء.',
      'status_active': 'قيد التنفيذ',
      'status_pending': 'في الانتظار',
      'status_done': 'مكتمل',
      'delete': 'حذف',
      'projects_header': 'مركز المشاريع',
      'intelligence_header': 'مخطط الأنظمة الذكية',
    },
  };

  String t(String key) {
    return _values[locale.languageCode]?[key] ?? _values['en']![key] ?? key;
  }
}
