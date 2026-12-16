import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todolist_flut/home/home_cubit.dart';
import 'home_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(),
      child: BlocBuilder<HomeCubit, bool>(
        builder: (context, isDarkTheme) {
          final backgroundColor =
              isDarkTheme ? const Color(0xFF121212) : Colors.white;
          final textColor = isDarkTheme ? Colors.white : Colors.black;

          return Scaffold(
            backgroundColor: backgroundColor,
            appBar: AppBar(
              backgroundColor: backgroundColor,
              foregroundColor: textColor,
              elevation: 0,
              title: Text(
                'Настройки',
                style: TextStyle(color: textColor),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text( isDarkTheme ?
                      'Светлая тема' : 'Тёмная тема',
                    style: TextStyle(
                      fontSize: 16,
                      color: textColor,
                    ),
                  ),
                  Switch(
                    value: isDarkTheme,
                    onChanged: (_) =>
                        context.read<HomeCubit>().changeTheme(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}