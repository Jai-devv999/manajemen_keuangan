import 'package:supabase_flutter/supabase_flutter.dart';

class DatabaseHelper {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'https://qkeemfdkeqqcaywjzsel.supabase.co',
      publishableKey: 'sb_publishable_u9TXML0UFcFx596X6UxG1w_aoy7xrzc',
    );
  }
}
