class ArabicUtils {
  static String normalize(String input) {
    if (input.isEmpty) return input;
    
    // Remove Harakat (Tashkeel) and Dagger Alef
    // Includes: Fathatan, Dammatan, Kasratan, Fatha, Damma, Kasra, Shadda, Sukun, and Dagger Alef (\u0670)
    String output = input.replaceAll(RegExp(r'[\u064B-\u0652\u0670]'), '');
    
    // Normalize Alef: أ, إ, آ, ٱ (Alef Wasla) -> ا
    output = output.replaceAll(RegExp(r'[أإآٱ]'), 'ا');
    
    // Normalize Teh Marbuta: ة -> ه
    output = output.replaceAll('ة', 'ه');
    
    // Normalize Alef Maksura: ى -> ي
    output = output.replaceAll('ى', 'ي');
    
    return output.trim().toLowerCase();
  }
}
