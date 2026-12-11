import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/language/language_provider.dart';

import 'features/auth/pages/splash_page.dart';



Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();


  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );


  final languageProvider = LanguageProvider();

  await languageProvider.cargarIdioma();



  runApp(

    MultiProvider(

      providers: [

        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),


        ChangeNotifierProvider.value(
          value: languageProvider,
        ),

      ],


      child: const NexusMeetApp(),

    ),

  );

}





class NexusMeetApp extends StatelessWidget {

  const NexusMeetApp({super.key});



  @override
  Widget build(BuildContext context) {


    final themeProvider = context.watch<ThemeProvider>();

    final languageProvider = context.watch<LanguageProvider>();



    return MaterialApp(

      title: 'NexusMeet',


      debugShowCheckedModeBanner: false,



      // Idioma actual seleccionado

      locale: languageProvider.locale,



      // Idiomas disponibles

      supportedLocales: const [

        Locale('es'),

        Locale('en'),

        Locale('fr'),

      ],



      // Delegados necesarios para TextField,
      // DatePicker, botones, diálogos, etc.

      localizationsDelegates: const [

        GlobalMaterialLocalizations.delegate,

        GlobalWidgetsLocalizations.delegate,

        GlobalCupertinoLocalizations.delegate,

      ],



      localeResolutionCallback: (
        locale,
        supportedLocales,
      ) {


        for (final supportedLocale in supportedLocales) {


          if (supportedLocale.languageCode ==
              locale?.languageCode) {


            return supportedLocale;

          }

        }



        return const Locale('es');

      },



      theme: AppTheme.lightTheme,


      darkTheme: AppTheme.darkTheme,


      themeMode: themeProvider.themeMode,



      home: const SplashPage(),

    );

  }

}