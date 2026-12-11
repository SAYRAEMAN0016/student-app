class CloudConfig {
  // =========================================================================
  // PUT YOUR SUPABASE URL AND ANON / PUBLISHABLE KEY HERE (or set in-app):
  // Find them in Supabase Dashboard -> Project Settings -> API / Data API
  // =========================================================================
  static String supabaseUrl = const String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://bjfsmtpdnmbxvapngqts.supabase.co', // e.g., 'https://bjfsmtpdnmbxvapngqts.supabase.co'
  );

  static String supabaseKey = const String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: 'sb_publishable_5y28LyVaEua-O4k7s-AbZA_UNJbR06V', // e.g., your anon JWT or sb_publishable_... key
  );

  static bool get isLiveSupabaseConfigured =>
      supabaseUrl.trim().isNotEmpty &&
      supabaseKey.trim().isNotEmpty &&
      supabaseUrl.trim().startsWith('http');
}
