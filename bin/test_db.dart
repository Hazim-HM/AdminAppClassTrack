import 'package:admin_no_auth/core/constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'lib/core/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  
  final res = await Supabase.instance.client.from('room').select().limit(1);
  print('Result: $res');
}
