import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/router/app_router.dart';
import 'core/providers/auth_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✨ 1. 인증 상태 프로바이더의 변화를 '감지'합니다.
    // listen은 UI를 재빌드하지 않고, 오직 상태가 바뀔 때마다 콜백 함수만 실행합니다.
    ref.listen(authStateStreamProvider, (_, __) {
      // ✨ 2. 상태가 변경되면, `appRouterProvider`를 읽어와서(read),
      // router.refresh()를 호출하여 redirect 로직을 다시 실행하도록 합니다.
      ref.read(appRouterProvider).refresh();
    });

    // `ref.watch`는 그대로 사용하여 라우터 인스턴스를 가져옵니다.
    // `appRouterProvider`는 이제 상태 변화가 없으므로 이 watch로 인해 MyApp이 재빌드되지 않습니다.
    final goRouter = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Community Board',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      routerConfig: goRouter,
    );
  }
}
