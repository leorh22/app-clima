class InputSanitizer {
  /// Mantiene letras, espacios, comas y guiones; recorta y limita longitud.
  static String sanitizeCity(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    // Evitar caracteres raros/control
    final safe = trimmed.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '');
    // Permitir letras, espacios, comas, guiones y acentos comunes
    final cleaned = safe.replaceAll(RegExp(r"[^A-Za-zÀ-ÿ ,\-]"), '');
    // Límite razonable
    return cleaned.length > 60 ? cleaned.substring(0, 60) : cleaned;
  }
}