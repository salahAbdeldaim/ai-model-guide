/// Form validators shared by onboarding, profile editing, and search.
class Validators {
  const Validators._();

  static String? studentName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'من فضلك اكتب اسمك.';
    if (name.length < 2) return 'الاسم لازم يكون حرفين على الأقل.';
    if (name.length > 30) return 'الاسم طويل جدًا، خليه 30 حرفًا أو أقل.';
    return null;
  }

  static String? requiredChoice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'من فضلك اختر قيمة.';
    }
    return null;
  }

  static String? searchText(String? value) {
    final text = value?.trim() ?? '';
    if (text.length > 80) {
      return 'نص البحث طويل جدًا، خليه 80 حرفًا أو أقل.';
    }
    return null;
  }
}
