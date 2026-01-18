import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mup_app/core/di/injection_container.dart';
import 'package:mup_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mup_app/features/department/presentation/cubit/department_cubit.dart';
import 'package:mup_app/features/employee/presentation/cubit/employee_cubit.dart';
import 'package:mup_app/features/ticket/presentation/cubit/ticket_cubit.dart';
import 'package:mup_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'core/helpers/routes_helper.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  // Initial session check
  await getIt<AuthCubit>().checkSession();

  runApp(const MUPApp());
}

class MUPApp extends StatelessWidget {
  const MUPApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => getIt<AuthCubit>()),
        BlocProvider<TicketCubit>(create: (_) => getIt<TicketCubit>()),
        BlocProvider<DepartmentCubit>(create: (_) => getIt<DepartmentCubit>()),
        BlocProvider<EmployeeCubit>(create: (_) => getIt<EmployeeCubit>()),
        BlocProvider<NotificationsCubit>(
          create: (_) => getIt<NotificationsCubit>(),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844), // Reference size
        minTextAdapt: true, // Auto-scale text
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'MUP App',
            theme: getAppTheme(),
            routerConfig: router,
          );
        },
      ),
    );
  }
}
